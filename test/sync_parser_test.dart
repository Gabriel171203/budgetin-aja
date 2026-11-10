import 'package:flutter_test/flutter_test.dart';
import 'package:keuangan_app/data/app_database.dart';
import 'package:keuangan_app/services/sync/bank_statement_parser.dart';
import 'package:keuangan_app/services/sync/notification_parser.dart';

void main() {
  group('NotificationParser', () {
    test('parse notifikasi DANA pengeluaran QRIS', () {
      final ParsedNotification? res = NotificationParser.parse(
        title: 'DANA',
        body: 'Kamu telah membayar Rp25.000 ke Kopi Kenangan',
      );

      expect(res, isNotNull);
      expect(res!.sourceApp, 'DANA');
      expect(res.amount, 25000);
      expect(res.type, TxType.expense);
      expect(res.suggestedAccountType, AccountType.eWallet);
      expect(res.suggestedCategoryKeyword, 'makan');
    });

    test('parse notifikasi GoPay pengeluaran ojol', () {
      final ParsedNotification? res = NotificationParser.parse(
        title: 'GoPay',
        body: 'Pembayaran Rp18.000 ke Gojek Ride berhasil!',
      );

      expect(res, isNotNull);
      expect(res!.sourceApp, 'GoPay');
      expect(res.amount, 18000);
      expect(res.type, TxType.expense);
      expect(res.suggestedCategoryKeyword, 'transport');
    });

    test('parse notifikasi BCA Mobile transaksi QRIS', () {
      final ParsedNotification? res = NotificationParser.parse(
        title: 'BCA mobile',
        body: 'QRIS: Berhasil transaksi Rp35.000 di Indomaret Point',
      );

      expect(res, isNotNull);
      expect(res!.sourceApp, 'BCA');
      expect(res.amount, 35000);
      expect(res.type, TxType.expense);
      expect(res.suggestedAccountType, AccountType.bank);
    });

    test('parse notifikasi transfer masuk (pemasukan)', () {
      final ParsedNotification? res = NotificationParser.parse(
        title: 'BCA mobile',
        body: 'Dana masuk: Berhasil menerima transfer Rp500.000 dari MAMA',
      );

      expect(res, isNotNull);
      expect(res!.sourceApp, 'BCA');
      expect(res.amount, 500000);
      expect(res.type, TxType.income);
      expect(res.suggestedAccountType, AccountType.bank);
    });

    test('return null jika tidak ada angka nominal rupiah', () {
      final ParsedNotification? res = NotificationParser.parse(
        title: 'Promo DANA',
        body: 'Dapatkan cashback menarik sekarang juga!',
      );

      expect(res, isNull);
    });
  });

  group('BankStatementParser', () {
    test('parse CSV mutasi umum', () {
      const String csv = '''
Tanggal, Keterangan, Nominal, Tipe
10/10/2026, Kopi Kenangan, 25000, DB
15/10/2026, Kiriman Ortu, 1000000, CR
''';

      final List<ParsedStatementItem> list = BankStatementParser.parseText(csv);

      expect(list.length, 2);
      expect(list[0].amount, 25000);
      expect(list[0].type, TxType.expense);
      expect(list[0].description, contains('Kopi Kenangan'));

      expect(list[1].amount, 1000000);
      expect(list[1].type, TxType.income);
      expect(list[1].description, contains('Kiriman Ortu'));
    });

    test('parse baris teks bebas mutasi m-banking', () {
      const String text = '''
12/10/2026 QRIS KOPI KENANGAN -25.000
14/10/2026 TRANSFER MASUK DARI BUDI +150.000
''';

      final List<ParsedStatementItem> list = BankStatementParser.parseText(text);

      expect(list.length, 2);
      expect(list[0].amount, 25000);
      expect(list[0].type, TxType.expense);

      expect(list[1].amount, 150000);
      expect(list[1].type, TxType.income);
    });
  });
}

