import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/transaction_tiles.dart';
import '../../data/app_database.dart';
import '../../data/finance_repository.dart';
import '../../data/providers.dart';
import '../../state/dashboard_providers.dart';

/// Bottom sheet tambah/edit transaksi (PRD §23 — target 5–10 detik).
Future<void> showTransactionSheet(
  BuildContext context, {
  Transaction? edit,
  TxType initialType = TxType.expense,
  int? presetCategoryId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: TransactionSheet(
        edit: edit,
        initialType: initialType,
        presetCategoryId: presetCategoryId,
      ),
    ),
  );
}

class TransactionSheet extends ConsumerStatefulWidget {
  const TransactionSheet({
    super.key,
    this.edit,
    required this.initialType,
    this.presetCategoryId,
  });

  final Transaction? edit;
  final TxType initialType;
  final int? presetCategoryId;

  @override
  ConsumerState<TransactionSheet> createState() => _TransactionSheetState();
}

class _TransactionSheetState extends ConsumerState<TransactionSheet> {
  late TxType _type;
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _note = TextEditingController();

  int? _categoryId;
  int? _accountId;
  late DateTime _date;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final Transaction? e = widget.edit;
    _type = e != null ? TxType.fromValue(e.type) : widget.initialType;
    if (e != null) {
      _amount.text = Format.number(e.amount);
      _note.text = e.description ?? '';
      _categoryId = e.categoryId;
      _accountId = e.accountId;
      _date = e.transactionDate;
    } else {
      _date = DateTime.now();
      _categoryId = widget.presetCategoryId;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  List<Category> get _categories {
    final List<Category> all =
        ref.watch(categoriesProvider).valueOrNull ?? const <Category>[];
    return all
        .where((Category c) =>
            c.type == (_type == TxType.income ? 'INCOME' : 'EXPENSE'))
        .toList();
  }

  List<Account> get _accounts =>
      ref.watch(accountsProvider).valueOrNull ?? const <Account>[];

  List<AccountWithBalance> get _accountsWithBalance =>
      ref.watch(accountsWithBalanceProvider).valueOrNull ??
      const <AccountWithBalance>[];

  AccountWithBalance? get _selectedAccountWithBal {
    final int? id = _accountId;
    if (id == null) return null;
    for (final AccountWithBalance a in _accountsWithBalance) {
      if (a.account.id == id) return a;
    }
    return null;
  }

  Future<void> _ensureSelections() async {
    _categoryId ??=
        _categories.isNotEmpty ? _categories.first.id : null;
    _accountId ??=
        _accounts.isNotEmpty ? _accounts.first.id : null;
  }

  Future<void> _save() async {
    final int? amount = Validators.parseInt(_amount.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Masukkan nominal yang valid.');
      return;
    }
    await _ensureSelections();
    final int? categoryId = _categoryId;
    final int? accountId = _accountId;
    final int? userId = ref.read(currentUserProvider);
    if (categoryId == null || accountId == null || userId == null) {
      setState(() => _error = 'Pilih kategori dan akun terlebih dahulu.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(financeRepositoryProvider);
    try {
      if (widget.edit != null) {
        await repo.updateTransaction(
          widget.edit!.id,
          accountId: accountId,
          categoryId: categoryId,
          type: _type,
          amount: amount,
          date: _date,
          description: _note.text,
        );
      } else {
        await repo.addTransaction(
          userId: userId,
          accountId: accountId,
          categoryId: categoryId,
          type: _type,
          amount: amount,
          date: _date,
          description: _note.text,
        );
      }
      final int updatedBal = await repo.accountBalance(accountId);
      final AccountWithBalance? currentAcc = _selectedAccountWithBal;
      final String accName = currentAcc?.account.name ?? 'Akun';
      final String snackMessage;
      if (_type == TxType.expense && updatedBal < 0) {
        snackMessage =
            'Pengeluaran Rp${Format.number(amount)} tersimpan. ⚠️ Saldo $accName sekarang minus (${Format.rupiah(updatedBal)})!';
      } else if (_type == TxType.expense && updatedBal == 0) {
        snackMessage =
            'Pengeluaran Rp${Format.number(amount)} tersimpan. ⚠️ Saldo $accName sudah habis (Rp0)!';
      } else {
        snackMessage = widget.edit != null
            ? 'Transaksi diperbarui.'
            : '${_type == TxType.income ? 'Pemasukan' : 'Pengeluaran'} Rp${Format.number(amount)} tersimpan.';
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(snackMessage),
        ),
      );
    } catch (e) {
      setState(() => _error = 'Gagal menyimpan: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final Transaction? e = widget.edit;
    if (e == null) return;
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text('Transaksi ini akan dihapus permanen.'),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.expense,
                minimumSize: const Size(0, 44)),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(financeRepositoryProvider).deleteTransaction(e.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.edit != null
                        ? 'Ubah transaksi'
                        : 'Tambah transaksi',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (widget.edit != null)
                  IconButton(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.expense),
                    tooltip: 'Hapus',
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SegmentedChoice<TxType>(
              value: _type,
              options: <(TxType, String)>[
                (TxType.expense, 'Pengeluaran'),
                (TxType.income, 'Pemasukan'),
              ],
              onChanged: (TxType v) => setState(() {
                _type = v;
                _categoryId = null;
              }),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _amount,
              autofocus: widget.edit == null,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.w800),
              decoration: const InputDecoration(
                labelText: 'Nominal',
                hintText: 'Rp0',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              onChanged: (_) {
                setState(() {
                  _error = null;
                });
              },
            ),
            const SizedBox(height: 18),
            Text('Kategori', style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            _CategoryPicker(
              categories: _categories,
              selected: _categoryId,
              onSelected: (int id) => setState(() => _categoryId = id),
            ),
            const SizedBox(height: 18),
            Text('Akun', style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            _AccountPicker(
              accounts: _accounts,
              accountsWithBalance: _accountsWithBalance,
              selected: _accountId,
              onSelected: (int id) => setState(() => _accountId = id),
            ),
            if (_type == TxType.expense && _selectedAccountWithBal != null)
              _AccountBalanceWarning(
                accountWithBal: _selectedAccountWithBal!,
                enteredAmount: Validators.parseInt(_amount.text),
              ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined,
                        size: 18),
                    label: Text(Format.date(_date)),
                    style:
                        OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Makan siang, tugas kuliah, ...',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 14),
              Text(_error!,
                  style:
                      const TextStyle(color: AppColors.expense, fontSize: 13)),
            ],
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: Colors.white),
                    )
                  : Text(widget.edit != null ? 'Simpan perubahan' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('id'),
    );
    if (picked != null) {
      setState(() => _date = DateTime(
          picked.year, picked.month, picked.day, _date.hour, _date.minute));
    }
  }
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<Category> categories;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const Text('Belum ada kategori. Tambahkan dari Profil.');
    }
    return SizedBox(
      height: 88,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (BuildContext context, int i) {
          final Category c = categories[i];
          final bool isSelected = c.id == selected;
          return GestureDetector(
            onTap: () => onSelected(c.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 76,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primarySoft
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 1.6 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CategoryAvatar(
                    icon: c.icon,
                    colorIndex: c.colorIndex,
                    size: 34,
                    foreground:
                        isSelected ? AppColors.primary : null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AccountPicker extends StatelessWidget {
  const _AccountPicker({
    required this.accounts,
    this.accountsWithBalance = const <AccountWithBalance>[],
    required this.selected,
    required this.onSelected,
  });

  final List<Account> accounts;
  final List<AccountWithBalance> accountsWithBalance;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) {
      return const Text('Belum ada akun. Tambahkan dari Profil.');
    }
    final Map<int, AccountWithBalance> balMap = <int, AccountWithBalance>{
      for (final AccountWithBalance ab in accountsWithBalance) ab.account.id: ab,
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: accounts.map((Account a) {
        final AccountWithBalance? ab = balMap[a.id];
        final bool isNegative = ab?.isNegative ?? false;
        final bool isDepleted = ab?.isDepleted ?? false;

        String labelText = a.name;
        if (isNegative) {
          labelText = '${a.name} (Minus)';
        } else if (isDepleted) {
          labelText = '${a.name} (Habis)';
        }

        return ChoiceChip(
          avatar: isNegative || isDepleted
              ? Icon(
                  isNegative
                      ? Icons.error_outline_rounded
                      : Icons.warning_amber_rounded,
                  size: 16,
                  color: isNegative ? AppColors.risk : AppColors.warning,
                )
              : null,
          label: Text(labelText),
          selected: a.id == selected,
          onSelected: (_) => onSelected(a.id),
        );
      }).toList(),
    );
  }
}

class _AccountBalanceWarning extends StatelessWidget {
  const _AccountBalanceWarning({
    required this.accountWithBal,
    required this.enteredAmount,
  });

  final AccountWithBalance accountWithBal;
  final int? enteredAmount;

  @override
  Widget build(BuildContext context) {
    final int balance = accountWithBal.balance;
    final int amount = enteredAmount ?? 0;
    final String accName = accountWithBal.account.name;

    final String message;
    final bool isRisk;

    if (balance < 0) {
      final int after = balance - amount;
      message = amount > 0
          ? 'Saldo $accName saat ini minus ${Format.rupiah(balance)}. Pengeluaran ini akan membuat saldo semakin minus menjadi ${Format.rupiah(after)}.'
          : 'Saldo $accName saat ini sudah minus (${Format.rupiah(balance)}).';
      isRisk = true;
    } else if (balance == 0) {
      message = amount > 0
          ? 'Saldo $accName sudah habis (Rp0). Pengeluaran ini akan membuat saldo menjadi minus -${Format.rupiah(amount)}.'
          : 'Saldo $accName sudah habis (Rp0).';
      isRisk = true;
    } else if (amount > balance) {
      final int after = balance - amount;
      message =
          'Pengeluaran (${Format.rupiah(amount)}) melebihi sisa saldo $accName (${Format.rupiah(balance)}). Saldo akan menjadi minus ${Format.rupiah(after)}.';
      isRisk = true;
    } else if (amount == balance && amount > 0) {
      message =
          'Pengeluaran ini akan menghabiskan seluruh sisa saldo $accName (menjadi Rp0).';
      isRisk = false;
    } else {
      return const SizedBox.shrink();
    }

    final Color color = isRisk ? AppColors.risk : AppColors.warning;
    final Color soft = isRisk ? AppColors.riskSoft : AppColors.warningSoft;

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isRisk
                ? Icons.error_outline_rounded
                : Icons.warning_amber_rounded,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                color: color,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
