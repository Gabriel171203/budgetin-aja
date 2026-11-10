import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/format.dart';

/// Cash flow line chart — "Uang saya bergerak bagaimana?" (PRD §16.1).
/// Interaktif: tap titik menampilkan detail income/expense/net hari itu (PRD §17).
class CashFlowChart extends StatelessWidget {
  const CashFlowChart({
    super.key,
    required this.points,
    required this.from,
    required this.to,
    this.height = 210,
    this.showLegend = true,
  });

  /// Titik per hari: (tanggal, income, expense).
  final List<({DateTime day, int income, int expense})> points;
  final DateTime from;
  final DateTime to;
  final double height;
  final bool showLegend;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text('Belum ada data cash flow bulan ini.',
              style: TextStyle(color: AppColors.textTertiary, fontSize: 13)),
        ),
      );
    }

    final double maxY = points.fold<double>(0, (double m, dynamic p) {
      final double v = (p.income as int) > (p.expense as int)
          ? (p.income as int).toDouble()
          : (p.expense as int).toDouble();
      return v > m ? v : m;
    });

    final List<FlSpot> incomeSpots = <FlSpot>[];
    final List<FlSpot> expenseSpots = <FlSpot>[];
    for (int i = 0; i < points.length; i++) {
      incomeSpots.add(FlSpot(i.toDouble(), points[i].income.toDouble()));
      expenseSpots.add(FlSpot(i.toDouble(), points[i].expense.toDouble()));
    }

    return SizedBox(
      height: height + 26,
      child: Column(
        children: [
          if (showLegend)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  _LegendDot(color: AppColors.income, label: 'Pemasukan'),
                  const SizedBox(width: 16),
                  _LegendDot(color: AppColors.expense, label: 'Pengeluaran'),
                ],
              ),
            ),
          Expanded(
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: points.length == 1 ? 1 : points.length - 1,
                minY: 0,
                maxY: maxY <= 0 ? 1000 : maxY * 1.2,
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (spot) => AppColors.textPrimary,
                    getTooltipItems: (List<LineBarSpot> spots) => spots
                        .map((LineBarSpot spot) {
                          final int idx = spot.x.toInt();
                          if (idx < 0 || idx >= points.length) return null;
                          final dynamic p = points[idx];
                          final String label = spot.barIndex == 0
                              ? '+${Format.rupiah(p.income)}'
                              : '-${Format.rupiah(p.expense)}';
                          return LineTooltipItem(
                            '${Format.shortDate(p.day)}\n$label',
                            const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        })
                        .toList(),
                  ),
                  handleBuiltInTouches: true,
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (double value) => FlLine(
                    color: AppColors.border,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 46,
                      getTitlesWidget: _leftTitle,
                    ),
                  ),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: _bottomInterval(points.length),
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final int idx = value.round();
                        if (idx < 0 || idx >= points.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${points[idx].day.day}',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textTertiary),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: <LineChartBarData>[
                  LineChartBarData(
                    spots: incomeSpots,
                    isCurved: true,
                    barWidth: 2.4,
                    color: AppColors.income,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: false),
                  ),
                  LineChartBarData(
                    spots: expenseSpots,
                    isCurved: true,
                    barWidth: 2.4,
                    color: AppColors.expense,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _leftTitle(double value, TitleMeta meta) {
    return Text(
      Format.compact(value),
      style: const TextStyle(fontSize: 10.5, color: AppColors.textTertiary),
    );
  }

  static double _bottomInterval(int len) {
    if (len <= 8) return 1;
    if (len <= 16) return 2;
    if (len <= 34) return 5;
    return 7;
  }
}

/// Donut komposisi pengeluaran — "Uang dipakai untuk apa?" (PRD §16.2).
/// Tap irisan → tampilkan detail + jalan ke daftar transaksi (PRD §17).
class CategoryDonutChart extends StatelessWidget {
  const CategoryDonutChart({
    super.key,
    required this.segments,
    required this.total,
    this.onSegmentSelected,
    this.selectedId,
    this.size = 190,
    this.centerTitle,
    this.centerValue,
  });

