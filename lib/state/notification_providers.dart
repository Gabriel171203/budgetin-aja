import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/format.dart';
import '../data/finance_repository.dart';
import '../data/providers.dart';
import '../notifications/notification_service.dart';
import '../state/dashboard_providers.dart';
import 'sync_providers.dart';

/// Jenis notifikasi dalam aplikasi.
enum AppNotificationType { risk, warning, info }

/// Model item notifikasi in-app untuk ditampilkan di dashboard.
class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.route,
    this.actionLabel,
  });

  final String id;
  final String title;
  final String message;
  final AppNotificationType type;
  final String? route;
  final String? actionLabel;
}

/// State notifier untuk melacak notifikasi yang sudah dibaca pengguna.
final NotifierProvider<ReadNotificationsNotifier, Set<String>>
    readNotificationsProvider =
    NotifierProvider<ReadNotificationsNotifier, Set<String>>(
        ReadNotificationsNotifier.new);

class ReadNotificationsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void markAsRead(String id) {
    state = <String>{...state, id};
  }

  void markAllAsRead(Iterable<String> ids) {
    state = <String>{...state, ...ids};
  }
}

/// Daftar notifikasi aktif saat ini yang dihimpun dari kondisi akun, budget, dan limit.
final Provider<List<AppNotificationItem>> appNotificationsProvider =
    Provider<List<AppNotificationItem>>((Ref ref) {
  final DashboardData? data = ref.watch(dashboardProvider).valueOrNull;
  if (data == null) return const <AppNotificationItem>[];

  final List<AppNotificationItem> list = <AppNotificationItem>[];

  // 0. Transaksi yang baru terdeteksi dari notifikasi e-wallet/bank
  final List<PendingTransaction> pending =
      ref.watch(pendingTransactionsProvider);
  if (pending.isNotEmpty) {
    list.add(AppNotificationItem(
      id: 'pending_detected_${pending.first.id}',
      title: '${pending.length} Transaksi Terdeteksi Otomatis',
      message:
          'Ada transaksi dari ${pending.map((PendingTransaction p) => p.source).toSet().join(", ")} sebesar ${Format.rupiah(pending.first.amount)} yang siap ditinjau dan disimpan.',
      type: AppNotificationType.info,
      route: '/sync',
      actionLabel: 'Tinjau & Simpan',
    ));
  }

  // 1. Peringatan Akun (Minus & Habis)
  for (final AccountWithBalance a in data.lowBalanceAccounts) {
    if (a.isNegative) {
      list.add(AppNotificationItem(
        id: 'account_minus_${a.account.id}',
        title: 'Saldo ${a.account.name} Minus',
        message:
            'Saldo akun saat ini ${Format.rupiah(a.balance)}. Pengeluaran melebihi saldo akun. Segera sesuaikan pencatatan atau lakukan top-up.',
        type: AppNotificationType.risk,
        route: '/transactions/accounts',
        actionLabel: 'Kelola Akun',
      ));
    } else if (a.isDepleted) {
      list.add(AppNotificationItem(
        id: 'account_depleted_${a.account.id}',
        title: 'Saldo ${a.account.name} Habis',
        message:
            'Saldo akun ${a.account.name} sudah Rp0. Isi saldo sebelum menggunakan akun ini untuk bertransaksi.',
        type: AppNotificationType.warning,
        route: '/transactions/accounts',
        actionLabel: 'Isi Saldo',
      ));
    }
  }

  // 2. Peringatan Budget
  for (final BudgetProgress b in data.budgets) {
    if (b.budget <= 0) continue;
    if (b.isOver) {
      list.add(AppNotificationItem(
        id: 'budget_over_${b.category.id}',
        title: 'Budget ${b.category.name} Melebihi Batas',
        message:
            'Sudah terpakai ${Format.rupiah(b.actual)} dari budget ${Format.rupiah(b.budget)} (${Format.percent(b.percent)}).',
        type: AppNotificationType.risk,
        route: '/budget',
        actionLabel: 'Atur Budget',
      ));
    } else if (b.percent >= 85) {
      list.add(AppNotificationItem(
        id: 'budget_near_${b.category.id}',
        title: 'Budget ${b.category.name} Hampir Habis',
        message:
            'Sudah terpakai ${Format.percent(b.percent)} (${Format.rupiah(b.actual)} / ${Format.rupiah(b.budget)}).',
        type: AppNotificationType.warning,
        route: '/budget',
        actionLabel: 'Lihat Budget',
      ));
    }
  }

  // 3. Batas Harian Terlampaui
  if (data.forecast.dailyLimit > 0 &&
      data.todayExpense > data.forecast.dailyLimit) {
    list.add(AppNotificationItem(
      id: 'daily_limit_exceeded',
      title: 'Pengeluaran Melebihi Batas Harian',
      message:
          'Pengeluaran hari ini (${Format.rupiah(data.todayExpense)}) melebihi batas harian (${Format.rupiah(data.forecast.dailyLimit)}).',
      type: AppNotificationType.warning,
      route: '/transactions',
      actionLabel: 'Lihat Transaksi',
    ));
  }

  return list;
});

