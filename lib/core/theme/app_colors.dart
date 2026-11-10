import 'package:flutter/material.dart';

/// Palet warna MahasiswaKu.
///
/// Prinsip: warna membantu pemahaman, bukan dekorasi.
/// Setiap warna punya pasangan teks agar status tidak hanya bergantung warna.
abstract final class AppColors {
  static const Color primary = Color(0xFF4F6DF5);
  static const Color primaryDark = Color(0xFF3A55D9);
  static const Color primarySoft = Color(0xFFEDF1FF);

  static const Color income = Color(0xFF16A34A);
  static const Color incomeSoft = Color(0xFFE7F7EE);

  static const Color expense = Color(0xFFE11D48);
  static const Color expenseSoft = Color(0xFFFFECEF);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFFF6E5);

  static const Color risk = Color(0xFFDC2626);
  static const Color riskSoft = Color(0xFFFDECEC);

  static const Color safe = Color(0xFF16A34A);
  static const Color safeSoft = Color(0xFFE7F7EE);

  static const Color background = Color(0xFFF7F8FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F3F9);

  static const Color textPrimary = Color(0xFF171A21);
  static const Color textSecondary = Color(0xFF5C6270);
  static const Color textTertiary = Color(0xFF8B91A1);
  static const Color border = Color(0xFFE4E7EF);

  /// Permukaan gelap (kartu saldo, panel merek).
  static const Color ink = Color(0xFF14161D);
  static const Color onInk = Color(0xFFF7F8FC);
  static const Color onInkMuted = Color(0xFF9AA0B0);

  /// Aksen untuk teks di atas permukaan gelap (kontras WCAG AA).
  static const Color primaryOnInk = Color(0xFF9DB2FF);

  /// Warna untuk donut chart per kategori.
  static const List<String> categoryPalette = <String>[
    '#F97316', // Food
    '#3B82F6', // Transportation
    '#8B5CF6', // Education
    '#06B6D4', // Bills
    '#EC4899', // Lifestyle
    '#14B8A6', // Housing
    '#64748B', // Others
    '#22C55E', // Income
    '#F59E0B', // Savings / Emergency
    '#EF4444', // Debt
  ];

  static Color colorAt(int index) =>
      Color(int.parse(categoryPalette[index % categoryPalette.length]
          .replaceFirst('#', '0xFF')));
}
