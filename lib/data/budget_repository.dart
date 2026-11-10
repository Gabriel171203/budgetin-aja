import 'package:drift/drift.dart';

import 'app_database.dart';

/// Budget bulanan (PRD §25–§26) dan rekomendasi budget (PRD §26).
class BudgetRepository {
  BudgetRepository(this._db);

  final AppDatabase _db;

  Stream<List<Budget>> watchBudgets(int userId, int monthKey) =>
      (_db.budgets.select()
            ..where((b) => b.userId.equals(userId) & b.monthKey.equals(monthKey))
            ..orderBy([(b) => OrderingTerm.asc(b.id)]))
          .watch();

  Future<List<Budget>> budgets(int userId, int monthKey) =>
      (_db.budgets.select()
            ..where((b) => b.userId.equals(userId) & b.monthKey.equals(monthKey)))
          .get();

  Future<void> upsert({
    required int userId,
    required int categoryId,
    required int monthKey,
    required int amount,
  }) async {
    final Budget? existing = await (_db.budgets.select()
          ..where((b) =>
              b.userId.equals(userId) &
              b.categoryId.equals(categoryId) &
              b.monthKey.equals(monthKey)))
        .getSingleOrNull();
    if (existing == null) {
      await _db.into(_db.budgets).insert(
            BudgetsCompanion.insert(
              userId: userId,
              categoryId: categoryId,
              monthKey: monthKey,
              amount: amount,
            ),
          );
    } else {
      await (_db.budgets.update()..where((b) => b.id.equals(existing.id)))
          .write(BudgetsCompanion(
        amount: Value(amount),
        updatedAt: Value(DateTime.now()),
      ));
    }
  }

  Future<void> delete(int id) =>
      (_db.budgets.delete()..where((b) => b.id.equals(id))).go();

  // ---------------------------------------------------------------------
  // Rekomendasi budget (PRD §26) — persentase dari pemasukan.
  // ---------------------------------------------------------------------

  static const Map<String, double> kRecommendationRatio = <String, double>{
    'Food': 0.32,
    'Transportation': 0.12,
    'Education': 0.10,
    'Bills': 0.12,
    'Lifestyle': 0.08,
    'Housing': 0.16,
    'Others': 0.10,
  };

  /// Nominal rekomendasi per kategori.
  static List<({String label, double ratio, int amount})> recommend(
    int monthlyIncome,
  ) =>
      kRecommendationRatio.entries
          .map((MapEntry<String, double> e) => (
                label: e.key,
                ratio: e.value,
                amount: (monthlyIncome * e.value).round(),
              ))
          .toList();
}
