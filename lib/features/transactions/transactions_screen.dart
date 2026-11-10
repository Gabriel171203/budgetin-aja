import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/transaction_tiles.dart';
import '../../data/app_database.dart';
import '../../data/providers.dart';
import '../../state/dashboard_providers.dart';
import 'transaction_sheet.dart';

/// Filter transaksi.
class TxFilter {
  const TxFilter({
    this.type,
    this.categoryId,
    this.accountId,
    this.from,
    this.to,
    this.search = '',
  });

  final TxType? type;
  final int? categoryId;
  final int? accountId;
  final DateTime? from;
  final DateTime? to;
  final String search;

  TxFilter copyWith({
    TxType? type,
    int? categoryId,
    int? accountId,
    DateTime? from,
    DateTime? to,
    String? search,
    bool clearType = false,
    bool clearCategory = false,
    bool clearAccount = false,
    bool clearDate = false,
  }) =>
      TxFilter(
        type: clearType ? null : (type ?? this.type),
        categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
        accountId: clearAccount ? null : (accountId ?? this.accountId),
        from: clearDate ? null : (from ?? this.from),
        to: clearDate ? null : (to ?? this.to),
        search: search ?? this.search,
      );

  bool get isEmpty =>
      type == null &&
      categoryId == null &&
      accountId == null &&
      from == null &&
      to == null &&
      search.isEmpty;
}

final NotifierProvider<TxFilterController, TxFilter> txFilterProvider =
    NotifierProvider<TxFilterController, TxFilter>(TxFilterController.new);

class TxFilterController extends Notifier<TxFilter> {
  @override
  TxFilter build() => const TxFilter();

  void update(TxFilter f) => state = f;
  void clear() => state = const TxFilter();
}

