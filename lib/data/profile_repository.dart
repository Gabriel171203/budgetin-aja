import 'package:drift/drift.dart';

import 'app_database.dart';

/// Profil user & preferensi (PRD §11, §33).
class ProfileRepository {
  ProfileRepository(this._db);

  final AppDatabase _db;

  Stream<User> watchUser(int userId) =>
      (_db.users.select()..where((u) => u.id.equals(userId))).watchSingle();

  Future<User> userById(int userId) =>
      (_db.users.select()..where((u) => u.id.equals(userId))).getSingle();

  Future<void> saveOnboarding({
    required int userId,
    required String status,
    required int monthlyIncome,
    required List<String> moneySources,
    required List<String> financialGoals,
  }) async {
    await (_db.users.update()..where((u) => u.id.equals(userId))).write(
      UsersCompanion(
        status: Value(status),
        monthlyIncome: Value(monthlyIncome),
        moneySources: Value(moneySources.join('|')),
        financialGoals: Value(financialGoals.join('|')),
        onboarded: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> setMonthlyIncome(int userId, int amount) =>
      (_db.users.update()..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          monthlyIncome: Value(amount),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> setDailyReminder(int userId, bool enabled) =>
      (_db.users.update()..where((u) => u.id.equals(userId))).write(
        UsersCompanion(
          dailyReminder: Value(enabled),
          updatedAt: Value(DateTime.now()),
        ),
      );

  static List<String> splitList(String raw) =>
      raw.isEmpty ? const <String>[] : raw.split('|');
}
