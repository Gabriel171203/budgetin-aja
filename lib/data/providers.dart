import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'auth_repository.dart';
import 'budget_repository.dart';
import 'finance_repository.dart';
import 'profile_repository.dart';

final Provider<AppDatabase> databaseProvider =
    Provider<AppDatabase>((Ref ref) {
  final AppDatabase db = buildDatabase();
  ref.onDispose(db.close);
  return db;
});

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>((Ref ref) =>
        AuthRepository(ref.watch(databaseProvider)));

final Provider<ProfileRepository> profileRepositoryProvider =
    Provider<ProfileRepository>((Ref ref) =>
        ProfileRepository(ref.watch(databaseProvider)));

final Provider<FinanceRepository> financeRepositoryProvider =
    Provider<FinanceRepository>((Ref ref) =>
        FinanceRepository(ref.watch(databaseProvider)));

final Provider<BudgetRepository> budgetRepositoryProvider =
    Provider<BudgetRepository>((Ref ref) =>
        BudgetRepository(ref.watch(databaseProvider)));

/// ID user yang sedang login. `null` = belum login.
final NotifierProvider<CurrentUserController, int?> currentUserProvider =
    NotifierProvider<CurrentUserController, int?>(CurrentUserController.new);

class CurrentUserController extends Notifier<int?> {
  @override
  int? build() => null;

  void setId(int? id) => state = id;
}

/// Kategori milik user login.
final StreamProvider<List<Category>> categoriesProvider =
    StreamProvider<List<Category>>((Ref ref) {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return const Stream.empty();
  return ref.watch(financeRepositoryProvider).watchCategories(userId);
});

/// Kategori expense saja.
final Provider<List<Category>> expenseCategoriesProvider =
    Provider<List<Category>>((Ref ref) => ref
        .watch(categoriesProvider)
        .valueOrNull
        ?.where((Category c) => c.type == CategoryType.expense.value)
        .toList() ??
    const <Category>[]);

final Provider<List<Category>> incomeCategoriesProvider =
    Provider<List<Category>>((Ref ref) => ref
        .watch(categoriesProvider)
        .valueOrNull
        ?.where((Category c) => c.type == CategoryType.income.value)
        .toList() ??
    const <Category>[]);
