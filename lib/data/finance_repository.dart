import 'dart:async';

import 'package:drift/drift.dart';

import 'app_database.dart';

/// Hasil pembagian pengeluaran hari kerja vs akhir pekan.
class WeekSplit {
  const WeekSplit({
    required this.weekdayExpense,
    required this.weekendExpense,
    required this.weekdayCount,
    required this.weekendCount,
  });

  final int weekdayExpense;
  final int weekendExpense;
  final int weekdayCount;
  final int weekendCount;
}

/// Akun beserta informasi saldo terkini.
class AccountWithBalance {
  const AccountWithBalance({
    required this.account,
    required this.balance,
  });

  final Account account;
  final int balance;

  /// Saldo habis (tepat Rp0).
  bool get isDepleted => balance == 0;

  /// Saldo minus (kurang dari Rp0).
  bool get isNegative => balance < 0;

  /// Saldo kritis (habis atau minus).
  bool get isLowOrDepleted => balance <= 0;
}

/// Akun, transaksi, dan goal tabungan (PRD §20, §21, §28).
class FinanceRepository {
  FinanceRepository(this._db);

  final AppDatabase _db;

  // ---------------------------------------------------------------------
  // Accounts
  // ---------------------------------------------------------------------

  Stream<List<Account>> watchAccounts(int userId) =>
      (_db.accounts.select()..where((a) => a.userId.equals(userId))
            ..orderBy([(a) => OrderingTerm.asc(a.id)]))
          .watch();

  Future<List<Account>> accounts(int userId) =>
      (_db.accounts.select()..where((a) => a.userId.equals(userId))).get();

  /// Saldo sebuah akun, ikut berubah saat akun / transaksi berubah.
  Stream<int> watchAccountBalance(int accountId) {
    late final StreamController<int> controller;
    StreamSubscription<List<Account>>? accountsSub;
    StreamSubscription<List<Transaction>>? txSub;

    Future<void> emit() async {
      if (controller.isClosed) return;
      controller.add(await accountBalance(accountId));
    }

    controller = StreamController<int>(
      onListen: () {
        emit();
        accountsSub = _db.accounts.select().watch().listen((_) => emit());
        txSub = _db.transactions.select().watch().listen((_) => emit());
      },
      onCancel: () async {
        await accountsSub?.cancel();
        await txSub?.cancel();
      },
    );
    return controller.stream;
  }

  /// Seluruh akun beserta saldo terkini masing-masing.
  Future<List<AccountWithBalance>> accountsWithBalance(int userId) async {
    final List<Account> list = await accounts(userId);
    final List<AccountWithBalance> res = <AccountWithBalance>[];
    for (final Account a in list) {
      final int bal = a.openingBalance + await _db.netMovement(a.id);
      res.add(AccountWithBalance(account: a, balance: bal));
    }
    return res;
  }

  /// Stream seluruh akun beserta saldo masing-masing, realtime saat transaksi/akun berubah.
  Stream<List<AccountWithBalance>> watchAccountsWithBalance(int userId) {
    late final StreamController<List<AccountWithBalance>> controller;
    StreamSubscription<List<Account>>? accountsSub;
    StreamSubscription<List<Transaction>>? txSub;

    Future<void> emit() async {
      if (controller.isClosed) return;
      controller.add(await accountsWithBalance(userId));
    }

    controller = StreamController<List<AccountWithBalance>>(
      onListen: () {
        emit();
        accountsSub = _db.accounts.select().watch().listen((_) => emit());
        txSub = _db.transactions.select().watch().listen((_) => emit());
      },
      onCancel: () async {
        await accountsSub?.cancel();
        await txSub?.cancel();
      },
    );
    return controller.stream;
  }

  Future<int> accountBalance(int accountId) async {
    final Account account = await (_db.accounts.select()
          ..where((a) => a.id.equals(accountId)))
        .getSingle();
    final int net = await _db.netMovement(accountId);
    return account.openingBalance + net;
  }

  Future<int> totalBalance(int userId) async {
    final List<Account> list = await accounts(userId);
    int total = 0;
    for (final Account a in list) {
      total += a.openingBalance + await _db.netMovement(a.id);
    }
    return total;
  }

