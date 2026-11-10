import 'package:flutter_test/flutter_test.dart';
import 'package:keuangan_app/domain/forecast.dart';

void main() {
  group('ForecastCalculator', () {
    // Contoh PRD §27: balance 1.200.000, sisa 20 hari → 60.000/hari.
    test('daily limit = available balance / remaining days', () {
      final ForecastResult r = ForecastCalculator.calculate(
        balance: 1200000,
        now: DateTime(2026, 10, 12), // sisa 20 hari (12..31)
        monthExpense: 600000,
        monthIncome: 2500000,
      );
      expect(r.remainingDays, 20);
      expect(r.dailyLimit, 60000);
    });

    test('status aman ketika proyeksi saldo akhir bulan positif', () {
      final ForecastResult r = ForecastCalculator.calculate(
        balance: 2000000,
        now: DateTime(2026, 10, 5),
        monthExpense: 250000, // rata-rata 50k/hari × 27 hari = 1.35jt
        monthIncome: 2500000,
        budgetUsage: 40,
      );
      expect(r.status, HealthStatus.safe);
      expect(r.willRunOut, isFalse);
      expect(r.projectedEndBalance, greaterThan(0));
    });

    test('status berisiko ketika pola pengeluaran menghabiskan uang', () {
      final ForecastResult r = ForecastCalculator.calculate(
        balance: 300000,
        now: DateTime(2026, 10, 10),
        monthExpense: 1700000, // rata-rata 170k/hari, sisa 22 hari
        monthIncome: 2500000,
        budgetUsage: 110,
      );
      expect(r.status, HealthStatus.risk);
      expect(r.willRunOut, isTrue);
      expect(r.runOutDate, isNotNull);
      expect(r.projectedEndBalance, lessThan(0));
    });

    test('status perlu perhatian ketika budget mendekati batas', () {
      final ForecastResult r = ForecastCalculator.calculate(
        balance: 3000000,
        now: DateTime(2026, 10, 5),
        monthExpense: 400000,
        monthIncome: 2500000,
        budgetUsage: 90,
      );
      expect(r.projectedEndBalance, greaterThan(0));
      expect(r.status, HealthStatus.attention);
    });

    test('rekomendasi pengurangan harian dihitung saat berisiko', () {
      final ForecastResult r = ForecastCalculator.calculate(
        balance: 400000,
        now: DateTime(2026, 10, 11),
        monthExpense: 1600000, // 160k/hari, sisa 21 hari
        monthIncome: 2500000,
        budgetUsage: 100,
      );
      expect(r.willRunOut, isTrue);
      expect(r.suggestedReduction, greaterThan(0));
      expect(
        r.suggestedReduction,
        lessThanOrEqualTo(r.avgDailyExpense.ceil()),
      );
    });

    test('saldo nol tidak membagi nol', () {
      final ForecastResult r = ForecastCalculator.calculate(
        balance: 0,
        now: DateTime(2026, 10, 31),
        monthExpense: 0,
        monthIncome: 0,
      );
      expect(r.dailyLimit, 0);
      expect(r.remainingDays, 1);
      expect(r.status, HealthStatus.risk);
    });

    test('savings rate dihitung dari income', () {
      final ForecastResult r = ForecastCalculator.calculate(
        balance: 1000000,
        now: DateTime(2026, 10, 5),
        monthExpense: 550000,
        monthIncome: 2500000,
      );
      expect(r.savings, 1950000);
      expect(r.savingsRatePercent, closeTo(78.0, 0.01));
    });
  });
}