  final List<({int id, String label, int amount, Color color})> segments;
  final int total;
  final ValueChanged<int>? onSegmentSelected;
  final int? selectedId;
  final double size;
  final String? centerTitle;
  final String? centerValue;

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty || total <= 0) {
      return SizedBox(
        height: size,
        child: const Center(
          child: Text('Belum ada pengeluaran bulan ini.',
              style: TextStyle(color: AppColors.textTertiary, fontSize: 13)),
        ),
      );
    }

    return SizedBox(
      height: size + 8,
      child: Row(
        children: [
          SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2.5,
                    centerSpaceRadius: size * 0.3,
                    pieTouchData: PieTouchData(
                      touchCallback: (FlTouchEvent event, PieTouchResponse? r) {
                        if (event is FlTapUpEvent || event is FlPanEndEvent) {
                          final int? idx =
                              r?.touchedSection?.touchedSectionIndex;
                          if (idx != null &&
                              idx >= 0 &&
                              idx < segments.length) {
                            onSegmentSelected?.call(segments[idx].id);
                          }
                        }
                      },
                    ),
                    sections: <PieChartSectionData>[
                      for (int i = 0; i < segments.length; i++)
                        PieChartSectionData(
                          value: segments[i].amount.toDouble(),
                          color: segments[i].color,
                          radius: selectedId == segments[i].id ? 46 : 40,
                          showTitle: false,
                        ),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (centerTitle != null)
                      Text(
                        centerTitle!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textTertiary),
                      ),
                    if (centerValue != null)
                      Text(
                        centerValue!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (final ({int id, String label, int amount, Color color})
                    s in segments)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3.5),
                    child: GestureDetector(
                      onTap: () => onSegmentSelected?.call(s.id),
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: s.color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: selectedId == s.id
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            total == 0
                                ? '0%'
                                : Format.percent((s.amount / total) * 100),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar budget vs actual — "Saya sudah melewati budget?" (PRD §16.3).
class BudgetVsActualBar extends StatelessWidget {
  const BudgetVsActualBar({
    super.key,
    required this.label,
    required this.budget,
    required this.actual,
    required this.color,
  });

  final String label;
  final int budget;
  final int actual;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double pct = budget == 0 ? 0 : (actual / budget) * 100;
    final bool over = actual > budget;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w600)),
              ),
              Text(
                'Rp${Format.number(actual)} / Rp${Format.number(budget)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: over ? AppColors.expense : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Stack(
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              FractionallySizedBox(
                widthFactor: (pct / 100).clamp(0.0, 1.0),
                child: Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: over ? AppColors.expense : color,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            over
                ? 'Melewati budget Rp${Format.number(actual - budget)} · ${Format.percent(pct)}'
                : '${Format.percent(pct)} terpakai · sisa Rp${Format.number(budget - actual)}',
            style: TextStyle(
              fontSize: 12,
              color: over ? AppColors.expense : AppColors.textTertiary,
              fontWeight: over ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}

/// Bar chart sederhana untuk perbandingan bulanan (PRD §16.4, §16.5).
class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({
    super.key,
    required this.bars,
    this.height = 180,
    this.highlightLast = true,
  });

  /// (label, value, warnaopsional).
  final List<({String label, int value, Color color})> bars;
  final double height;
  final bool highlightLast;

  @override
  Widget build(BuildContext context) {
    if (bars.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text('Belum ada data.',
              style: TextStyle(color: AppColors.textTertiary, fontSize: 13)),
        ),
      );
    }
    final double maxV =
        bars.fold<double>(0, (double m, dynamic b) => b.value > m ? (b.value as int).toDouble() : m);

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (int i = 0; i < bars.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      bars[i].value == 0
                          ? '-'
                          : Format.compact(bars[i].value),
                      style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: maxV == 0
                          ? 4
                          : ((bars[i].value / maxV) * (height - 58))
                              .clamp(4, double.infinity),
                      decoration: BoxDecoration(
                        color: bars[i].color,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bars[i].label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: i == bars.length - 1 && highlightLast
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: i == bars.length - 1 && highlightLast
                            ? AppColors.textPrimary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
