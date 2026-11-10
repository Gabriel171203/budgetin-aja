import 'dart:async';
import 'dart:ffi';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keuangan_app/data/app_database.dart';
import 'package:keuangan_app/data/finance_repository.dart';
import 'package:sqlite3/open.dart';

/// Unit test butuh `libsqlite3` milik host. Paket dev sering hanya
/// menyediakan `libsqlite3.so.0`, jadi cari kandidat yang ada.
void _ensureSqlite() {
  if (!Platform.isLinux) return;
  const List<String> candidates = <String>[
    '/usr/lib/x86_64-linux-gnu/libsqlite3.so.0',
    '/usr/lib/x86_64-linux-gnu/libsqlite3.so',
    '/usr/lib64/libsqlite3.so.0',
    '/usr/lib/libsqlite3.so.0',
  ];
  for (final String path in candidates) {
    if (File(path).existsSync()) {
      open.overrideFor(OperatingSystem.linux, () => DynamicLibrary.open(path));
      return;
    }
  }
}

void main() {
  setUpAll(_ensureSqlite);

  late AppDatabase db;
  late FinanceRepository repo;
  late int userId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = FinanceRepository(db);
    userId = await db.into(db.users).insert(
          UsersCompanion.insert(
            name: 'Gabriel',
            email: 'gabriel@kampus.ac.id',
            passwordHash: 'x',
          ),
        );
  });

  tearDown(() => db.close());

  test('watchAccountBalance mengirim saldo akun', () async {
    final int accountId = await repo.addAccount(
      userId,
      name: 'Tunai',
      type: AccountType.cash,
      openingBalance: 150000,
    );

    expect(
      await repo
          .watchAccountBalance(accountId)
          .first
          .timeout(const Duration(seconds: 3)),
      150000,
    );
  });

  test('watchTotalBalance mengirim total dan ikut berubah saat ada transaksi',
      () async {
    final int accountId = await repo.addAccount(
      userId,
      name: 'Tunai',
      type: AccountType.cash,
      openingBalance: 150000,
    );
    final int categoryId = await repo.addCategory(
      userId,
      name: 'Makan',
      type: CategoryType.expense,
    );

    final List<int> seen = <int>[];
    final Completer<void> reached = Completer<void>();
    final StreamSubscription<int> sub = repo.watchTotalBalance(userId).listen(
      (int value) {
        seen.add(value);
        if (value == 130000 && !reached.isCompleted) reached.complete();
      },
    );
    addTearDown(sub.cancel);

    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(seen, isNotEmpty);
    expect(seen.first, 150000);

    await repo.addTransaction(
      userId: userId,
      accountId: accountId,
      categoryId: categoryId,
      type: TxType.expense,
      amount: 20000,
      date: DateTime.now(),
    );

    await reached.future.timeout(const Duration(seconds: 3));
    expect(seen.last, 130000);
  });

  test('accountsWithBalance mendeteksi akun habis dan minus dengan tepat',
      () async {
    final int accTunai = await repo.addAccount(
      userId,
      name: 'Tunai',
      type: AccountType.cash,
      openingBalance: 0,
    );
    final int accBank = await repo.addAccount(
      userId,
      name: 'Bank',
      type: AccountType.bank,
      openingBalance: 10000,
    );
    final int categoryId = await repo.addCategory(
      userId,
      name: 'Makan',
      type: CategoryType.expense,
    );

    // Pengeluaran 30.000 pada bank dengan saldo 10.000 -> saldo menjadi -20.000
    await repo.addTransaction(
      userId: userId,
      accountId: accBank,
      categoryId: categoryId,
      type: TxType.expense,
      amount: 30000,
      date: DateTime.now(),
    );

    final List<AccountWithBalance> list =
        await repo.accountsWithBalance(userId);
    final AccountWithBalance tunai =
        list.firstWhere((a) => a.account.id == accTunai);
    final AccountWithBalance bank =
        list.firstWhere((a) => a.account.id == accBank);

    expect(tunai.balance, 0);
    expect(tunai.isDepleted, isTrue);
    expect(tunai.isNegative, isFalse);
    expect(tunai.isLowOrDepleted, isTrue);

    expect(bank.balance, -20000);
    expect(bank.isDepleted, isFalse);
    expect(bank.isNegative, isTrue);
    expect(bank.isLowOrDepleted, isTrue);
  });
}