/// Jumlah notifikasi yang belum dibaca.
final Provider<int> unreadNotificationsCountProvider = Provider<int>((Ref ref) {
  final List<AppNotificationItem> all = ref.watch(appNotificationsProvider);
  final Set<String> read = ref.watch(readNotificationsProvider);
  return all.where((AppNotificationItem item) => !read.contains(item.id)).length;
});

/// Menyinkronkan preferensi notifikasi user dengan scheduler lokal (PRD §33).
final Provider<NotificationController> notificationControllerProvider =
    Provider<NotificationController>(
        (Ref ref) => NotificationController(ref));

class NotificationController {
  NotificationController(this._ref);

  final Ref _ref;

  /// Panggil setelah user login / saat app dibuka.
  /// [requestPermission] hanya true pada momen yang tepat (selesai onboarding).
  Future<void> syncForCurrentUser({bool requestPermission = false}) async {
    final int? userId = _ref.read(currentUserProvider);
    if (userId == null) return;
    await NotificationService.instance.init();
    if (requestPermission) {
      await NotificationService.instance.requestPermissions();
    }

    final bool reminder = await _ref
        .read(profileRepositoryProvider)
        .userById(userId)
        .then((u) => u.dailyReminder);

    if (reminder) {
      await NotificationService.instance.scheduleDailyReminder();
    } else {
      await NotificationService.instance.cancelDailyReminder();
    }
  }

  Future<void> setDailyReminder(bool enabled) async {
    final int? userId = _ref.read(currentUserProvider);
    if (userId != null) {
      await _ref
          .read(profileRepositoryProvider)
          .setDailyReminder(userId, enabled);
    }
    if (enabled) {
      await NotificationService.instance.init();
      await NotificationService.instance.requestPermissions();
      await NotificationService.instance.scheduleDailyReminder();
    } else {
      await NotificationService.instance.cancelDailyReminder();
    }
  }

  /// Peringatan budget (PRD §33) — dipicu sekali per sesi saat ada yang ≥85%.
  final Set<int> _warned = <int>{};

  Future<void> maybeWarnBudget(DashboardData data) async {
    for (final BudgetProgress b in data.budgets) {
      if (b.budget <= 0) continue;
      final double pct = b.percent;
      if (pct >= 85 && _warned.add(b.category.id)) {
        await NotificationService.instance
            .showBudgetWarning(b.category.name, pct.round());
      }
    }
  }

  /// Peringatan saldo akun habis atau minus (PRD §20) — dipicu saat ada akun <= 0.
  final Set<int> _warnedAccounts = <int>{};

  Future<void> maybeWarnAccounts(DashboardData data) async {
    for (final a in data.lowBalanceAccounts) {
      if (_warnedAccounts.add(a.account.id)) {
        await NotificationService.instance.showAccountWarning(
          a.account.name,
          a.balance,
          accountId: a.account.id,
        );
      }
    }
  }
}
