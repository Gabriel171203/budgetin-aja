import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/format.dart';
import '../data/app_database.dart';
import '../data/finance_repository.dart';
import '../data/providers.dart';
import '../domain/forecast.dart';
import '../domain/insight.dart';

// ---------------------------------------------------------------------------
// Stream dasar
// ---------------------------------------------------------------------------

/// Semua akun milik user login.
final StreamProvider<List<Account>> accountsProvider =
    StreamProvider<List<Account>>((Ref ref) {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return const Stream.empty();
  return ref.watch(financeRepositoryProvider).watchAccounts(userId);
});

/// Semua akun beserta saldo terkini milik user login.
final StreamProvider<List<AccountWithBalance>> accountsWithBalanceProvider =
    StreamProvider<List<AccountWithBalance>>((Ref ref) {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return const Stream.empty();
  return ref.watch(financeRepositoryProvider).watchAccountsWithBalance(userId);
});

/// Saldo total semua akun.
final StreamProvider<int> totalBalanceProvider = StreamProvider<int>((Ref ref) {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return Stream<int>.value(0);
  return ref.watch(financeRepositoryProvider).watchTotalBalance(userId);
});

/// Transaksi bulan berjalan.
final StreamProvider<List<Transaction>> monthTransactionsProvider =
    StreamProvider<List<Transaction>>((Ref ref) {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return const Stream.empty();
  final DateTime now = DateTime.now();
  return ref.watch(financeRepositoryProvider).watchTransactions(
        userId,
        from: Month.firstDay(now),
        to: Month.lastDay(now).add(const Duration(days: 1)),
      );
});

/// Transaksi terbaru (limit 8) untuk dashboard.
final StreamProvider<List<Transaction>> recentTransactionsProvider =
    StreamProvider<List<Transaction>>((Ref ref) {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return const Stream.empty();
  return ref
      .watch(financeRepositoryProvider)
      .watchTransactions(userId, limit: 8);
});

/// Budget bulan berjalan.
final StreamProvider<List<Budget>> monthBudgetsProvider =
    StreamProvider<List<Budget>>((Ref ref) {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return const Stream.empty();
  return ref
      .watch(budgetRepositoryProvider)
      .watchBudgets(userId, Month.key(DateTime.now()));
});

/// Savings goal.
final StreamProvider<List<SavingsGoal>> goalsProvider =
    StreamProvider<List<SavingsGoal>>((Ref ref) {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return const Stream.empty();
  return ref.watch(financeRepositoryProvider).watchGoals(userId);
});

// ---------------------------------------------------------------------------
// Turunan untuk dashboard
// ---------------------------------------------------------------------------

class BudgetProgress {
  const BudgetProgress({
    required this.category,
    required this.budget,
    required this.actual,
  });

  final Category category;
  final int budget;
  final int actual;

  double get percent => budget == 0 ? 0 : (actual / budget) * 100;
  int get remaining => budget - actual;
  bool get isOver => actual > budget;
}

class DashboardData {
  const DashboardData({
    required this.balance,
    required this.income,
    required this.expense,
    required this.forecast,
    required this.byCategory,
    required this.budgets,
    required this.insights,
    required this.dailyFlow,
    required this.recent,
    required this.budgetUsagePercent,
    required this.todayExpense,
    required this.user,
    required this.accountCount,
    this.accounts = const <AccountWithBalance>[],
  });

  final int balance;
  final int income;
  final int expense;
  final ForecastResult forecast;
  final List<({Category category, int amount})> byCategory;
  final List<BudgetProgress> budgets;
  final List<Insight> insights;
  final List<({DateTime day, int income, int expense})> dailyFlow;
  final List<Transaction> recent;
  final double budgetUsagePercent;
  final int todayExpense;
  final User user;

  /// Jumlah dompet/akun milik user — untuk empty state dashboard.
  final int accountCount;

  /// Semua akun milik user beserta saldonya.
  final List<AccountWithBalance> accounts;

  /// Daftar akun yang saldonya habis (Rp0) atau minus.
  List<AccountWithBalance> get lowBalanceAccounts =>
      accounts.where((AccountWithBalance a) => a.isLowOrDepleted).toList();

  int get savings => income - expense;
}

