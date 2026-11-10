/// Validasi input form (PRD §46 — input validation).
abstract final class Validators {
  static String? email(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Email wajib diisi';
    final RegExp re = RegExp(r'^[\w\.\+\-]+@[\w\-]+\.[\w\.\-]+$');
    if (!re.hasMatch(v)) return 'Format email tidak valid';
    return null;
  }

  static String? password(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return 'Password wajib diisi';
    if (v.length < 6) return 'Minimal 6 karakter';
    return null;
  }

  static String? required(String? value, {String field = 'Ini'}) {
    if ((value ?? '').trim().isEmpty) return '$field wajib diisi';
    return null;
  }

  static String? name(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Nama wajib diisi';
    if (v.length < 2) return 'Minimal 2 karakter';
    return null;
  }

  /// Nominal rupiah: harus > 0.
  static String? amount(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'Nominal wajib diisi';
    final int? parsed = parseInt(v);
    if (parsed == null) return 'Nominal tidak valid';
    if (parsed <= 0) return 'Nominal harus lebih dari 0';
    return null;
  }

  /// Terima input manusia: `25000`, `25.000`, `25.000,50`, `Rp25.000`.
  static int? parseInt(String raw) {
    String v = raw.trim().toLowerCase().replaceFirst('rp', '').trim();
    if (v.isEmpty) return null;
    v = v.replaceAll(RegExp(r'[^0-9,\.]'), '');

    if (v.contains(',') && v.contains('.')) {
      // format id: 1.234.567,89 → buang bagian desimal
      v = v.split(',').first.replaceAll('.', '');
    } else if (v.contains(',')) {
      final List<String> parts = v.split(',');
      if (parts.length == 2 && parts[1].length == 3) {
        v = v.replaceAll(',', '');
      } else {
        v = parts.first;
      }
    } else if (v.split('.').length > 1) {
      // 1.234.567 atau 25.000 → pemisah ribuan
      v = v.replaceAll('.', '');
    }
    return int.tryParse(v);
  }
}
