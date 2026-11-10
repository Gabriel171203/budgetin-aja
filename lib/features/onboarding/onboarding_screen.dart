import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common.dart';
import '../../data/app_database.dart';
import '../../data/budget_repository.dart';
import '../../data/providers.dart';
import '../../state/notification_providers.dart';

const List<String> kStatusOptions = <String>[
  'Mahasiswa',
  'Mahasiswa + kerja',
  'Mahasiswa + freelance',
];

const List<String> kMoneySources = <String>[
  'Orang tua',
  'Beasiswa',
  'Freelance',
  'Part-time',
  'Bisnis',
  'Lainnya',
];

const List<String> kFinancialGoals = <String>[
  'Mengontrol pengeluaran',
  'Menabung',
  'Menghindari kehabisan uang',
  'Mengatur uang bulanan',
  'Membayar kebutuhan kuliah',
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  static const int _totalSteps = 5;

  String? _status;
  final TextEditingController _income = TextEditingController();
  final List<String> _sources = <String>[];
  final List<String> _goals = <String>[];
  final TextEditingController _walletName =
      TextEditingController(text: 'Tunai');
  final TextEditingController _walletBalance = TextEditingController();
  AccountType _walletType = AccountType.cash;
  bool _busy = false;

  @override
  void dispose() {
    _income.dispose();
    _walletName.dispose();
    _walletBalance.dispose();
    super.dispose();
  }

  bool get _canContinue {
    switch (_step) {
      case 0:
        return _status != null;
      case 1:
        return (Validators.amount(_income.text) == null);
      case 2:
        return _sources.isNotEmpty;
      case 3:
        return _goals.isNotEmpty;
      case 4:
        return _walletName.text.trim().isNotEmpty;
      default:
        return true;
    }
  }

  Future<void> _next() async {
    if (!_canContinue) return;
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
      return;
    }
    await _finish(createWallet: true);
  }

  Future<void> _finish({required bool createWallet}) async {
    setState(() => _busy = true);
    final int? userId = ref.read(currentUserProvider);
    if (userId == null) return;
    if (createWallet) {
      final String name = _walletName.text.trim();
      await ref.read(financeRepositoryProvider).addAccount(
            userId,
            name: name.isEmpty ? 'Tunai' : name,
            type: _walletType,
            openingBalance: Validators.parseInt(_walletBalance.text) ?? 0,
          );
    }
    await ref.read(profileRepositoryProvider).saveOnboarding(
          userId: userId,
          status: _status!,
          monthlyIncome: Validators.parseInt(_income.text) ?? 0,
          moneySources: _sources,
          financialGoals: _goals,
        );
    if (!mounted) return;
    await ref
        .read(notificationControllerProvider)
        .syncForCurrentUser(requestPermission: true);
    if (!mounted) return;
    setState(() => _busy = false);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  if (_step > 0)
                    IconButton(
                      onPressed: () => setState(() => _step--),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Langkah ${_step + 1} dari $_totalSteps',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        LabeledProgress(
                          percent: ((_step + 1) / _totalSteps) * 100,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                layoutBuilder: (Widget? current, List<Widget> previous) {
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: <Widget>[
                      ...previous,
                      ?current,
                    ],
                  );
                },
                child: SingleChildScrollView(
                  key: ValueKey<int>(_step),
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                  child: _buildStep(context),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    onPressed: (_canContinue && !_busy) ? _next : null,
                    child: _busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.4, color: Colors.white),
                          )
                        : Text(_step == _totalSteps - 1
                            ? 'Simpan & mulai'
                            : 'Lanjut'),
                  ),
                  if (_step == _totalSteps - 1)
                    TextButton(
                      onPressed: _busy ? null : () => _finish(createWallet: false),
                      child: const Text('Lewati dulu'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context) {
    switch (_step) {
      case 0:
        return _stepStatus(context);
      case 1:
        return _stepIncome(context);
      case 2:
        return _stepSources(context);
      case 3:
        return _stepGoals(context);
      default:
        return _stepWallet(context);
    }
  }

  Widget _stepStatus(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Apa status kamu?',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Ini membantu kami menyesuaikan saran budget dengan kondisimu.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        for (final String option in kStatusOptions) ...[
          _OptionTile(
            label: option,
            selected: _status == option,
            onTap: () => setState(() => _status = option),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _stepIncome(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Berapa rata-rata pemasukan bulananmu?',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Contoh: Rp2.000.000. Angka ini dipakai untuk merekomendasikan '
          'budget awal, dan bisa kamu ubah kapan saja.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        TextFormField(
          controller: _income,
          keyboardType: TextInputType.number,
          style: const TextStyle(
              fontSize: 26, fontWeight: FontWeight.w700),
          decoration: const InputDecoration(
            labelText: 'Pemasukan bulanan',
            hintText: 'Rp2.000.000',
            prefixIcon: Icon(Icons.payments_outlined),
          ),
          validator: (String? v) => Validators.amount(v),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 18),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Contoh pembagian untuk pemasukanmu',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              for (final ({String label, double ratio, int amount}) r
                  in BudgetRepository.recommend(
                      Validators.parseInt(_income.text) ?? 0))
                KeyValueRow(
                  label: r.label,
                  value: Format.rupiah(r.amount),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stepSources(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dari mana uangmu berasal?',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('Boleh pilih lebih dari satu.',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 22),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: kMoneySources
              .map(
                (String s) => ChoiceChip(
                  label: Text(s),
                  selected: _sources.contains(s),
                  onSelected: (bool v) => setState(() {
                    v ? _sources.add(s) : _sources.remove(s);
                  }),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _stepGoals(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Apa tujuan finansialmu?',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('Pilih yang paling ingin kamu capai dulu.',
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 22),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: kFinancialGoals
              .map(
                (String s) => ChoiceChip(
                  label: Text(s),
                  selected: _goals.contains(s),
                  onSelected: (bool v) => setState(() {
                    v ? _goals.add(s) : _goals.remove(s);
                  }),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 18),
        AppCard(
          color: AppColors.primarySoft,
          borderColor: Colors.transparent,
          child: Row(
            children: [
              const Icon(Icons.tips_and_updates_outlined,
                  color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Satu langkah lagi: isi saldo dompet pertamamu supaya batas '
                  'harian dan forecast langsung akurat.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stepWallet(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dompet pertamamu', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'Isi saldo yang kamu punya sekarang. Angka ini jadi titik awal '
          'perhitungan batas harian dan forecast, dan bisa diubah kapan saja.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        TextField(
          controller: _walletName,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nama dompet',
            hintText: 'Tunai, BCA, DANA...',
            prefixIcon: Icon(Icons.account_balance_wallet_outlined),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _walletBalance,
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
          decoration: const InputDecoration(
            labelText: 'Saldo saat ini',
            hintText: 'Rp0',
            prefixIcon: Icon(Icons.payments_outlined),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 18),
        Text('Jenis dompet', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: AccountType.values
              .map(
                (AccountType t) => ChoiceChip(
                  label: Text(t.label),
                  selected: _walletType == t,
                  onSelected: (_) => setState(() => _walletType = t),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 18),
        AppCard(
          color: AppColors.primarySoft,
          borderColor: Colors.transparent,
          child: Row(
            children: [
              const Icon(Icons.lightbulb_outline, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Saldo ini bukan pemasukan. Pemasukan dan pengeluaran yang '
                  'kamu catat nanti menambah atau mengurangi saldo dompet ini.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                color: selected ? AppColors.primary : AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