/// Orkestrasi seluruh data dashboard (PRD §12).
final FutureProvider<DashboardData?> dashboardProvider =
    FutureProvider<DashboardData?>((Ref ref) async {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return null;

  // Bergantung pada stream agar ikut ter-refresh saat data berubah.
  ref.watch(monthTransactionsProvider);
  ref.watch(accountsProvider);
  ref.watch(monthBudgetsProvider);
  ref.watch(categoriesProvider);
  ref.watch(recentTransactionsProvider);

  final FinanceRepository repo = ref.watch(financeRepositoryProvider);
  final User user =
      await ref.watch(profileRepositoryProvider).userById(userId);

  final DateTime now = DateTime.now();
  final DateTime from = Month.firstDay(now);
  final DateTime to = Month.lastDay(now).add(const Duration(days: 1));
  final DateTime prevFrom = DateTime(now.year, now.month - 1, 1);
  final DateTime prevTo = DateTime(now.year, now.month, 1);

  final int balance = await repo.totalBalance(userId);
  final List<Account> accountList = await repo.accounts(userId);
  final List<AccountWithBalance> accountsWithBal =
      await repo.accountsWithBalance(userId);
  final ({int income, int expense}) month =
      await repo.totalsInRange(userId, from, to);
  final ({int income, int expense}) prev =
      await repo.totalsInRange(userId, prevFrom, prevTo);

  final List<({Category category, int amount})> byCategory =
      await repo.expenseByCategory(userId, from, to);
  final List<({DateTime day, int income, int expense})> flow =
      await repo.dailyFlow(userId, to.subtract(const Duration(days: 30)), to);

  final List<Category> allCategories =
      ref.watch(categoriesProvider).valueOrNull ?? const <Category>[];
  final Map<int, Category> categoryById = <int, Category>{
    for (final Category c in allCategories) c.id: c,
  };
  final Map<int, int> actualByCategory = <int, int>{
    for (final ({Category category, int amount}) e in byCategory)
      e.category.id: e.amount,
  };

  final List<Budget> budgetRows = await ref
      .watch(budgetRepositoryProvider)
      .budgets(userId, Month.key(now));

  final List<BudgetProgress> progress = <BudgetProgress>[];
  int totalBudget = 0;
  int totalUsed = 0;
  for (final Budget b in budgetRows) {
    final Category? cat = categoryById[b.categoryId];
    if (cat == null) continue;
    final int actual = actualByCategory[b.categoryId] ?? 0;
    progress.add(
        BudgetProgress(category: cat, budget: b.amount, actual: actual));
    totalBudget += b.amount;
    totalUsed += actual > b.amount ? b.amount : actual;
  }
  final double usage =
      totalBudget == 0 ? 0 : (totalUsed / totalBudget) * 100;

  final ForecastResult forecast = ForecastCalculator.calculate(
    balance: balance,
    now: now,
    monthExpense: month.expense,
    monthIncome: month.income,
    budgetUsage: usage,
  );

  final int todayExpense = await repo.expenseOnDay(userId, now);
  final WeekSplit week = await repo.weekSplit(userId, from, to);
  final List<({Category category, int amount})> prevByCategory =
      await repo.expenseByCategory(userId, prevFrom, prevTo);

  final List<Insight> insights = InsightEngine.generate(
    InsightInput(
      monthExpense: month.expense,
      prevMonthExpense: prev.expense,
      byCategoryNow: <int, int>{
        for (final MapEntry<int, int> e in actualByCategory.entries) e.key: e.value,
      },
      byCategoryPrev: <int, int>{
        for (final ({Category category, int amount}) e in prevByCategory)
          e.category.id: e.amount,
      },
      budgetOver: <({int categoryId, String name, int budget, int actual})>[
        for (final BudgetProgress p in progress
            .where((BudgetProgress p) => p.isOver && p.budget > 0))
          (
            categoryId: p.category.id,
            name: p.category.name,
            budget: p.budget,
            actual: p.actual,
          ),
      ],
      weekdayExpense: week.weekdayExpense,
      weekendExpense: week.weekendExpense,
      weekdayCount: week.weekdayCount,
      weekendCount: week.weekendCount,
      todayExpense: todayExpense,
      dailyLimit: forecast.dailyLimit,
      dailyLimitExceeded:
          forecast.dailyLimit > 0 && todayExpense > forecast.dailyLimit,
      lowAccounts: <({String name, int balance, bool isNegative})>[
        for (final AccountWithBalance a
            in accountsWithBal.where((AccountWithBalance a) => a.isLowOrDepleted))
          (name: a.account.name, balance: a.balance, isNegative: a.isNegative),
      ],
    ),
    categoryNames: <int, String>{
      for (final Category c in allCategories) c.id: c.name,
    },
  );

  return DashboardData(
    balance: balance,
    income: month.income,
    expense: month.expense,
    forecast: forecast,
    byCategory: byCategory,
    budgets: progress,
    insights: insights,
    dailyFlow: flow,
    recent: ref.watch(recentTransactionsProvider).valueOrNull ??
        const <Transaction>[],
    budgetUsagePercent: usage,
    todayExpense: todayExpense,
    user: user,
    accountCount: accountList.length,
    accounts: accountsWithBal,
  );
});
