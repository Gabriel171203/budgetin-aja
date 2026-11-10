import '../../data/app_database.dart';

/// Hasil parsing notifikasi e-wallet atau bank Indonesia.
class ParsedNotification {
  const ParsedNotification({
    required this.sourceApp,
    required this.amount,
    required this.type,
    required this.description,
    required this.suggestedAccountType,
    this.suggestedCategoryKeyword,
    required this.rawText,
    required this.timestamp,
  });

  /// Nama penyedia, mis. 'DANA', 'GoPay', 'ShopeePay', 'OVO', 'BCA', 'Mandiri', dll.
  final String sourceApp;

  /// Nominal dalam rupiah (bilangan bulat positif).
  final int amount;

  /// Tipe transaksi (pengeluaran / pemasukan).
  final TxType type;

  /// Keterangan atau nama merchant/penerima.
  final String description;

  /// Rekomendasi tipe akun: [AccountType.eWallet] atau [AccountType.bank].
  final AccountType suggestedAccountType;

  /// Kata kunci untuk pencocokan kategori otomatis (mis. 'kopi', 'makan', 'transport').
  final String? suggestedCategoryKeyword;

  /// Teks mentah notifikasi.
  final String rawText;

  /// Waktu notifikasi diterima.
  final DateTime timestamp;
}

/// Mesin ekstraksi cerdas notifikasi finansial Indonesia.
class NotificationParser {
  NotificationParser._();

  /// Regex umum nominal rupiah (mis. "Rp25.000", "Rp 50.000", "IDR 100.000", "Rp1.500.000").
  static final RegExp _amountRegex = RegExp(
    r'(?:Rp|IDR)\s*([0-9]{1,3}(?:\.[0-9]{3})+|[0-9]+)',
    caseSensitive: false,
  );

  /// Mencoba mengekstrak data transaksi dari notifikasi yang masuk.
  static ParsedNotification? parse({
    required String title,
    required String body,
    String? packageName,
    DateTime? timestamp,
  }) {
    final String fullText = '$title $body'.trim();
    if (fullText.isEmpty) return null;

    final DateTime time = timestamp ?? DateTime.now();

    // 1. Ekstrak nominal uang
    final int? amount = _extractAmount(fullText);
    if (amount == null || amount <= 0) return null;

    // 2. Deteksi penyedia/aplikasi
    final String source = _detectSource(fullText, packageName);

    // 3. Tentukan tipe: pengeluaran vs pemasukan
    final TxType type = _detectTxType(fullText);

    // 4. Tentukan jenis akun (e-wallet vs bank)
    final AccountType accountType = _detectAccountType(source);

    // 5. Ekstrak keterangan merchant atau penerima
    final String description = _extractDescription(title, body, source, type);

    // 6. Ekstrak kata kunci kategori
    final String? categoryKeyword = _detectCategoryKeyword(fullText);

    return ParsedNotification(
      sourceApp: source,
      amount: amount,
      type: type,
      description: description,
      suggestedAccountType: accountType,
      suggestedCategoryKeyword: categoryKeyword,
      rawText: fullText,
      timestamp: time,
    );
  }

  static int? _extractAmount(String text) {
    final Match? match = _amountRegex.firstMatch(text);
    if (match != null) {
      final String rawNumber = match.group(1)?.replaceAll('.', '') ?? '';
      return int.tryParse(rawNumber);
    }

    // Fallback: cari angka diikuti kata "ribu" atau pola angka dengan titik
    final RegExp fallback = RegExp(r'\b([0-9]{1,3}(?:\.[0-9]{3})+)\b');
    final Match? m2 = fallback.firstMatch(text);
    if (m2 != null) {
      final String raw = m2.group(1)?.replaceAll('.', '') ?? '';
      return int.tryParse(raw);
    }
    return null;
  }

