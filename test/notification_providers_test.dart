import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keuangan_app/data/app_database.dart';
import 'package:keuangan_app/data/finance_repository.dart';
import 'package:keuangan_app/domain/forecast.dart';
import 'package:keuangan_app/domain/insight.dart';
import 'package:keuangan_app/state/dashboard_providers.dart';
import 'package:keuangan_app/state/notification_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ReadNotificationsNotifier melacak item yang telah dibaca', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(readNotificationsProvider), isEmpty);

    container.read(readNotificationsProvider.notifier).markAsRead('notif_1');
    expect(container.read(readNotificationsProvider), contains('notif_1'));

    container
        .read(readNotificationsProvider.notifier)
        .markAllAsRead(<String>['notif_2', 'notif_3']);
    expect(
        container.read(readNotificationsProvider),
        containsAll(<String>['notif_1', 'notif_2', 'notif_3']));
  });

  test('appNotificationsProvider menghimpun notifikasi akun minus & habis', () {
    final DashboardData mockData = DashboardData(
      balance: 100000,
      income: 500000,
      expense: 400000,
      forecast: const ForecastResult(
        balance: 100000,
        daysInMonth: 30,
        dayOfMonth: 15,
        remainingDays: 15,
        runwayDays: 10,
        projectedMonthEndBalance: -50000,
        dailyLimit: 20000,
        avgDailyExpense: 25000,
        status: ForecastStatus.danger,
        suggestedReduction: 5000,
      ),
      byCategory: const [],
      budgets: const [],
      insights: const [],
      dailyFlow: const [],
      recent: const [],
      budgetUsagePercent: 50,
      todayExpense: 30000, // melebihi dailyLimit 20000
      user: User(
        id: 1,
        name: 'Budi',
        email: 'budi@kampus.id',
        passwordHash: 'hash',
        onboarded: true,
        monthlyIncome: 0,
        moneySources: '',
        financialGoals: '',
        dailyReminder: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      accountCount: 2,
      accounts: [
        AccountWithBalance(
          account: Account(
            id: 10,
            userId: 1,
            name: 'Bank BCA',
            type: AccountType.bank.value,
            openingBalance: 0,
            currency: 'IDR',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          balance: -25000,
        ),
        AccountWithBalance(
          account: Account(
            id: 20,
            userId: 1,
            name: 'Tunai',
            type: AccountType.cash.value,
            openingBalance: 0,
            currency: 'IDR',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
          balance: 0,
        ),
      ],
    );

    final ProviderContainer container = ProviderContainer(
      overrides: [
        dashboardProvider.overrideWith((ref) => Future.value(mockData)),
      ],
    );
    addTearDown(container.dispose);

    // Initial read
    final List<AppNotificationItem> notifs =
        container.read(appNotificationsProvider);

    expect(notifs.length, 3); // 1 minus account + 1 depleted account + 1 daily limit exceeded

    // Notifikasi akun minus
    final AppNotificationItem minusNotif =
        notifs.firstWhere((n) => n.id == 'account_minus_10');
    expect(minusNotif.type, AppNotificationType.risk);
    expect(minusNotif.title, contains('Minus'));

    // Notifikasi akun habis
    final AppNotificationItem depletedNotif =
        notifs.firstWhere((n) => n.id == 'account_depleted_20');
    expect(depletedNotif.type, AppNotificationType.warning);
    expect(depletedNotif.title, contains('Habis'));

    // Notifikasi batas harian
    final AppNotificationItem limitNotif =
        notifs.firstWhere((n) => n.id == 'daily_limit_exceeded');
    expect(limitNotif.type, AppNotificationType.warning);

    // Unread count
    expect(container.read(unreadNotificationsCountProvider), 3);

    // Tandai 1 dibaca
    container.read(readNotificationsProvider.notifier).markAsRead('account_minus_10');
    expect(container.read(unreadNotificationsCountProvider), 2);
  });
}

