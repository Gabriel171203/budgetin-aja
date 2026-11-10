import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:keuangan_app/core/utils/format.dart';
import 'package:keuangan_app/core/utils/validators.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('Validators.parseInt', () {
    test('input polos', () {
      expect(Validators.parseInt('25000'), 25000);
      expect(Validators.parseInt('0'), 0);
    });

    test('pemisah ribuan gaya Indonesia', () {
      expect(Validators.parseInt('2.500.000'), 2500000);
      expect(Validators.parseInt('25.000'), 25000);
    });

    test('dengan prefix Rp dan spasi', () {
      expect(Validators.parseInt('Rp2.500.000'), 2500000);
      expect(Validators.parseInt('  Rp 800.000 '), 800000);
    });

    test('input tidak valid', () {
      expect(Validators.parseInt(''), null);
      expect(Validators.parseInt('abc'), null);
    });

    test('amount validation', () {
      expect(Validators.amount(null), 'Nominal wajib diisi');
      expect(Validators.amount(''), 'Nominal wajib diisi');
      expect(Validators.amount('0'), 'Nominal harus lebih dari 0');
      expect(Validators.amount('25000'), null);
    });

    test('email validation', () {
      expect(Validators.email('bukan-email'), isNotNull);
      expect(Validators.email('a@b.com'), isNull);
      expect(Validators.email(''), isNotNull);
    });

    test('password validation', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
  });

  group('Format', () {
    test('rupiah format konsisten', () {
      expect(Format.rupiah(2500000), 'Rp2.500.000');
      expect(Format.rupiah(0), 'Rp0');
      expect(Format.rupiah(650), 'Rp650');
      expect(Format.rupiah(-20000), '-Rp20.000');
    });

    test('compact untuk label chart', () {
      expect(Format.compact(61600), contains('rb'));
      expect(Format.compact(2500000), contains('jt'));
      expect(Format.compact(500), '500');
    });
  });

  group('Month', () {
    test('remainingDays hari ini termasuk', () {
      final DateTime now = DateTime(2026, 10, 5);
      expect(Month.remainingDays(now), 27);
      expect(Month.elapsedDays(now), 5);
    });

    test('bulan Desember (31 hari)', () {
      expect(Month.remainingDays(DateTime(2026, 12, 31)), 1);
      expect(Month.remainingDays(DateTime(2026, 12, 1)), 31);
    });

    test('Februari tahun kabisat', () {
      expect(Month.daysInMonth(DateTime(2028, 2, 1)), 29);
      expect(Month.daysInMonth(DateTime(2026, 2, 1)), 28);
    });

    test('key bulan', () {
      expect(Month.key(DateTime(2026, 10, 5)), 202610);
      expect(Month.label(202610), contains('2026'));
    });

    test('firstDay / lastDay', () {
      expect(Month.firstDay(DateTime(2026, 10, 17)), DateTime(2026, 10, 1));
      expect(Month.lastDay(DateTime(2026, 10, 17)), DateTime(2026, 10, 31));
    });
  });
}
