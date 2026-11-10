import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ---------------------------------------------------------------------------
// Enums domain
// ---------------------------------------------------------------------------

/// Jenis akun / sumber uang (PRD §20).
enum AccountType {
  cash('CASH'),
  bank('BANK'),
  eWallet('EWALLET'),
  other('OTHER');

  const AccountType(this.value);
  final String value;

  static AccountType fromValue(String v) => AccountType.values.firstWhere(
        (AccountType e) => e.value == v,
        orElse: () => AccountType.other,
      );

  String get label => switch (this) {
        AccountType.cash => 'Tunai',
        AccountType.bank => 'Bank',
        AccountType.eWallet => 'E-wallet',
        AccountType.other => 'Lainnya',
      };
}

/// Jenis transaksi (PRD §21).
enum TxType {
  income('INCOME'),
  expense('EXPENSE');

  const TxType(this.value);
  final String value;

  static TxType fromValue(String v) =>
      v == 'INCOME' ? TxType.income : TxType.expense;
}

enum CategoryType {
  income('INCOME'),
  expense('EXPENSE');

  const CategoryType(this.value);
  final String value;

  static CategoryType fromValue(String v) =>
      v == 'INCOME' ? CategoryType.income : CategoryType.expense;
}

// ---------------------------------------------------------------------------
// Tabel
// ---------------------------------------------------------------------------

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 2, max: 80)();
  TextColumn get email => text().unique()();
  TextColumn get passwordHash => text()();
  TextColumn get profilePhoto => text().nullable()();
  BoolColumn get onboarded => boolean().withDefault(const Constant(false))();

  // Hasil onboarding (PRD §11).
  TextColumn get status => text().nullable()();
  IntColumn get monthlyIncome => integer().withDefault(const Constant(0))();
  TextColumn get moneySources => text().withDefault(const Constant(''))();
  TextColumn get financialGoals => text().withDefault(const Constant(''))();

  // Preferensi (PRD §33).
  BoolColumn get dailyReminder =>
      boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(DateTime.now)();
}

class Accounts extends Table {
  IntColumn get id =>
      integer().autoIncrement()();
  IntColumn get userId =>
      integer().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get type => text().withDefault(const Constant('CASH'))();

  /// Saldo awal saat akun dibuat. Saldo akhir = awal + Σ income − Σ expense.
  IntColumn get openingBalance => integer().withDefault(const Constant(0))();
  TextColumn get currency => text().withDefault(const Constant('IDR'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(DateTime.now)();
}

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId =>
      integer().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 60)();
  TextColumn get type => text()();
  TextColumn get icon => text().withDefault(const Constant('category'))();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId =>
      integer().references(Users, #id, onDelete: KeyAction.cascade)();
  IntColumn get accountId =>
      integer().references(Accounts, #id, onDelete: KeyAction.cascade)();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  IntColumn get amount => integer()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get transactionDate => dateTime()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(DateTime.now)();
}

class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId =>
      integer().references(Users, #id, onDelete: KeyAction.cascade)();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.cascade)();

  /// `YYYYMM`, mis. `202610`.
  IntColumn get monthKey => integer()();
  IntColumn get amount => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt =>
      dateTime().clientDefault(DateTime.now)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {userId, categoryId, monthKey},
      ];
}

class SavingsGoals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId =>
      integer().references(Users, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text().withLength(min: 1, max: 80)();
  IntColumn get targetAmount => integer()();
  IntColumn get currentAmount => integer().withDefault(const Constant(0))();
  DateTimeColumn get targetDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// ---------------------------------------------------------------------------
// Database
// ---------------------------------------------------------------------------

AppDatabase buildDatabase() => AppDatabase(driftDatabase(name: 'mahasiswaku'));

@DriftDatabase(
  tables: [Users, Accounts, Categories, Transactions, Budgets, SavingsGoals],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
