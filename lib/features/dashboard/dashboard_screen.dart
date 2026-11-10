import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/charts.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/transaction_tiles.dart';
import '../../data/app_database.dart';
import '../../data/finance_repository.dart';
import '../../domain/forecast.dart';
import '../../data/providers.dart';
import '../../domain/insight.dart';
import '../../features/transactions/transaction_sheet.dart';
import '../accounts/accounts_screen.dart';
import 'notification_sheet.dart';
import '../../state/dashboard_providers.dart';
import '../../state/notification_providers.dart';
import '../../state/privacy_providers.dart';
import '../../state/sync_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<DashboardData?> data = ref.watch(dashboardProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Catat'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(dashboardProvider),
          child: data.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 120),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (Object e, StackTrace _) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const SizedBox(height: 80),
                EmptyState(
                  title: 'Data belum bisa dimuat',
                  message: 'Coba muat ulang halaman ini.',
                  actionLabel: 'Coba lagi',
                  onAction: () => ref.invalidate(dashboardProvider),
                ),
              ],
            ),
            data: (DashboardData? d) {
              if (d != null) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) {
                    ref.read(notificationControllerProvider).maybeWarnBudget(d);
                    ref
                        .read(notificationControllerProvider)
                        .maybeWarnAccounts(d);
                  }
                });
              }
              return d == null ? const SizedBox.shrink() : _Body(data: d);
            },
          ),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ForecastResult f = data.forecast;
    final int selectedCategoryId = ref.watch(_selectedCategoryProvider) ?? -1;

    final List<({int id, String label, int amount, Color color})> segments =
        <({int id, String label, int amount, Color color})>[
          for (final ({Category category, int amount}) e in data.byCategory)
            (
              id: e.category.id,
              label: e.category.name,
              amount: e.amount,
              color: AppColors.colorAt(e.category.colorIndex),
            ),
        ];

    ({Category category, int amount})? selected;
    for (final ({Category category, int amount}) e in data.byCategory) {
      if (e.category.id == selectedCategoryId) {
        selected = e;
        break;
      }
    }

    final DateTime now = DateTime.now();
    final bool noWallet = data.accountCount == 0;
    final List<PendingTransaction> pendingList =
        ref.watch(pendingTransactionsProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        // ------------------------------------------------ Level 1: Sekarang
        _Greeting(name: data.user.name, month: now),
        if (pendingList.isNotEmpty) ...[
          const SizedBox(height: 12),
          _PendingDetectedBanner(pendingList: pendingList),
        ],
        const SizedBox(height: 14),
        _BalanceCard(data: data),
        if (data.lowBalanceAccounts.isNotEmpty) ...[
          const SizedBox(height: 14),
          _AccountWarningBanner(lowAccounts: data.lowBalanceAccounts),
        ],
        const SizedBox(height: 14),

        // --------------------------------------- Level 3: Risiko (limit/forecast)
        if (noWallet)
          const _NoWalletCard()
        else ...[
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  icon: Icons.today_outlined,
                  label: 'Batas hari ini',
                  value: Format.rupiah(f.dailyLimit),
                  sub: f.remainingDays > 0
                      ? 'dari ${f.remainingDays} hari lagi'
                      : 'bulan berakhir',
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStat(
                  icon: Icons.compare_arrows_outlined,
                  label: 'Hari ini terpakai',
                  value: Format.rupiah(data.todayExpense),
                  sub: data.todayExpense > f.dailyLimit && f.dailyLimit > 0
                      ? 'di atas batas harian'
                      : 'masih dalam batas',
                  color: data.todayExpense > f.dailyLimit && f.dailyLimit > 0
                      ? AppColors.warning
                      : AppColors.income,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ForecastCard(forecast: f),
        ],

        // ------------------------------------------------------ Level 4: Analisis
        SectionHeader(
          title: 'Arus kas 30 hari',
          actionLabel: 'Detail',
          onAction: () => context.go('/analytics'),
        ),
        AppCard(
          child: CashFlowChart(
            points: data.dailyFlow,
            from: now.subtract(const Duration(days: 30)),
            to: now,
          ),
        ),

        SectionHeader(title: 'Pengeluaran per kategori'),
        AppCard(
          child: Column(
            children: [
              CategoryDonutChart(
                segments: segments,
                total: data.expense,
                selectedId: selectedCategoryId == -1
                    ? null
                    : selectedCategoryId,
                centerTitle: selected != null
                    ? selected.category.name
                    : 'Total',
                centerValue: selected != null
                    ? Format.rupiah(selected.amount)
                    : Format.rupiah(data.expense),
                onSegmentSelected: (int id) {
                  final int? current = ref.read(_selectedCategoryProvider);
                  ref.read(_selectedCategoryProvider.notifier).state =
                      current == id ? null : id;
                },
              ),
              if (selected != null) ...[
                const Divider(height: 26),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        data.expense == 0
                            ? '0% dari total pengeluaran'
                            : '${Format.percent((selected.amount / data.expense) * 100)} dari total pengeluaran bulan ini',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/transactions'),
                      child: const Text('Lihat transaksi'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // ------------------------------------------------ Level 2: Bulan ini
        SectionHeader(title: 'Ringkasan bulan ini'),
        _MonthlySummary(data: data),

        // Budget
        SectionHeader(
          title: 'Budget',
          actionLabel: 'Atur',
          onAction: () => context.go('/budget'),
        ),
        if (data.budgets.isEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada budget bulan ini',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Buat budget supaya kamu tahu berapa yang boleh dipakai '
                  'tiap kategori sampai akhir bulan.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                FilledButton.tonal(
                  onPressed: () => context.go('/budget'),
                  child: const Text('Buat budget'),
                ),
              ],
            ),
          )
        else ...[
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'Pemakaian budget',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    StatusBadge(
                      label:
                          '${Format.percent(data.budgetUsagePercent)} terpakai',
                      color: data.budgetUsagePercent >= 100
                          ? AppColors.risk
                          : data.budgetUsagePercent >= 85
                          ? AppColors.warning
                          : AppColors.safe,
                      softColor: data.budgetUsagePercent >= 100
                          ? AppColors.riskSoft
                          : data.budgetUsagePercent >= 85
                          ? AppColors.warningSoft
                          : AppColors.safeSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                for (final BudgetProgress b in data.budgets.take(5)) ...[
                  BudgetVsActualBar(
                    label: b.category.name,
                    budget: b.budget,
                    actual: b.actual,
                    color: AppColors.colorAt(b.category.colorIndex),
                  ),
                ],
              ],
            ),
          ),
        ],

        // Insight
        if (!noWallet) ...[
          SectionHeader(title: 'Insight untukmu'),
          for (final Insight ins in data.insights) ...[
            _InsightCard(insight: ins),
            const SizedBox(height: 10),
          ],
        ],

        // ---------------------------------------------- Level 5: Detail
        SectionHeader(
          title: 'Transaksi terakhir',
          actionLabel: 'Semua',
          onAction: () => context.go('/transactions'),
        ),
        if (data.recent.isEmpty)
          EmptyState(
            title: 'Belum ada transaksi',
            message:
                'Mulai catat pengeluaran pertama kamu supaya kita bisa '
                'membantu melihat pola keuanganmu.',
            actionLabel: 'Tambah transaksi',
            onAction: () => showTransactionSheet(context),
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: <Widget>[
                for (final Transaction t in data.recent)
                  TransactionTile(
                    transaction: t,
                    category: _catOf(ref, t.categoryId),
                    accountName: _accountName(ref, t.accountId),
                    onTap: () => showTransactionSheet(context, edit: t),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  static Category? _catOf(WidgetRef ref, int id) {
    final List<Category> all =
        ref.watch(categoriesProvider).valueOrNull ?? const <Category>[];
    for (final Category c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  static String? _accountName(WidgetRef ref, int id) {
    final List<Account> all =
        ref.watch(accountsProvider).valueOrNull ?? const <Account>[];
    for (final Account a in all) {
      if (a.id == id) return a.name;
    }
    return null;
  }
}

/// State lokal untuk irisan donut yang dipilih.
final StateProvider<int?> _selectedCategoryProvider = StateProvider<int?>(
  (Ref ref) => null,
);

class _Greeting extends ConsumerWidget {
  const _Greeting({required this.name, required this.month});

  final String name;
  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int hour = DateTime.now().hour;
    final String greeting = hour < 11
        ? 'Selamat pagi'
        : hour < 15
        ? 'Selamat siang'
        : hour < 19
        ? 'Selamat sore'
        : 'Selamat malam';

    final int unreadCount = ref.watch(unreadNotificationsCountProvider);
    final List<AppNotificationItem> notifications = ref.watch(
      appNotificationsProvider,
    );
    final bool hasRisk = notifications.any(
      (AppNotificationItem n) => n.type == AppNotificationType.risk,
    );

    final Color badgeBg = hasRisk ? AppColors.risk : AppColors.primary;
    final Color buttonBg = unreadCount > 0
        ? (hasRisk ? AppColors.riskSoft : AppColors.primarySoft)
        : AppColors.surface;
    final Color buttonFg = unreadCount > 0
        ? (hasRisk ? AppColors.risk : AppColors.primary)
        : AppColors.textSecondary;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting, $name' + ' ' + '👋',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 3),
              Text(
                Format.monthYear(month),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          onPressed: () => showNotificationSheet(context),
          tooltip: unreadCount > 0
              ? '$unreadCount notifikasi baru'
              : 'Notifikasi',
          icon: unreadCount > 0
              ? Badge.count(
                  count: unreadCount,
                  backgroundColor: badgeBg,
                  textColor: Colors.white,
                  child: const Icon(Icons.notifications_rounded),
                )
              : const Icon(Icons.notifications_none_rounded),
          style: IconButton.styleFrom(
            backgroundColor: buttonBg,
            foregroundColor: buttonFg,
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends ConsumerWidget {
  const _BalanceCard({required this.data});

  final DashboardData data;

  static const TextStyle _amountStyle = TextStyle(
    color: Colors.white,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool hidden = ref.watch(balanceVisibilityProvider);
    const String masked = '••••••';
    return AppCard(
      color: AppColors.textPrimary,
      borderColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total saldo',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 13.5,
                  ),
                ),
              ),
              IconButton(
                onPressed: () =>
                    ref.read(balanceVisibilityProvider.notifier).toggle(),
                tooltip: hidden ? 'Tampilkan saldo' : 'Sembunyikan saldo',
                iconSize: 19,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  hidden
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
              alignment: Alignment.centerLeft,
              children: [...previous, ?current],
            ),
            child: hidden
                ? const Text(
                    'Rp$masked',
                    key: ValueKey<String>('hidden'),
                    style: _amountStyle,
                  )
                : AmountText(
                    data.balance,
                    key: const ValueKey<String>('visible'),
                    style: _amountStyle,
                  ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _FlowItem(
                  icon: Icons.arrow_downward_rounded,
                  label: 'Pemasukan',
                  value: hidden ? masked : Format.rupiah(data.income),
                  color: const Color(0xFF4ADE80),
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white24),
              const SizedBox(width: 15),
              Expanded(
                child: _FlowItem(
                  icon: Icons.arrow_upward_rounded,
                  label: 'Pengeluaran',
                  value: hidden ? masked : Format.rupiah(data.expense),
                  color: const Color(0xFFFDA4AF),
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white24),
              const SizedBox(width: 15),
              Expanded(
                child: _FlowItem(
                  icon: Icons.savings_outlined,
                  label: 'Sisa bulan ini',
                  value: hidden ? masked : Format.rupiah(data.savings),
                  color: data.savings >= 0
                      ? const Color(0xFF93C5FD)
                      : const Color(0xFFFDA4AF),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlowItem extends StatelessWidget {
  const _FlowItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _NoWalletCard extends StatelessWidget {
  const _NoWalletCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.primarySoft,
      borderColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tambahkan dompet pertamamu',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Isi saldo yang kamu punya sekarang supaya batas harian dan '
            'forecast bisa dihitung. Bisa diubah kapan saja.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          FilledButton.tonal(
            onPressed: () => showAccountSheet(context),
            child: const Text('Buat dompet'),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            sub,
            style: const TextStyle(fontSize: 11, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }
}

/// Kartu forecast — "Apakah uang saya cukup?" (PRD §15).
class ForecastCard extends StatelessWidget {
  const ForecastCard({super.key, required this.forecast});

  final ForecastResult forecast;

  @override
  Widget build(BuildContext context) {
    final bool risky = forecast.status == HealthStatus.risk;
    final bool attention = forecast.status == HealthStatus.attention;
    final Color color = risky
        ? AppColors.risk
        : attention
        ? AppColors.warning
        : AppColors.safe;
    final Color soft = risky
        ? AppColors.riskSoft
        : attention
        ? AppColors.warningSoft
        : AppColors.safeSoft;

    final String headline;
    final String detail;
    if (risky && forecast.willRunOut) {
      headline = 'Uangmu diperkirakan habis';
      detail = forecast.runOutDate != null
          ? 'Dengan pola pengeluaran sekarang, uangmu diperkirakan habis '
                'sekitar ${Format.date(forecast.runOutDate!)}.'
          : 'Dengan pola pengeluaran sekarang, uangmu berpotensi habis '
                'sebelum akhir bulan.';
    } else if (risky) {
      headline = 'Perlu diperhatikan';
      detail = 'Pengeluaranmu sudah melewati batas yang aman bulan ini.';
    } else if (attention) {
      headline = 'Perlu perhatian';
      detail =
          'Pengeluaranmu mulai mendekati batas. Coba jaga agar tetap di bawah '
          '${Format.rupiah(forecast.dailyLimit)} per hari.';
    } else {
      headline = 'Aman';
      detail =
          'Estimasi saldo akhir bulan ${Format.rupiah(forecast.projectedEndBalance)} '
          'berdasarkan pola pengeluaran kamu saat ini.';
    }

    return AppCard(
      color: soft,
      borderColor: color.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.wb_twilight_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                'Apakah uangmu cukup?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Spacer(),
              StatusBadge(
                label: forecast.status.label,
                color: color,
                softColor: soft,
                icon: risky
                    ? Icons.error_outline
                    : attention
                    ? Icons.info_outline
                    : Icons.check_circle_outline,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            headline,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(detail, style: Theme.of(context).textTheme.bodyMedium),
          if (forecast.suggestedReduction > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Coba kurangi sekitar ${Format.rupiah(forecast.suggestedReduction)}/hari.',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: color,
                fontSize: 13.5,
              ),
            ),
          ],
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: _FcCell(
                  label: 'Saldo tersedia',
                  value: Format.rupiah(forecast.balance),
                ),
              ),
              Expanded(
                child: _FcCell(
                  label: 'Rata-rata/hari',
                  value: Format.rupiah(forecast.avgDailyExpense.round()),
                ),
              ),
              Expanded(
                child: _FcCell(
                  label: 'Sisa hari',
                  value: '${forecast.remainingDays} hari',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FcCell extends StatelessWidget {
  const _FcCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: AppColors.textTertiary),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _MonthlySummary extends StatelessWidget {
  const _MonthlySummary({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          KeyValueRow(
            label: 'Pemasukan',
            value: Format.rupiah(data.income),
            valueColor: AppColors.income,
          ),
          const Divider(),
          KeyValueRow(
            label: 'Pengeluaran',
            value: Format.rupiah(data.expense),
            valueColor: AppColors.expense,
          ),
          const Divider(),
          KeyValueRow(
            label: 'Sisa bulan ini',
            value: Format.rupiah(data.savings),
            valueColor: data.savings >= 0
                ? AppColors.primary
                : AppColors.expense,
          ),
          const Divider(),
          KeyValueRow(
            label: 'Savings rate',
            value: data.income <= 0
                ? '—'
                : Format.percent((data.savings / data.income) * 100),
          ),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight});

  final Insight insight;

  @override
  Widget build(BuildContext context) {
    final (Color color, Color soft, IconData icon) = switch (insight.severity) {
      InsightSeverity.warning => (
        AppColors.warning,
        AppColors.warningSoft,
        Icons.lightbulb_outline,
      ),
      InsightSeverity.positive => (
        AppColors.safe,
        AppColors.safeSoft,
        Icons.verified_outlined,
      ),
      InsightSeverity.info => (
        AppColors.primary,
        AppColors.primarySoft,
        Icons.insights_outlined,
      ),
    };

    return AppCard(
      color: soft,
      borderColor: color.withValues(alpha: 0.25),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  insight.body,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (insight.actionLabel != null) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => contextGoInsight(context, insight),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 30),
                    ),
                    child: Text('${insight.actionLabel} →'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static void contextGoInsight(BuildContext context, Insight insight) {
    final String? payload = insight.actionPayload;
    if (payload == 'analytics') {
      context.go('/analytics');
    } else if (payload == 'accounts') {
      context.go('/transactions/accounts');
    } else if (payload != null && payload.startsWith('category:')) {
      context.go('/transactions');
    } else {
      context.go('/transactions');
    }
  }
}

class _AccountWarningBanner extends StatelessWidget {
  const _AccountWarningBanner({required this.lowAccounts});

  final List<AccountWithBalance> lowAccounts;

  @override
  Widget build(BuildContext context) {
    final bool hasNegative = lowAccounts.any(
      (AccountWithBalance a) => a.isNegative,
    );
    final Color color = hasNegative ? AppColors.risk : AppColors.warning;
    final Color softColor = hasNegative
        ? AppColors.riskSoft
        : AppColors.warningSoft;

    return AppCard(
      color: softColor,
      borderColor: color.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  hasNegative
                      ? Icons.error_outline_rounded
                      : Icons.warning_amber_rounded,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasNegative
                          ? 'Perhatian: Ada Saldo Akun Minus'
                          : 'Perhatian: Saldo Akun Habis',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasNegative
                          ? 'Pengeluaran melebihi saldo yang tercatat pada akun berikut:'
                          : 'Saldo pada akun berikut sudah Rp0. Isi ulang sebelum bertransaksi:',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final AccountWithBalance a in lowAccounts)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: (a.isNegative ? AppColors.risk : AppColors.warning)
                          .withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        a.account.name,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        a.isNegative
                            ? '${Format.rupiah(a.balance)} (Minus)'
                            : 'Rp0 (Habis)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: a.isNegative
                              ? AppColors.risk
                              : AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => context.go('/transactions/accounts'),
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: const Text('Kelola Akun'),
              style: TextButton.styleFrom(
                foregroundColor: color,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingDetectedBanner extends StatelessWidget {
  const _PendingDetectedBanner({required this.pendingList});

  final List<PendingTransaction> pendingList;

  @override
  Widget build(BuildContext context) {
    final int count = pendingList.length;
    final String sources =
        pendingList.map((PendingTransaction p) => p.source).toSet().join(', ');

    return AppCard(
      color: AppColors.primarySoft,
      borderColor: AppColors.primary.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(14),
      onTap: () => context.push('/sync'),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.flash_on_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count Transaksi Terdeteksi Otomatis',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Dari $sources. Ketuk untuk meninjau dan menyimpan.',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
        ],
      ),
    );
  }
}
