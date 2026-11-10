import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/format.dart';
import '../data/app_database.dart';
import '../data/finance_repository.dart';
import '../data/providers.dart';
import '../state/dashboard_providers.dart';

class CategorySlice {
  const CategorySlice({
    required this.category,
    required this.amount,
    required this.share,
  });

  final Category category;
  final int amount;
  final double share;
}

class BudgetPerfRow {
  const BudgetPerfRow({
    required this.category,
    required this.budget,
    required this.actual,
  });

  final Category category;
  final int budget;
  final int actual;

  double get percent => budget == 0 ? 0 : (actual / budget) * 100;
  bool get isOver => actual > budget;
}

class AnalyticsData {
  const AnalyticsData({
    required this.income,
    required this.expense,
    required this.savings,
    required this.prevExpense,
    required this.categorySlices,
    required this.trend,
    required this.budgetRows,
    required this.budgetUsage,
    required this.topRise,
    required this.dailyFlow,
    required this.week,
  });

  final int income;
  final int expense;
  final int savings;
  final int prevExpense;
  final List<CategorySlice> categorySlices;
  final List<({DateTime month, int expense})> trend;
  final List<BudgetPerfRow> budgetRows;
  final double budgetUsage;
  final ({String name, int diff})? topRise;
  final List<({DateTime day, int income, int expense})> dailyFlow;
  final WeekSplit week;

  int get diffVsPrev => expense - prevExpense;

  double get diffPercent => prevExpense == 0
      ? 0
      : ((expense - prevExpense) / prevExpense) * 100;

  String get comparisonSummary {
    if (prevExpense == 0) return 'Belum ada pembanding bulan lalu.';
    final int diff = diffVsPrev;
    final String direction = diff >= 0 ? 'naik' : 'turun';
    String s =
        'Pengeluaran bulan ini $direction ${Format.rupiah(diff.abs())} '
        '(${Format.percent(diffPercent.abs(), decimalDigits: 1)}) '
        'dibanding bulan lalu.';
    final ({String name, int diff})? rise = topRise;
    if (rise != null && rise.diff > 0) {
      s += ' Kenaikan terbesar dari ${rise.name} '
          '(+${Format.rupiah(rise.diff)}).';
    }
    return s;
  }

  String get trendSummary {
    if (trend.length < 2) return 'Belum cukup data untuk tren.';
    final List<int> values = trend.map((e) => e.expense).toList();
    bool rising = true;
    bool falling = true;
    for (int i = 1; i < values.length; i++) {
      if (values[i] < values[i - 1]) rising = false;
      if (values[i] > values[i - 1]) falling = false;
    }
    if (rising) {
      return 'Pengeluaran kamu meningkat dalam ${values.length} bulan terakhir.';
    }
    if (falling) {
      return 'Pengeluaran kamu menurun dalam ${values.length} bulan terakhir.';
    }
    return 'Pengeluaran kamu naik-turun, tidak dalam satu arah.';
  }

  String get weekdayWeekendSummary {
    if (week.weekdayCount == 0 || week.weekendCount == 0) {
      return 'Belum cukup data hari kerja vs akhir pekan.';
    }
    final double wd = week.weekdayExpense / week.weekdayCount;
    final double we = week.weekendExpense / week.weekendCount;
    if (we > wd * 1.2) {
      return 'Kamu menghabiskan lebih banyak di akhir pekan '
          '(${Format.rupiah(we)}/hari) dibanding hari biasa '
          '(${Format.rupiah(wd)}/hari).';
    }
    if (wd > we * 1.2) {
      return 'Pengeluaran hari biasamu lebih tinggi '
          '(${Format.rupiah(wd)}/hari) dibanding akhir pekan '
          '(${Format.rupiah(we)}/hari).';
    }
    return 'Pengeluaran hari kerja dan akhir pekan relatif seimbang.';
  }
}

/// Data analytics bulan berjalan (PRD §18).
final FutureProvider<AnalyticsData?> analyticsProvider =
    FutureProvider<AnalyticsData?>((Ref ref) async {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return null;

  ref.watch(monthTransactionsProvider);
  ref.watch(monthBudgetsProvider);
  ref.watch(categoriesProvider);
  ref.watch(accountsProvider);

  final FinanceRepository repo = ref.watch(financeRepositoryProvider);
  final DateTime now = DateTime.now();
  final DateTime from = Month.firstDay(now);
  final DateTime to = Month.lastDay(now).add(const Duration(days: 1));
  final DateTime prevFrom = DateTime(now.year, now.month - 1, 1);
  final DateTime prevTo = DateTime(now.year, now.month, 1);

  final ({int income, int expense}) month =
      await repo.totalsInRange(userId, from, to);
  final ({int income, int expense}) prev =
      await repo.totalsInRange(userId, prevFrom, prevTo);

  final List<({Category category, int amount})> byCat =
      await repo.expenseByCategory(userId, from, to);
  final List<({Category category, int amount})> prevByCat =
      await repo.expenseByCategory(userId, prevFrom, prevTo);

  final int total = month.expense;
  final List<CategorySlice> slices = <CategorySlice>[
    for (final ({Category category, int amount}) e in byCat)
      CategorySlice(
        category: e.category,
        amount: e.amount,
        share: total == 0 ? 0 : (e.amount / total) * 100,
      ),
  ];

  // Kenaikan terbesar per kategori.
  final Map<int, int> prevMap = <int, int>{
    for (final ({Category category, int amount}) e in prevByCat)
      e.category.id: e.amount,
  };
  ({String name, int diff})? topRise;
  for (final ({Category category, int amount}) e in byCat) {
    final int diff = e.amount - (prevMap[e.category.id] ?? 0);
    if (diff > 0 && (topRise == null || diff > topRise.diff)) {
      topRise = (name: e.category.name, diff: diff);
    }
  }

  final List<({DateTime month, int expense})> trend =
      await repo.monthlyExpense(userId, 6);

  final List<Budget> budgetRows = await ref
      .watch(budgetRepositoryProvider)
      .budgets(userId, Month.key(now));
  final Map<int, int> actualMap = <int, int>{
    for (final ({Category category, int amount}) e in byCat)
      e.category.id: e.amount,
  };
  final Map<int, Category> catById = <int, Category>{
    for (final Category c
        in ref.watch(categoriesProvider).valueOrNull ?? const <Category>[])
      c.id: c,
  };

  final List<BudgetPerfRow> perf = <BudgetPerfRow>[];
  int totalBudget = 0;
  int totalUsed = 0;
  for (final Budget b in budgetRows) {
    final Category? cat = catById[b.categoryId];
    if (cat == null) continue;
    final int actual = actualMap[b.categoryId] ?? 0;
    perf.add(BudgetPerfRow(
        category: cat, budget: b.amount, actual: actual));
    totalBudget += b.amount;
    totalUsed += actual > b.amount ? b.amount : actual;
  }

  return AnalyticsData(
    income: month.income,
    expense: month.expense,
    savings: month.income - month.expense,
    prevExpense: prev.expense,
    categorySlices: slices,
    trend: trend,
    budgetRows: perf,
    budgetUsage: totalBudget == 0 ? 0 : (totalUsed / totalBudget) * 100,
    topRise: topRise,
    dailyFlow: await repo.dailyFlow(userId, from, to),
    week: await repo.weekSplit(userId, from, to),
  );
});
