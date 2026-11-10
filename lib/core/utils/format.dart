import 'package:intl/intl.dart';

/// Format angka & tanggal konsisten (PRD §47 — format Rupiah konsisten).
abstract final class Format {
  static final NumberFormat _id = NumberFormat.decimalPattern('id_ID');
  static final DateFormat _dayMonth = DateFormat('d MMM', 'id_ID');
  static final DateFormat _fullDate = DateFormat('d MMMM yyyy', 'id_ID');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy', 'id_ID');
  static final DateFormat _weekday = DateFormat('EEEE', 'id_ID');

  /// `2.500.000` (tanpa simbol, untuk di dalam widget yang sudah punya `Rp`).
  static String number(num value) => _id.format(value.round());

  /// `Rp2.500.000`, negatif: `-Rp25.000`
  static String rupiah(num value) {
    final String formatted = number(value.abs());
    return value < 0 ? '-Rp$formatted' : 'Rp$formatted';
  }

  /// `+Rp500.000` / `-Rp25.000`
  static String signedRupiah(num value, {required bool isIncome}) =>
      '${isIncome ? '+' : '-'}Rp${number(value.abs())}';

  /// `61.600` — tanpa prefix, untuk label sumbu chart.
  static String compact(num value) {
    if (value.abs() >= 1000000) {
      final double v = value / 1000000;
      return '${_id.format(double.parse(v.toStringAsFixed(1)))} jt';
    }
    if (value.abs() >= 1000) {
      final double v = value / 1000;
      return '${_id.format(double.parse(v.toStringAsFixed(1)))} rb';
    }
    return number(value);
  }

  static String percent(num value, {int decimalDigits = 0}) =>
      '${value.toStringAsFixed(decimalDigits)}%';

  static String date(DateTime d) => _fullDate.format(d);
  static String shortDate(DateTime d) => _dayMonth.format(d);
  static String monthYear(DateTime d) => _monthYear.format(d);
  static String weekday(DateTime d) => _weekday.format(d);

  static final DateFormat _time = DateFormat('HH:mm', 'id_ID');

  static String time(DateTime date) => _time.format(date);
}

/// Util tanggal bulanan.
abstract final class Month {
  static DateTime firstDay(DateTime d) => DateTime(d.year, d.month, 1);
  static DateTime lastDay(DateTime d) => DateTime(d.year, d.month + 1, 0);

  static bool isSame(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static int dayOfMonth(DateTime d) => d.day;

  static int daysInMonth(DateTime d) => lastDay(d).day;

  /// Sisa hari sampai akhir bulan, hari ini dihitung termasuk.
  static int remainingDays(DateTime d) => daysInMonth(d) - d.day + 1;

  static int elapsedDays(DateTime d) => d.day;

  /// `202610` — kunci penyimpanan budget per bulan.
  static int key(DateTime d) => d.year * 100 + d.month;

  static String label(int yearMonth) {
    final int year = yearMonth ~/ 100;
    final int month = yearMonth % 100;
    return Format.monthYear(DateTime(year, month));
  }
}