/// Semua transaksi user — filter di-apply di memori supaya pencarian & filter
/// lintas bulan tetap responsif.
final StreamProvider<List<Transaction>> _allTxProvider =
    StreamProvider<List<Transaction>>((Ref ref) {
  final int? userId = ref.watch(currentUserProvider);
  if (userId == null) return const Stream.empty();
  return ref.watch(financeRepositoryProvider).watchTransactions(userId);
});

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TxFilter filter = ref.watch(txFilterProvider);
    final List<Transaction> all =
        ref.watch(_allTxProvider).valueOrNull ?? const <Transaction>[];
    final List<Category> categories =
        ref.watch(categoriesProvider).valueOrNull ?? const <Category>[];
    final List<Account> accounts =
        ref.watch(accountsProvider).valueOrNull ?? const <Account>[];

    final Map<int, Category> catById = <int, Category>{
      for (final Category c in categories) c.id: c,
    };
    final Map<int, Account> accById = <int, Account>{
      for (final Account a in accounts) a.id: a,
    };

    final List<Transaction> list = all.where((Transaction t) {
      if (filter.type != null && t.type != filter.type!.value) return false;
      if (filter.categoryId != null && t.categoryId != filter.categoryId) {
        return false;
      }
      if (filter.accountId != null && t.accountId != filter.accountId) {
        return false;
      }
      if (filter.from != null && t.transactionDate.isBefore(filter.from!)) {
        return false;
      }
      if (filter.to != null && t.transactionDate.isAfter(filter.to!)) {
        return false;
      }
      if (filter.search.isNotEmpty) {
        final String q = filter.search.toLowerCase();
        final String desc = (t.description ?? '').toLowerCase();
        final String cat =
            (catById[t.categoryId]?.name ?? '').toLowerCase();
        final bool amountMatch =
            t.amount.toString().contains(filter.search.trim());
        if (!desc.contains(q) && !cat.contains(q) && !amountMatch) {
          return false;
        }
      }
      return true;
    }).toList();

    final int income = list
        .where((Transaction t) => t.type == TxType.income.value)
        .fold<int>(0, (int s, Transaction t) => s + t.amount);
    final int expense = list
        .where((Transaction t) => t.type == TxType.expense.value)
        .fold<int>(0, (int s, Transaction t) => s + t.amount);

    // Kelompokkan per tanggal.
    final Map<String, List<Transaction>> grouped =
        <String, List<Transaction>>{};
    for (final Transaction t in list) {
      final String key = Format.date(t.transactionDate);
      grouped.putIfAbsent(key, () => <Transaction>[]).add(t);
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Catat'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
          children: [
            const PageHeader(
              title: 'Transaksi',
              subtitle: 'Semua pemasukan dan pengeluaranmu.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: 'Cari transaksi, kategori, nominal...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: filter.search.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _search.clear();
                          ref
                              .read(txFilterProvider.notifier)
                              .update(filter.copyWith(search: ''));
                        },
                      )
                    : null,
              ),
              onChanged: (String v) => ref
                  .read(txFilterProvider.notifier)
                  .update(filter.copyWith(search: v)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: <Widget>[
                  _FilterChip(
                    label: 'Semua',
                    selected: filter.type == null,
                    onTap: () => ref.read(txFilterProvider.notifier).update(
                        filter.copyWith(clearType: true)),
                  ),
                  _FilterChip(
                    label: 'Pengeluaran',
                    selected: filter.type == TxType.expense,
                    onTap: () => ref.read(txFilterProvider.notifier).update(
                        filter.copyWith(type: TxType.expense)),
                  ),
                  _FilterChip(
                    label: 'Pemasukan',
                    selected: filter.type == TxType.income,
                    onTap: () => ref.read(txFilterProvider.notifier).update(
                        filter.copyWith(type: TxType.income)),
                  ),
                  _FilterChip(
                    label: 'Kategori',
                    selected: filter.categoryId != null,
                    onTap: () =>
                        _pickCategory(categories, filter, context),
                  ),
                  _FilterChip(
                    label: 'Akun',
                    selected: filter.accountId != null,
                    onTap: () => _pickAccount(accounts, filter, context),
                  ),
                  _FilterChip(
                    label: 'Periode',
                    selected: filter.from != null,
                    onTap: () => _pickRange(filter, context),
                  ),
                  if (!filter.isEmpty)
                    _FilterChip(
                      label: 'Reset',
                      selected: false,
                      color: AppColors.expense,
                      onTap: () {
                        _search.clear();
                        ref.read(txFilterProvider.notifier).clear();
                      },
                    ),
                ],
              ),
            ),
            if (!filter.isEmpty) ...[
              const SizedBox(height: 12),
              AppCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${list.length} transaksi cocok',
                              style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 4),
                          Text(
                            '+${Format.rupiah(income)}  ·  -${Format.rupiah(expense)}',
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (list.isEmpty)
              EmptyState(
                title: filter.isEmpty
                    ? 'Belum ada transaksi'
                    : 'Tidak ada yang cocok',
                message: filter.isEmpty
                    ? 'Mulai catat pengeluaran pertama kamu supaya kita bisa '
                        'membantu melihat pola keuanganmu.'
                    : 'Coba ubah kata kunci atau filter pencarianmu.',
                actionLabel: 'Tambah transaksi',
                onAction: () => showTransactionSheet(context),
              )
            else
              for (final MapEntry<String, List<Transaction>> e
                  in grouped.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
                  child: Text(
                    e.key,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  child: Column(
                    children: <Widget>[
                      for (final Transaction t in e.value)
                        TransactionTile(
                          transaction: t,
                          category: catById[t.categoryId],
                          accountName: accById[t.accountId]?.name,
                          showDate: false,
                          onTap: () =>
                              showTransactionSheet(context, edit: t),
                        ),
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickCategory(
    List<Category> categories,
    TxFilter filter,
    BuildContext context,
  ) async {
    final int? picked = await showModalBottomSheet<int>(
      context: context,
      builder: (BuildContext ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.all(18),
              child: Text('Pilih kategori',
                  style:
                      TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            ListTile(
              leading: const Icon(Icons.all_inclusive),
              title: const Text('Semua kategori'),
              onTap: () => Navigator.pop(ctx, -1),
            ),
            for (final Category c in categories)
              ListTile(
                leading: CategoryAvatar(
                    icon: c.icon, colorIndex: c.colorIndex, size: 34),
                title: Text(c.name),
                onTap: () => Navigator.pop(ctx, c.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    ref.read(txFilterProvider.notifier).update(picked == -1
        ? filter.copyWith(clearCategory: true)
        : filter.copyWith(categoryId: picked));
  }

  Future<void> _pickAccount(
    List<Account> accounts,
    TxFilter filter,
    BuildContext context,
  ) async {
    final int? picked = await showModalBottomSheet<int>(
      context: context,
      builder: (BuildContext ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.all(18),
              child: Text('Pilih akun',
                  style:
                      TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            ListTile(
              leading: const Icon(Icons.all_inclusive),
              title: const Text('Semua akun'),
              onTap: () => Navigator.pop(ctx, -1),
            ),
            for (final Account a in accounts)
              ListTile(
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: Text(a.name),
                subtitle: Text(AccountType.fromValue(a.type).label),
                onTap: () => Navigator.pop(ctx, a.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    ref.read(txFilterProvider.notifier).update(picked == -1
        ? filter.copyWith(clearAccount: true)
        : filter.copyWith(accountId: picked));
  }

  Future<void> _pickRange(TxFilter filter, BuildContext context) async {
    DateTime? from = filter.from;
    DateTime? to = filter.to;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pilih periode',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Atur rentang tanggal untuk memfilter transaksi.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _RangeDateRow(
                      label: 'Dari tanggal',
                      value: from,
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: ctx,
                          initialDate: from ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                          locale: const Locale('id'),
                        );
                        if (picked != null) {
                          setModalState(() {
                            from = DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                            );
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _RangeDateRow(
                      label: 'Sampai tanggal',
                      value: to,
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: ctx,
                          initialDate: to ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                          locale: const Locale('id'),
                        );
                        if (picked != null) {
                          setModalState(() {
                            to = DateTime(
                              picked.year,
                              picked.month,
                              picked.day,
                            );
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setModalState(() {
                                from = null;
                                to = null;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.expense,
                              side: const BorderSide(color: AppColors.border),
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Hapus periode'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: from != null && to != null
                                ? () {
                                    final DateTime f = from!;
                                    final DateTime t = to!;
                                    Navigator.pop(ctx);
                                    ref
                                        .read(txFilterProvider.notifier)
                                        .update(
                                          filter.copyWith(
                                            from: f,
                                            to: DateTime(
                                              t.year,
                                              t.month,
                                              t.day,
                                            )
                                                .add(const Duration(days: 1))
                                                .subtract(
                                                  const Duration(
                                                    seconds: 1,
                                                  ),
                                                ),
                                          ),
                                        );
                                  }
                                : null,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(double.infinity, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Terapkan'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _RangeDateRow extends StatelessWidget {
  const _RangeDateRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool hasValue = value != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasValue ? AppColors.primary : AppColors.border,
            width: hasValue ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value == null ? 'Belum dipilih' : Format.shortDate(value!),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: hasValue
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.calendar_today,
              size: 20,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySoft : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? c : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? c : AppColors.textSecondary,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 5),
                Icon(Icons.check, size: 15, color: c),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
