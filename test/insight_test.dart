import 'package:flutter_test/flutter_test.dart';
import 'package:keuangan_app/domain/insight.dart';

void main() {
  group('InsightEngine', () {
    test('budget yang melewati batas jadi insight prioritas', () {
      final List<Insight> insights = InsightEngine.generate(
        const InsightInput(
          monthExpense: 820000,
          prevMonthExpense: 700000,
          byCategoryNow: <int, int>{1: 820000},
          byCategoryPrev: <int, int>{1: 700000},
          budgetOver: <({int categoryId, String name, int budget, int actual})>[
            (
              categoryId: 1,
              name: 'Food',
              budget: 800000,
              actual: 820000,
            ),
          ],
          weekdayExpense: 0,
          weekendExpense: 0,
          weekdayCount: 0,
          weekendCount: 0,
          todayExpense: 0,
          dailyLimit: 60000,
        ),
        categoryNames: <int, String>{1: 'Makan'},
      );

      expect(insights, isNotEmpty);
      expect(insights.first.title, contains('melewati batas'));
      expect(insights.first.severity, InsightSeverity.warning);
      expect(insights.first.actionPayload, 'category:1');
    });

    test('perbandingan bulan lalu menghasilkan data → perubahan → makna', () {
      final List<Insight> insights = InsightEngine.generate(
        const InsightInput(
          monthExpense: 1650000,
          prevMonthExpense: 1450000,
          byCategoryNow: <int, int>{1: 650000},
          byCategoryPrev: <int, int>{1: 530000},
          budgetOver: <({int categoryId, String name, int budget, int actual})>[],
          weekdayExpense: 0,
          weekendExpense: 0,
          weekdayCount: 0,
          weekendCount: 0,
          todayExpense: 0,
          dailyLimit: 60000,
        ),
        categoryNames: <int, String>{1: 'Makan'},
      );

      final Insight? comparison = insights
          .where((Insight i) => i.body.contains('dibanding bulan lalu'))
          .firstOrNull;
      expect(comparison, isNotNull);
      expect(comparison!.body, contains('Makan'));
    });

    test('budget aman + tidak ada anomali → insight positif', () {
      final List<Insight> insights = InsightEngine.generate(
        const InsightInput(
          monthExpense: 300000,
          prevMonthExpense: 320000,
          byCategoryNow: <int, int>{},
          byCategoryPrev: <int, int>{},
          budgetOver: <({int categoryId, String name, int budget, int actual})>[],
          weekdayExpense: 0,
          weekendExpense: 0,
          weekdayCount: 0,
          weekendCount: 0,
          todayExpense: 10000,
          dailyLimit: 60000,
        ),
      );

      expect(insights, isNotEmpty);
      expect(insights.first.severity, InsightSeverity.positive);
    });

    test('batas harian terlampaui menghasilkan peringatan', () {
      final List<Insight> insights = InsightEngine.generate(
        const InsightInput(
          monthExpense: 1000000,
          prevMonthExpense: 1000000,
          byCategoryNow: <int, int>{},
          byCategoryPrev: <int, int>{},
          budgetOver: <({int categoryId, String name, int budget, int actual})>[],
          weekdayExpense: 0,
          weekendExpense: 0,
          weekdayCount: 0,
          weekendCount: 0,
          todayExpense: 100000,
          dailyLimit: 60000,
          dailyLimitExceeded: true,
        ),
      );

      expect(
        insights.any((Insight i) => i.title.contains('cukup tinggi')),
        isTrue,
      );
    });

    test('jumlah insight dibatasi', () {
      final List<Insight> insights = InsightEngine.generate(
        InsightInput(
          monthExpense: 2000000,
          prevMonthExpense: 1000000,
          byCategoryNow: <int, int>{
            for (int i = 0; i < 10; i++) i: 200000,
          },
          byCategoryPrev: const <int, int>{},
          budgetOver: <({int categoryId, String name, int budget, int actual})>[
            for (int i = 0; i < 10; i++)
              (categoryId: i, name: 'K$i', budget: 1000, actual: 5000),
          ],
          weekdayExpense: 0,
          weekendExpense: 0,
          weekdayCount: 0,
          weekendCount: 0,
          todayExpense: 0,
          dailyLimit: 60000,
        ),
      );

      expect(insights.length, lessThanOrEqualTo(InsightEngine.maxInsights));
    });

    test('saldo akun habis atau minus menghasilkan insight peringatan prioritas',
        () {
      final List<Insight> insights = InsightEngine.generate(
        const InsightInput(
          monthExpense: 500000,
          prevMonthExpense: 500000,
          byCategoryNow: <int, int>{},
          byCategoryPrev: <int, int>{},
          budgetOver:
              <({int categoryId, String name, int budget, int actual})>[],
          weekdayExpense: 0,
          weekendExpense: 0,
          weekdayCount: 0,
          weekendCount: 0,
          todayExpense: 0,
          dailyLimit: 60000,
          lowAccounts: <({String name, int balance, bool isNegative})>[
            (name: 'Bank BCA', balance: -50000, isNegative: true),
            (name: 'Tunai', balance: 0, isNegative: false),
          ],
        ),
      );

      expect(insights, isNotEmpty);
      final Insight minusInsight =
          insights.firstWhere((i) => i.title.contains('minus'));
      expect(minusInsight.title, 'Saldo Bank BCA minus');
      expect(minusInsight.severity, InsightSeverity.warning);
      expect(minusInsight.actionPayload, 'accounts');

      final Insight depletedInsight =
          insights.firstWhere((i) => i.title.contains('habis'));
      expect(depletedInsight.title, 'Saldo Tunai habis');
      expect(depletedInsight.severity, InsightSeverity.warning);
      expect(depletedInsight.actionPayload, 'accounts');
    });
  });
}
