import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_database.dart';
import '../data/providers.dart';
import '../services/sync/notification_parser.dart';
import 'dashboard_providers.dart';

/// Transaksi yang terdeteksi dari notifikasi atau impor file yang menunggu konfirmasi.
class PendingTransaction {
  const PendingTransaction({
    required this.id,
    required this.source,
    required this.amount,
    required this.type,
    required this.description,
    required this.date,
    this.suggestedAccountId,
    this.suggestedCategoryId,
  });

  final String id;
  final String source;
  final int amount;
  final TxType type;
  final String description;
  final DateTime date;
  final int? suggestedAccountId;
  final int? suggestedCategoryId;

  PendingTransaction copyWith({
    String? id,
    String? source,
    int? amount,
    TxType? type,
    String? description,
    DateTime? date,
    int? suggestedAccountId,
    int? suggestedCategoryId,
  }) =>
      PendingTransaction(
        id: id ?? this.id,
        source: source ?? this.source,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        description: description ?? this.description,
        date: date ?? this.date,
        suggestedAccountId: suggestedAccountId ?? this.suggestedAccountId,
        suggestedCategoryId: suggestedCategoryId ?? this.suggestedCategoryId,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'source': source,
        'amount': amount,
        'type': type.value,
        'description': description,
        'date': date.toIso8601String(),
        'suggestedAccountId': suggestedAccountId,
        'suggestedCategoryId': suggestedCategoryId,
      };

  factory PendingTransaction.fromJson(Map<String, dynamic> json) =>
      PendingTransaction(
        id: json['id'] as String,
        source: json['source'] as String? ?? 'Notifikasi',
        amount: json['amount'] as int? ?? 0,
        type: TxType.fromValue(json['type'] as String? ?? 'EXPENSE'),
        description: json['description'] as String? ?? '',
        date: DateTime.tryParse(json['date'] as String? ?? '') ??
            DateTime.now(),
        suggestedAccountId: json['suggestedAccountId'] as int?,
        suggestedCategoryId: json['suggestedCategoryId'] as int?,
      );
}

/// Pengaturan sinkronisasi notifikasi.
class SyncSettings {
  const SyncSettings({
    this.enabled = true,
    this.autoSave = false,
  });

  final bool enabled;
  final bool autoSave;

  SyncSettings copyWith({bool? enabled, bool? autoSave}) => SyncSettings(
        enabled: enabled ?? this.enabled,
        autoSave: autoSave ?? this.autoSave,
      );
}

const String _kPendingTxKey = 'mahasiswaku_pending_transactions';
const String _kSyncEnabledKey = 'mahasiswaku_sync_enabled';
const String _kSyncAutoSaveKey = 'mahasiswaku_sync_autosave';

/// Notifier pengaturan sinkronisasi.
final NotifierProvider<SyncSettingsNotifier, SyncSettings> syncSettingsProvider =
    NotifierProvider<SyncSettingsNotifier, SyncSettings>(
        SyncSettingsNotifier.new);

class SyncSettingsNotifier extends Notifier<SyncSettings> {
  @override
  SyncSettings build() {
    _load();
    return const SyncSettings();
  }

  Future<void> _load() async {
    final SharedPreferences sp = await SharedPreferences.getInstance();
    final bool en = sp.getBool(_kSyncEnabledKey) ?? true;
    final bool auto = sp.getBool(_kSyncAutoSaveKey) ?? false;
    state = SyncSettings(enabled: en, autoSave: auto);
  }

  Future<void> setEnabled(bool value) async {
    state = state.copyWith(enabled: value);
    final SharedPreferences sp = await SharedPreferences.getInstance();
    await sp.setBool(_kSyncEnabledKey, value);
  }

  Future<void> setAutoSave(bool value) async {
    state = state.copyWith(autoSave: value);
    final SharedPreferences sp = await SharedPreferences.getInstance();
    await sp.setBool(_kSyncAutoSaveKey, value);
  }
}

/// Daftar transaksi yang terdeteksi dan menunggu tinjauan/konfirmasi pengguna.
final NotifierProvider<PendingTransactionsNotifier, List<PendingTransaction>>
    pendingTransactionsProvider =
    NotifierProvider<PendingTransactionsNotifier, List<PendingTransaction>>(
        PendingTransactionsNotifier.new);

