import '../../data/app_database.dart';
import '../../services/sync/notification_parser.dart';

/// Item mutasi rekening hasil parsing file CSV atau teks mutasi.
class ParsedStatementItem {
  const ParsedStatementItem({
    required this.date,
    required this.description,
    required this.amount,
    required this.type,
    this.suggestedCategoryKeyword,
    required this.rawLine,
  });

  final DateTime date;
  final String description;
  final int amount;
  final TxType type;
  final String? suggestedCategoryKeyword;
  final String rawLine;
}

/// Parser mutasi rekening (CSV / e-Statement) bank & e-wallet Indonesia.
class BankStatementParser {
  BankStatementParser._();

  /// Parse teks mutasi (baik berformat CSV koma/titik-koma, tab, atau baris demi baris).
  static List<ParsedStatementItem> parseText(String content) {
    final List<String> lines = content
        .split('\n')
        .map((String l) => l.trim())
        .where((String l) => l.isNotEmpty)
        .toList();

    final List<ParsedStatementItem> results = <ParsedStatementItem>[];

    for (final String line in lines) {
      final ParsedStatementItem? item = _parseSingleLine(line);
      if (item != null) {
        results.add(item);
      }
    }

    return results;
  }

  static ParsedStatementItem? _parseSingleLine(String line) {
    // Lewati baris header umum
    final String lower = line.toLowerCase();
    if (lower.startsWith('tanggal') ||
        lower.startsWith('date') ||
        lower.startsWith('no,') ||
        lower.startsWith('waktu')) {
      return null;
    }

    // Coba deteksi pembatas: koma, titik-koma, atau tab
    List<String> parts = <String>[];
    if (line.contains(';')) {
      parts = line.split(';');
    } else if (line.contains('\t')) {
      parts = line.split('\t');
    } else if (line.contains(',')) {
      parts = line.split(',');
    }

    if (parts.length >= 3) {
      return _parseDelimited(parts, line);
    }

    // Jika bukan CSV biasa, coba regex pola baris bebas
    return _parseFreeTextLine(line);
  }

  static ParsedStatementItem? _parseDelimited(
    List<String> parts,
    String rawLine,
  ) {
    try {
      // Cari kolom tanggal
      DateTime? date;
      int dateIndex = -1;
      for (int i = 0; i < parts.length; i++) {
        final DateTime? d = _tryParseDate(parts[i].trim());
        if (d != null) {
          date = d;
          dateIndex = i;
          break;
        }
      }
      date ??= DateTime.now();

      // Cari kolom nominal (angka)
      int? amount;
      TxType type = TxType.expense;

      // Cek apakah ada kolom debet/kredit khusus
      for (int i = 0; i < parts.length; i++) {
        if (i == dateIndex) continue;
        final String col = parts[i].trim().toUpperCase();

        if (col == 'DB' || col == 'DR' || col == 'DEBET' || col == 'KELUAR') {
          type = TxType.expense;
        } else if (col == 'CR' ||
            col == 'KR' ||
            col == 'KREDIT' ||
            col == 'MASUK') {
          type = TxType.income;
        }

        final int? val = _parseAmountString(col);
        if (val != null && val > 0 && amount == null) {
          amount = val;
          if (col.startsWith('-')) type = TxType.expense;
          if (col.startsWith('+')) type = TxType.income;
        }
      }

      if (amount == null || amount <= 0) return null;

      // Cari keterangan
      final List<String> descCandidates = <String>[];
      for (int i = 0; i < parts.length; i++) {
        if (i == dateIndex) continue;
        final String text = parts[i].trim();
        final int? isNum = _parseAmountString(text);
        if (isNum == null && text.length > 2) {
          descCandidates.add(text);
        }
      }

      final String description =
          descCandidates.isNotEmpty ? descCandidates.join(' - ') : 'Mutasi Bank';

      return ParsedStatementItem(
        date: date,
        description: description,
        amount: amount,
        type: type,
        suggestedCategoryKeyword:
            NotificationParser.parse(title: '', body: description)
                ?.suggestedCategoryKeyword,
        rawLine: rawLine,
      );
    } catch (_) {
      return null;
    }
  }

  static ParsedStatementItem? _parseFreeTextLine(String line) {
    final DateTime date = _tryParseDate(line) ?? DateTime.now();

    // Cari angka rupiah
    final RegExp amountPattern =
        RegExp(r'(?:Rp|IDR)?\s*([0-9]{1,3}(?:\.[0-9]{3})+|[0-9]{4,})');
    final Match? match = amountPattern.firstMatch(line);
    if (match == null) return null;

    final String rawNum = match.group(1)?.replaceAll('.', '') ?? '';
    final int? amount = int.tryParse(rawNum);
    if (amount == null || amount <= 0) return null;

    final TxType type = line.contains('+') ||
            line.toLowerCase().contains('cr') ||
            line.toLowerCase().contains('masuk') ||
            line.toLowerCase().contains('kredit')
        ? TxType.income
        : TxType.expense;

    final String desc = line
        .replaceAll(amountPattern, '')
        .replaceAll(RegExp(r'\b\d{1,2}[\/\-\.]\d{1,2}(?:[\/\-\.]\d{2,4})?\b'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return ParsedStatementItem(
      date: date,
      description: desc.isNotEmpty ? desc : 'Transaksi Rekening',
      amount: amount,
      type: type,
      suggestedCategoryKeyword:
          NotificationParser.parse(title: '', body: desc)
              ?.suggestedCategoryKeyword,
      rawLine: line,
    );
  }

  static int? _parseAmountString(String str) {
    final String clean =
        str.replaceAll('Rp', '').replaceAll('IDR', '').replaceAll('.', '').trim();
    return int.tryParse(clean);
  }

  static DateTime? _tryParseDate(String str) {
    final RegExp dateRegex =
        RegExp(r'\b([0-9]{1,2})[\/\-\.]([0-9]{1,2})(?:[\/\-\.]([0-9]{2,4}))?\b');
    final Match? match = dateRegex.firstMatch(str);
    if (match == null) return null;

    final int day = int.tryParse(match.group(1) ?? '') ?? 1;
    final int month = int.tryParse(match.group(2) ?? '') ?? 1;
    final int nowYear = DateTime.now().year;
    int year = nowYear;
    if (match.group(3) != null) {
      final int y = int.tryParse(match.group(3)!) ?? nowYear;
      year = y < 100 ? 2000 + y : y;
    }

    try {
      return DateTime(year, month, day);
    } catch (_) {
      return null;
    }
  }
}

