import '../core/utils/format.dart';

/// Tingkat pentingnya insight.
enum InsightSeverity { info, positive, warning }

/// Satu insight sederhana (PRD §19).
/// Format: **Data → Perubahan → Makna → Saran**.
class Insight {
  const Insight({
    required this.title,
    required this.body,
    this.severity = InsightSeverity.info,
    this.actionLabel,
    this.actionPayload,
  });

  final String title;
  final String body;
  final InsightSeverity severity;

  /// Jika diisi, user bisa men drill-down (PRD §17 — chart → detail data).
  final String? actionLabel;
  final String? actionPayload;
}

/// Input yang dibutuhkan insight engine.
class InsightInput {
  const InsightInput({
    required this.monthExpense,
    required this.prevMonthExpense,
    required this.byCategoryNow,
    required this.byCategoryPrev,
    required this.budgetOver,
    required this.weekdayExpense,
    required this.weekendExpense,
    required this.weekdayCount,
    required this.weekendCount,
    required this.todayExpense,
    required this.dailyLimit,
    this.dailyLimitExceeded = false,
    this.lowAccounts = const <({String name, int balance, bool isNegative})>[],
  });

  final int monthExpense;
  final int prevMonthExpense;

  /// kategoriId → expense bulan ini.
  final Map<int, int> byCategoryNow;

  /// kategoriId → expense bulan lalu.
  final Map<int, int> byCategoryPrev;

  /// kategoriId → (nama, budget, actual).
  final List<({int categoryId, String name, int budget, int actual})>
      budgetOver;

  final int weekdayExpense;
  final int weekendExpense;
  final int weekdayCount;
  final int weekendCount;
  final int todayExpense;
  final int dailyLimit;
  final bool dailyLimitExceeded;

  /// Akun yang saldonya habis (Rp0) atau minus.
  final List<({String name, int balance, bool isNegative})> lowAccounts;
}

abstract final class InsightEngine {
  static const int maxInsights = 5;