class PendingTransactionsNotifier extends Notifier<List<PendingTransaction>> {
  @override
  List<PendingTransaction> build() {
    _restore();
    return const <PendingTransaction>[];
  }

  Future<void> _restore() async {
    final SharedPreferences sp = await SharedPreferences.getInstance();
    final String? raw = sp.getString(_kPendingTxKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
        state = list
            .map((e) => PendingTransaction.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
  }

  Future<void> _persist() async {
    final SharedPreferences sp = await SharedPreferences.getInstance();
    final String raw =
        jsonEncode(state.map((PendingTransaction t) => t.toJson()).toList());
    await sp.setString(_kPendingTxKey, raw);
  }

  /// Tambahkan transaksi dari hasil parsing notifikasi.
  Future<void> addParsedNotification(ParsedNotification parsed) async {
    // Cari akun yang paling cocok berdasarkan tipe
    final List<Account> accounts =
        ref.read(accountsProvider).valueOrNull ?? const <Account>[];
    int? matchedAccountId;
    for (final Account a in accounts) {
      if (a.type == parsed.suggestedAccountType.value) {
        matchedAccountId = a.id;
        break;
      }
    }
    matchedAccountId ??= accounts.isNotEmpty ? accounts.first.id : null;

    // Cari kategori yang cocok
    final List<Category> categories =
        ref.read(categoriesProvider).valueOrNull ?? const <Category>[];
    int? matchedCategoryId;
    if (parsed.suggestedCategoryKeyword != null) {
      for (final Category c in categories) {
        if (c.name.toLowerCase().contains(parsed.suggestedCategoryKeyword!)) {
          matchedCategoryId = c.id;
          break;
        }
      }
    }
    // Fallback: kategori pertama yang sesuai tipe
    if (matchedCategoryId == null) {
      final String requiredType =
          parsed.type == TxType.income ? 'INCOME' : 'EXPENSE';
      for (final Category c in categories) {
        if (c.type == requiredType) {
          matchedCategoryId = c.id;
          break;
        }
      }
    }

    final PendingTransaction item = PendingTransaction(
      id: '${DateTime.now().millisecondsSinceEpoch}_${parsed.amount}',
      source: parsed.sourceApp,
      amount: parsed.amount,
      type: parsed.type,
      description: parsed.description,
      date: parsed.timestamp,
      suggestedAccountId: matchedAccountId,
      suggestedCategoryId: matchedCategoryId,
    );

    // Cek apakah auto-save aktif
    final bool autoSave = ref.read(syncSettingsProvider).autoSave;
    final int? userId = ref.read(currentUserProvider);
    if (autoSave &&
        userId != null &&
        matchedAccountId != null &&
        matchedCategoryId != null) {
      await ref.read(financeRepositoryProvider).addTransaction(
            userId: userId,
            accountId: matchedAccountId,
            categoryId: matchedCategoryId,
            type: item.type,
            amount: item.amount,
            date: item.date,
            description: item.description,
          );
      ref.invalidate(dashboardProvider);
      return;
    }

    state = <PendingTransaction>[item, ...state];
    await _persist();
  }

  /// Konfirmasi dan simpan transaksi ke database utama.
  Future<void> confirmAndSave(
    PendingTransaction item, {
    int? accountId,
    int? categoryId,
    String? note,
  }) async {
    final int? userId = ref.read(currentUserProvider);
    if (userId == null) return;

    final int accId = item.suggestedAccountId ?? accountId ?? 0;
    final int catId = item.suggestedCategoryId ?? categoryId ?? 0;
    if (accId == 0 || catId == 0) return;

    await ref.read(financeRepositoryProvider).addTransaction(
          userId: userId,
          accountId: accId,
          categoryId: catId,
          type: item.type,
          amount: item.amount,
          date: item.date,
          description: note ?? item.description,
        );

    state = state.where((PendingTransaction t) => t.id != item.id).toList();
    await _persist();
    ref.invalidate(dashboardProvider);
  }

  /// Abaikan transaksi
  Future<void> dismiss(String id) async {
    state = state.where((PendingTransaction t) => t.id != id).toList();
    await _persist();
  }

  /// Bersihkan semua
  Future<void> clearAll() async {
    state = const <PendingTransaction>[];
    await _persist();
  }
}

