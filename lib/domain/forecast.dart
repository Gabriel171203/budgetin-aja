import '../core/utils/format.dart';

/// Status kesehatan keuangan (PRD §14).
/// Selalu punya pasangan teks — warna tidak boleh jadi satu-satunya indikator.
enum HealthStatus {
  safe('Aman', 'Pengeluaran masih sesuai budget.'),
  attention('Perlu Perhatian', 'Pengeluaran mulai mendekati batas.'),
  risk('Berisiko', 'Pengeluaran berpotensi membuat uang habis sebelum akhir bulan.');

  const HealthStatus(this.label, this.description);

  final String label;
  final String description;
}

/// Hasil perhitungan financial forecast (PRD §15, §27).
class ForecastResult {
  const ForecastResult({
    required this.balance,
    required this.remainingDays,
    required this.elapsedDays,
    required this.dailyLimit,
    required this.avgDailyExpense,
    required this.projectedEndBalance,
    required this.status,
    required this.monthExpense,
    required this.monthIncome,
    this.runOutDate,
    this.suggestedReduction = 0,
    this.willRunOut = false,
  });

  final int balance;
  final int remainingDays;
  final int elapsedDays;

  /// Available Balance ÷ Remaining Days (PRD §27).
  final int dailyLimit;

  /// Rata-rata pengeluaran per hari sejauh bulan berjalan.
  final double avgDailyExpense;

  /// Proyeksi saldo di akhir bulan dengan pola pengeluaran sekarang.
  final int projectedEndBalance;

  final HealthStatus status;
  final int monthExpense;
  final int monthIncome;

  /// Tanggal perkiraan uang habis (jika willRunOut).
  final DateTime? runOutDate;

  /// Rekomendasi pengurangan pengeluaran per hari agar tetap aman.
  final int suggestedReduction;

  final bool willRunOut;

  /// Selisih pemasukan − pengeluaran bulan berjalan.
  int get savings => monthIncome - monthExpense;

  double get savingsRatePercent => monthIncome == 0
      ? 0
      : (savings / monthIncome) * 100;
}

/// Kalkulator forecast — pure function supaya mudah ditest (PRD §15, §27).
abstract final class ForecastCalculator {
  /// [balance]  saldo tersedia sekarang.
  /// [now]      tanggal berjalan.
  /// [monthExpense] total pengeluaran bulan berjalan.
  /// [monthIncome]  total pemasukan bulan berjalan.
  /// [budgetUsage]  rata-rata pemakaian budget (0–100), opsional.
  static ForecastResult calculate({
    required int balance,
    required DateTime now,
    required int monthExpense,
    required int monthIncome,
    double budgetUsage = 0,
  }) {
    final int elapsed = Month.elapsedDays(now);
    final int remaining = Month.remainingDays(now);

    final int dailyLimit =
        remaining <= 0 ? 0 : (balance < 0 ? 0 : balance ~/ remaining);
    final double avgDaily =
        elapsed <= 0 ? 0 : monthExpense / elapsed;

    final int projected =
        (balance - avgDaily * remaining).round();

    // Pola pengeluaran: jika rata-rata harian > limit harian, uang habis
    // sebelum akhir bulan.
    bool willRunOut = projected < 0;
    DateTime? runOutDate;
    int suggestedReduction = 0;

    if (avgDaily > 0) {
      final double daysLeft = balance / avgDaily;
      if (daysLeft < remaining) {
        willRunOut = true;
        final int whole = daysLeft.floor();
        runOutDate = DateTime(now.year, now.month, now.day + whole);
      }
    }

    if (willRunOut && remaining > 0 && balance > 0) {
      final double needed = balance / remaining;
      suggestedReduction = (avgDaily - needed).ceil().clamp(0, 1 << 31);
    } else if (willRunOut && balance <= 0) {
      suggestedReduction = avgDaily.ceil().clamp(0, 1 << 31);
    }

    final HealthStatus status = _status(
      willRunOut: willRunOut,
      projected: projected,
      balance: balance,
      budgetUsage: budgetUsage,
      avgDaily: avgDaily,
      dailyLimit: dailyLimit,
    );

    return ForecastResult(
      balance: balance,
      remainingDays: remaining,
      elapsedDays: elapsed,
      dailyLimit: dailyLimit,
      avgDailyExpense: avgDaily,
      projectedEndBalance: projected,
      status: status,
      monthExpense: monthExpense,
      monthIncome: monthIncome,
      runOutDate: runOutDate,
      suggestedReduction: suggestedReduction,
      willRunOut: willRunOut,
    );
  }

  static HealthStatus _status({
    required bool willRunOut,
    required int projected,
    required int balance,
    required double budgetUsage,
    required double avgDaily,
    required int dailyLimit,
  }) {
    if (willRunOut || budgetUsage >= 100 || balance <= 0) {
      return HealthStatus.risk;
    }
    final bool budgetNear = budgetUsage >= 85;
    final bool overDaily = dailyLimit > 0 && avgDaily > dailyLimit;
    final bool thinCushion =
        balance > 0 && projected >= 0 && projected < balance * 0.15;
    if (budgetNear || overDaily || thinCushion) {
      return HealthStatus.attention;
    }
    return HealthStatus.safe;
  }
}

/// Ringkasan finansial untuk dashboard (PRD §13, §14).
class FinancialSummary {
  const FinancialSummary({
    required this.balance,
    required this.income,
    required this.expense,
    required this.savings,
    required this.forecast,
    required this.budgetUsagePercent,
  });

  final int balance;
  final int income;
  final int expense;
  final int savings;
  final ForecastResult forecast;
  final double budgetUsagePercent;

  String get savingsRateText {
    if (income <= 0) return '0%';
    return Format.percent((savings / income) * 100);
  }
}