  static List<Insight> generate(
    InsightInput input, {
    Map<int, String> categoryNames = const <int, String>{},
  }) {
    final List<Insight> out = <Insight>[];

    String name(int id) => categoryNames[id] ?? 'Kategori';

    // 0. Akun dengan saldo habis atau minus (prioritas utama keselamatan keuangan).
    for (final ({String name, int balance, bool isNegative}) acc
        in input.lowAccounts) {
      if (acc.isNegative) {
        out.add(Insight(
          title: 'Saldo ${acc.name} minus',
          body:
              'Saldo ${acc.name} saat ini ${Format.rupiah(acc.balance)}. '
              'Pengeluaran tercatat melebihi saldo akun. Segera lakukan penyesuaian atau catat pemasukan.',
          severity: InsightSeverity.warning,
          actionLabel: 'Lihat dompet',
          actionPayload: 'accounts',
        ));
      } else {
        out.add(Insight(
          title: 'Saldo ${acc.name} habis',
          body:
              'Saldo ${acc.name} sudah Rp0. '
              'Pastikan mengisi ulang sebelum menggunakan akun ini untuk pengeluaran.',
          severity: InsightSeverity.warning,
          actionLabel: 'Lihat dompet',
          actionPayload: 'accounts',
        ));
      }
      if (out.length >= maxInsights) return out;
    }

    // 1. Budget yang melewati batas (prioritas tertinggi).
    for (final ({int categoryId, String name, int budget, int actual}) b
        in input.budgetOver) {
      final int over = b.actual - b.budget;
      out.add(Insight(
        title: 'Budget ${b.name} melewati batas',
        body:
            'Budget ${b.name} sudah terpakai ${Format.rupiah(b.actual)} dari '
            '${Format.rupiah(b.budget)} — lebih ${Format.rupiah(over)}. '
            'Coba tekan pengeluaran ${b.name} minggu ini.',
        severity: InsightSeverity.warning,
        actionLabel: 'Lihat transaksi',
        actionPayload: 'category:${b.categoryId}',
      ));
      if (out.length >= maxInsights) return out;
    }

    // 2. Perbandingan bulan ini vs bulan lalu (PRD §16.5, §19).
    if (input.prevMonthExpense > 0) {
      final int diff = input.monthExpense - input.prevMonthExpense;
      final double pct = (diff / input.prevMonthExpense) * 100;
      if (diff.abs() >= 10000) {
        final String direction = diff > 0 ? 'naik' : 'turun';
        final String biggest = _biggestRise(
          input.byCategoryNow,
          input.byCategoryPrev,
          categoryNames,
        );
        out.add(Insight(
          title: diff > 0
              ? 'Pengeluaran bulan ini lebih tinggi'
              : 'Pengeluaran bulan ini lebih hemat',
          body:
              'Pengeluaran $direction ${Format.rupiah(diff.abs())} '
              '(${Format.percent(pct.abs(), decimalDigits: 1)}) dibanding bulan '
              'lalu.$biggest',
          severity: diff > 0 ? InsightSeverity.warning : InsightSeverity.positive,
          actionLabel: 'Buka analytics',
          actionPayload: 'analytics',
        ));
        if (out.length >= maxInsights) return out;
      }
    }

    // 3. Kategori terbesar bulan ini.
    if (input.byCategoryNow.isNotEmpty) {
      final MapEntry<int, int> top = input.byCategoryNow.entries
          .reduce((a, b) => a.value >= b.value ? a : b);
      if (input.monthExpense > 0 && top.value > 0) {
        final double share = (top.value / input.monthExpense) * 100;
        out.add(Insight(
          title: '${name(top.key)} paling besar',
          body:
              'Pengeluaran ${name(top.key)} mencapai ${Format.rupiah(top.value)} '
              'atau ${Format.percent(share)} dari total pengeluaran bulan ini.',
          actionLabel: 'Lihat transaksi',
          actionPayload: 'category:${top.key}',
        ));
        if (out.length >= maxInsights) return out;
      }
    }

    // 4. Batas harian terlampaui (PRD §27).
    if (input.dailyLimitExceeded && input.dailyLimit > 0) {
      out.add(Insight(
        title: 'Pengeluaran hari ini cukup tinggi',
        body:
            'Hari ini kamu mengeluarkan ${Format.rupiah(input.todayExpense)}, '
            'sedangkan batas harianmu ${Format.rupiah(input.dailyLimit)}. '
            'Sisanya masih cukup asal besok kembali ke batas harian.',
        severity: InsightSeverity.warning,
      ));
      if (out.length >= maxInsights) return out;
    }

    // 5. Akhir pekan lebih boros.
    if (input.weekdayCount > 0 && input.weekendCount > 0) {
      final double weekdayAvg = input.weekdayExpense / input.weekdayCount;
      final double weekendAvg = input.weekendExpense / input.weekendCount;
      if (weekdayAvg > 0 && weekendAvg > weekdayAvg * 1.25) {
        out.add(Insight(
          title: 'Akhir pekan lebih boros',
          body:
              'Rata-rata pengeluaran akhir pekanmu ${Format.rupiah(weekendAvg)} '
              'per hari, lebih tinggi dari hari biasa '
              '(${Format.rupiah(weekdayAvg)}).',
        ));
        if (out.length >= maxInsights) return out;
      }
    }

    // 6. Kondisi aman.
    if (out.isEmpty) {
      out.add(const Insight(
        title: 'Kondisimu aman',
        body:
            'Belum ada indikasi masalah bulan ini. Pertahankan mencatat '
            'transaksi tiap hari supaya forecast tetap akurat.',
        severity: InsightSeverity.positive,
      ));
    }

    return out;
  }

  static String _biggestRise(
    Map<int, int> now,
    Map<int, int> prev,
    Map<int, String> names,
  ) {
    int bestId = -1;
    int bestDiff = 0;
    for (final MapEntry<int, int> e in now.entries) {
      final int diff = e.value - (prev[e.key] ?? 0);
      if (diff > bestDiff) {
        bestDiff = diff;
        bestId = e.key;
      }
    }
    if (bestId < 0 || bestDiff < 5000) return '';
    final String label = names[bestId] ?? 'kategori terbesar';
    return ' Kenaikan terbesar berasal dari $label '
        '(+${Format.rupiah(bestDiff)}).';
  }
}