  static String _detectSource(String text, String? pkg) {
    final String p = (pkg ?? '').toLowerCase();
    final String t = text.toLowerCase();

    if (p.contains('dana') || t.contains('dana')) return 'DANA';
    if (p.contains('gojek') || t.contains('gopay') || t.contains('gojek')) {
      return 'GoPay';
    }
    if (p.contains('shopee') || t.contains('shopeepay')) return 'ShopeePay';
    if (p.contains('ovo') || t.contains('ovo')) return 'OVO';
    if (p.contains('bca') || t.contains('bca')) return 'BCA';
    if (p.contains('livin') || t.contains('mandiri')) return 'Mandiri';
    if (p.contains('brimo') || t.contains('bri')) return 'BRI';
    if (p.contains('bni') || t.contains('wondr')) return 'BNI';
    if (t.contains('jago')) return 'Bank Jago';
    if (t.contains('seabank')) return 'SeaBank';
    if (t.contains('linkaja')) return 'LinkAja';

    return 'E-Wallet/Bank';
  }

  static TxType _detectTxType(String text) {
    final String lower = text.toLowerCase();

    // Kata kunci pemasukan
    const List<String> incomeKeywords = <String>[
      'menerima',
      'diterima',
      'transfer masuk',
      'dana masuk',
      'saldo masuk',
      'berhasil masuk',
      'top up berhasil',
      'isi saldo berhasil',
      'kredit',
      'ditambahkan',
      'menerima saldo',
      'menerima transfer',
      'kamu dapet',
      'kamu dapat',
    ];

    for (final String k in incomeKeywords) {
      if (lower.contains(k)) return TxType.income;
    }

    // Default mayoritas notifikasi transaksi harian adalah pengeluaran
    return TxType.expense;
  }

  static AccountType _detectAccountType(String source) {
    const Set<String> banks = <String>{
      'BCA',
      'Mandiri',
      'BRI',
      'BNI',
      'Bank Jago',
      'SeaBank',
    };
    if (banks.contains(source)) return AccountType.bank;
    return AccountType.eWallet;
  }

  static String _extractDescription(
    String title,
    String body,
    String source,
    TxType type,
  ) {
    final String text = body.isNotEmpty ? body : title;

    // Bersihkan pola nominal dari keterangan (misal hapus "sebesar Rp25.000")
    String clean = text
        .replaceAll(_amountRegex, '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Pola umum DANA: "Kamu telah membayar Rp... ke [Merchant]"
    final RegExp toMerchantRegex = RegExp(
      r'(?:ke|di|pada|pembayaran)\s+([A-Za-z0-9\s\.\&\-]+?)(?:\s+(?:berhasil|sukses|telah)|$)',
      caseSensitive: false,
    );
    final Match? match = toMerchantRegex.firstMatch(clean);
    if (match != null) {
      final String merchant = match.group(1)?.trim() ?? '';
      if (merchant.length >= 2 && merchant.length <= 40) {
        return '$source - $merchant';
      }
    }

    // Jika pola transfer: "Transfer ke Budi"
    if (type == TxType.expense) {
      return '$source - Pengeluaran';
    } else {
      return '$source - Pemasukan';
    }
  }

  static String? _detectCategoryKeyword(String text) {
    final String lower = text.toLowerCase();

    if (RegExp(r'\b(kopi|makan|food|resto|warung|cafe|bakso|ayam|mie|snack|burger|pizza|tea|minum)\b')
        .hasMatch(lower)) {
      return 'makan';
    }
    if (RegExp(r'\b(gojek|grab|maxim|kereta|krl|mrt|busway|bensin|pertamina|shell|parkir|toll|ojol|transport)\b')
        .hasMatch(lower)) {
      return 'transport';
    }
    if (RegExp(r'\b(pulsa|kuota|pln|listrik|wifi|indihome|pdam|bpjs|tagihan|token)\b')
        .hasMatch(lower)) {
      return 'tagihan';
    }
    if (RegExp(r'\b(shopee|tokopedia|lazada|tiktok|mall|fashion|baju|belanja)\b')
        .hasMatch(lower)) {
      return 'belanja';
    }
    if (RegExp(r'\b(kuliah|kampus|buku|fotokopi|print|ukt|sks|tugas)\b')
        .hasMatch(lower)) {
      return 'kuliah';
    }
    if (RegExp(r'\b(obat|apotek|dokter|klinik|hospital|sehat)\b')
        .hasMatch(lower)) {
      return 'kesehatan';
    }

    return null;
  }
}