  /// Total saldo seluruh akun, ikut berubah saat data berubah.
  Stream<int> watchTotalBalance(int userId) {
    late final StreamController<int> controller;
    StreamSubscription<List<Account>>? accountsSub;
    StreamSubscription<List<Transaction>>? txSub;

    Future<void> emit() async {
      if (controller.isClosed) return;
      controller.add(await totalBalance(userId));
    }

    controller = StreamController<int>(
      onListen: () {
        emit();
        accountsSub = _db.accounts.select().watch().listen((_) => emit());
        txSub = _db.transactions.select().watch().listen((_) => emit());
      },
      onCancel: () async {
        await accountsSub?.cancel();
        await txSub?.cancel();
      },
    );
    return controller.stream;
  }

  Future<int> addAccount(
    int userId, {
    required String name,
    required AccountType type,
    int openingBalance = 0,
  }) =>
      _db.into(_db.accounts).insert(
            AccountsCompanion.insert(
              userId: userId,
              name: name.trim(),
              type: Value(type.value),
              openingBalance: Value(openingBalance),
            ),
          );

  Future<void> updateAccount(
    int id, {
    required String name,
    required AccountType type,
    required int openingBalance,
  }) =>
      (_db.accounts.update()..where((a) => a.id.equals(id))).write(
        AccountsCompanion(
          name: Value(name.trim()),
          type: Value(type.value),
          openingBalance: Value(openingBalance),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> deleteAccount(int id) =>
      (_db.accounts.delete()..where((a) => a.id.equals(id))).go();

  // ---------------------------------------------------------------------
  // Categories
  // ---------------------------------------------------------------------

  Stream<List<Category>> watchCategories(int userId) =>
      (_db.categories.select()..where((c) => c.userId.equals(userId))
            ..orderBy([
              (c) => OrderingTerm.asc(c.type),
              (c) => OrderingTerm.asc(c.colorIndex),
              (c) => OrderingTerm.asc(c.id),
            ]))
          .watch();

  Future<int> addCategory(
    int userId, {
    required String name,
    required CategoryType type,
    String icon = 'category',
    int colorIndex = 6,
  }) =>
      _db.into(_db.categories).insert(
            CategoriesCompanion.insert(
              userId: userId,
              name: name.trim(),
              type: type.value,
              icon: Value(icon),
              colorIndex: Value(colorIndex),
            ),
          );

  Future<void> deleteCategory(int id) =>
      (_db.categories.delete()..where((c) => c.id.equals(id))).go();

  // ---------------------------------------------------------------------
  // Transactions
  // ---------------------------------------------------------------------

  Stream<List<Transaction>> watchTransactions(
    int userId, {
    TxType? type,
    int? categoryId,
    int? accountId,
    String? search,
    DateTime? from,
    DateTime? to,
    int limit = 0,
  }) {
    final SimpleSelectStatement<$TransactionsTable, Transaction> q =
        _db.transactions.select();
    q.where((t) => t.userId.equals(userId));

    if (type != null) q.where((t) => t.type.equals(type.value));
    if (categoryId != null) q.where((t) => t.categoryId.equals(categoryId));
    if (accountId != null) q.where((t) => t.accountId.equals(accountId));
    if (from != null) {
      q.where((t) => t.transactionDate.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      q.where((t) => t.transactionDate.isSmallerOrEqualValue(to));
    }
    if (search != null && search.trim().isNotEmpty) {
      final String s = '%${search.trim()}%';
      final int? amountOnly = int.tryParse(search.trim());
      q.where((Transactions t) {
        final Expression<bool> descMatch = t.description.like(s);
        if (amountOnly == null) return descMatch;
        return descMatch | t.amount.equals(amountOnly);
      });
    }

    q.orderBy([
      (t) => OrderingTerm.desc(t.transactionDate),
      (t) => OrderingTerm.desc(t.id),
    ]);
    if (limit > 0) q.limit(limit);

    return q.watch();
  }

  Future<int> addTransaction({
    required int userId,
    required int accountId,
    required int categoryId,
    required TxType type,
    required int amount,
    required DateTime date,
    String? description,
  }) =>
      _db.into(_db.transactions).insert(
            TransactionsCompanion.insert(
              userId: userId,
              accountId: accountId,
              categoryId: categoryId,
              type: type.value,
              amount: amount,
              transactionDate: date,
              description: Value(description?.trim().isEmpty ?? true
                  ? null
                  : description!.trim()),
            ),
          );

  Future<void> updateTransaction(
    int id, {
    required int accountId,
    required int categoryId,
    required TxType type,
    required int amount,
    required DateTime date,
    String? description,
  }) =>
      (_db.transactions.update()..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(
          accountId: Value(accountId),
          categoryId: Value(categoryId),
          type: Value(type.value),
          amount: Value(amount),
          transactionDate: Value(date),
          description: Value(
              description?.trim().isEmpty ?? true ? null : description!.trim()),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> deleteTransaction(int id) =>
      (_db.transactions.delete()..where((t) => t.id.equals(id))).go();

  // ---------------------------------------------------------------------
  // Aggregate untuk dashboard
  // ---------------------------------------------------------------------

  /// Total income & expense pada rentang [from, to].
  Future<({int income, int expense})> totalsInRange(
    int userId,
    DateTime from,
    DateTime to,
  ) async {
    final List<Transaction> rows = await (_db.transactions.select()
          ..where((t) =>
              t.userId.equals(userId) &
              t.transactionDate.isBiggerOrEqualValue(from) &
              t.transactionDate.isSmallerOrEqualValue(to)))
        .get();
    int income = 0;
    int expense = 0;
    for (final Transaction t in rows) {
      if (t.type == TxType.income.value) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return (income: income, expense: expense);
  }

  /// Pengeluaran per hari dalam rentang — untuk cash flow chart.
  Future<List<({DateTime day, int income, int expense})>> dailyFlow(
    int userId,
    DateTime from,
    DateTime to,
  ) async {
    final List<Transaction> rows = await (_db.transactions.select()
          ..where((t) =>
              t.userId.equals(userId) &
              t.transactionDate.isBiggerOrEqualValue(from) &
              t.transactionDate.isSmallerOrEqualValue(to)))
        .get();

    final Map<DateTime, ({int income, int expense})> byDay =
        <DateTime, ({int income, int expense})>{};
    for (int i = 0; i <= to.difference(from).inDays; i++) {
      final DateTime d = DateTime(from.year, from.month, from.day + i);
      byDay[d] = (income: 0, expense: 0);
    }
    for (final Transaction t in rows) {
      final DateTime d =
          DateTime(t.transactionDate.year, t.transactionDate.month, t.transactionDate.day);
      final ({int income, int expense}) prev =
          byDay[d] ?? (income: 0, expense: 0);
      byDay[d] = t.type == TxType.income.value
          ? (income: prev.income + t.amount, expense: prev.expense)
          : (income: prev.income, expense: prev.expense + t.amount);
    }
    final List<({DateTime day, int income, int expense})> out =
        byDay.entries
            .map((MapEntry<DateTime, ({int income, int expense})> e) =>
                (day: e.key, income: e.value.income, expense: e.value.expense))
            .toList()
      ..sort((a, b) => a.day.compareTo(b.day));
    return out;
  }

  /// Pengeluaran per kategori dalam bulan berjalan.
  Future<List<({Category category, int amount})>> expenseByCategory(
    int userId,
    DateTime from,
    DateTime to,
  ) async {
    final JoinedSelectStatement q = _db.transactions.select().join([
      innerJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
    ])
      ..where(_db.transactions.userId.equals(userId) &
          _db.transactions.type.equals(TxType.expense.value) &
          _db.transactions.transactionDate.isBiggerOrEqualValue(from) &
          _db.transactions.transactionDate.isSmallerOrEqualValue(to));

    final List<TypedResult> rows = await q.get();
    final Map<int, ({Category category, int amount})> out =
        <int, ({Category category, int amount})>{};
    for (final TypedResult row in rows) {
      final Category c = row.readTable(_db.categories);
      final int amount = row.read(_db.transactions.amount) ?? 0;
      final ({Category category, int amount})? prev = out[c.id];
      out[c.id] = (
        category: c,
        amount: prev == null ? amount : prev.amount + amount,
      );
    }
    final List<({Category category, int amount})> list = out.values.toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }

  /// Total expense per bulan terakhir [count] bulan — spending trend.
  Future<List<({DateTime month, int expense})>> monthlyExpense(
    int userId,
    int count,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime from = DateTime(now.year, now.month - (count - 1), 1);
    final List<Transaction> rows = await (_db.transactions.select()
          ..where((t) =>
              t.userId.equals(userId) &
              t.type.equals(TxType.expense.value) &
              t.transactionDate.isBiggerOrEqualValue(from)))
        .get();

    final Map<DateTime, int> out = <DateTime, int>{};
    for (int i = 0; i < count; i++) {
      out[DateTime(now.year, now.month - (count - 1 - i), 1)] = 0;
    }
    for (final Transaction t in rows) {
      final DateTime m = DateTime(t.transactionDate.year, t.transactionDate.month);
      out[m] = (out[m] ?? 0) + t.amount;
    }
    return out.entries
        .map((MapEntry<DateTime, int> e) =>
            (month: e.key, expense: e.value))
        .toList()
      ..sort((a, b) => a.month.compareTo(b.month));
  }

  Future<int> expenseOnDay(int userId, DateTime day) async {
    final DateTime from = DateTime(day.year, day.month, day.day);
    final DateTime to = from.add(const Duration(days: 1));
    final List<Transaction> rows = await (_db.transactions.select()
          ..where((t) =>
              t.userId.equals(userId) &
              t.type.equals(TxType.expense.value) &
              t.transactionDate.isBiggerOrEqualValue(from) &
              t.transactionDate.isSmallerThanValue(to)))
        .get();
    return rows.fold<int>(0, (int s, Transaction t) => s + t.amount);
  }

  /// Pengeluaran hari kerja vs akhir pekan dalam rentang (PRD §19).
  Future<WeekSplit> weekSplit(
    int userId,
    DateTime from,
    DateTime to,
  ) async {
    final List<Transaction> rows = await (_db.transactions.select()
          ..where((t) =>
              t.userId.equals(userId) &
              t.type.equals(TxType.expense.value) &
              t.transactionDate.isBiggerOrEqualValue(from) &
              t.transactionDate.isSmallerOrEqualValue(to)))
        .get();

    int weekdayExpense = 0, weekendExpense = 0;
    int weekdayCount = 0, weekendCount = 0;
    final Set<DateTime> seenWeekday = <DateTime>{};
    final Set<DateTime> seenWeekend = <DateTime>{};

    for (final Transaction t in rows) {
      final DateTime d = DateTime(
          t.transactionDate.year, t.transactionDate.month, t.transactionDate.day);
      final int weekday = d.weekday;
      if (weekday == DateTime.saturday || weekday == DateTime.sunday) {
        weekendExpense += t.amount;
        seenWeekend.add(d);
      } else {
        weekdayExpense += t.amount;
        seenWeekday.add(d);
      }
    }
    weekdayCount = seenWeekday.isEmpty ? 0 : seenWeekday.length;
    weekendCount = seenWeekend.isEmpty ? 0 : seenWeekend.length;

    return WeekSplit(
      weekdayExpense: weekdayExpense,
      weekendExpense: weekendExpense,
      weekdayCount: weekdayCount,
      weekendCount: weekendCount,
    );
  }

  // ---------------------------------------------------------------------
  // Savings goal (PRD §28)
  // ---------------------------------------------------------------------

  Stream<List<SavingsGoal>> watchGoals(int userId) =>
      (_db.savingsGoals.select()..where((g) => g.userId.equals(userId))
            ..orderBy([(g) => OrderingTerm.asc(g.id)]))
          .watch();

  Future<int> addGoal(
    int userId, {
    required String name,
    required int targetAmount,
    int currentAmount = 0,
    DateTime? targetDate,
  }) =>
      _db.into(_db.savingsGoals).insert(
            SavingsGoalsCompanion.insert(
              userId: userId,
              name: name.trim(),
              targetAmount: targetAmount,
              currentAmount: Value(currentAmount),
              targetDate: Value(targetDate),
            ),
          );

  Future<void> updateGoal(
    int id, {
    required String name,
    required int targetAmount,
    required int currentAmount,
    DateTime? targetDate,
  }) =>
      (_db.savingsGoals.update()..where((g) => g.id.equals(id))).write(
        SavingsGoalsCompanion(
          name: Value(name.trim()),
          targetAmount: Value(targetAmount),
          currentAmount: Value(currentAmount),
          targetDate: Value(targetDate),
        ),
      );

  Future<void> deleteGoal(int id) =>
      (_db.savingsGoals.delete()..where((g) => g.id.equals(id))).go();
}

extension on AppDatabase {
  Future<int> netMovement(int accountId) async {
    final List<Transaction> rows = await (transactions.select()
          ..where((t) => t.accountId.equals(accountId)))
        .get();
    return rows.fold<int>(
        0,
        (int s, Transaction t) =>
            s + (t.type == TxType.income.value ? t.amount : -t.amount));
  }
}
