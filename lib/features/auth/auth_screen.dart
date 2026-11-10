import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../data/auth_repository.dart';
import '../../data/providers.dart';
import '../../state/notification_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _isRegister = false;
  bool _obscure = true;
  bool _busy = false;
  bool _submitted = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitted == false) setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final AuthRepository repo = ref.read(authRepositoryProvider);
    try {
      if (_isRegister) {
        final user = await repo.register(
          name: _name.text,
          email: _email.text,
          password: _password.text,
        );
        ref.read(currentUserProvider.notifier).setId(user.id);
        await ref.read(notificationControllerProvider).syncForCurrentUser();
        if (!mounted) return;
        context.go('/onboarding');
      } else {
        final user = await repo.login(
          email: _email.text,
          password: _password.text,
        );
        ref.read(currentUserProvider.notifier).setId(user.id);
        await ref.read(notificationControllerProvider).syncForCurrentUser();
        final bool onboarded = await ref
            .read(profileRepositoryProvider)
            .userById(user.id)
            .then((u) => u.onboarded);
        if (!mounted) return;
        context.go(onboarded ? '/home' : '/onboarding');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  AutovalidateMode get _auto => _submitted
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  void _switchMode(bool register) {
    if (_isRegister == register) return;
    setState(() {
      _isRegister = register;
      _error = null;
      _name.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 900;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: wide
              ? _wideLayout(context)
              : _narrowLayout(context, constraints.maxHeight),
        );
      },
    );
  }

  Widget _narrowLayout(BuildContext context, double viewportHeight) {
    final bool compact = viewportHeight < 760;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _BrandPanel(wide: false, compact: compact),
          Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              compact ? 24 : 28,
              24,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: _buildForm(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _wideLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Expanded(flex: 5, child: _BrandPanel(wide: true, compact: false)),
        Expanded(
          flex: 4,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: _buildForm(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _AuthTabs(
            isRegister: _isRegister,
            onChanged: _busy ? null : _switchMode,
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
              alignment: Alignment.centerLeft,
              children: <Widget>[...previous, ?current],
            ),
            child: Text(
              _isRegister
                  ? 'Cukup 30 detik. Tanpa verifikasi email.'
                  : 'Masuk untuk melanjutkan catatanmu.',
              key: ValueKey<bool>(_isRegister),
              style: const TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (_isRegister) ...<Widget>[
                  TextFormField(
                    controller: _name,
                    enabled: !_busy,
                    autovalidateMode: _auto,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    autofillHints: const <String>[AutofillHints.name],
                    decoration: const InputDecoration(
                      labelText: 'Nama',
                      hintText: 'Nama panggilanmu',
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                    ),
                    validator: Validators.name,
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          TextFormField(
            controller: _email,
            enabled: !_busy,
            autovalidateMode: _auto,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'kamu@kampus.ac.id',
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
            ),
            validator: Validators.email,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _password,
            enabled: !_busy,
            autovalidateMode: _auto,
            obscureText: _obscure,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            autofillHints: <String>[
              _isRegister ? AutofillHints.newPassword : AutofillHints.password,
            ],
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Minimal 6 karakter',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Tampilkan password' : 'Sembunyikan',
                iconSize: 20,
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: Validators.password,
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: _isRegister ? _strengthMeter() : const SizedBox(width: 0),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (Widget child, Animation<double> a) =>
                SizeTransition(sizeFactor: a, child: child),
            child: _error == null
                ? const SizedBox.shrink(key: ValueKey<String>('empty'))
                : Padding(
                    key: ValueKey<String>(_error!),
                    padding: const EdgeInsets.only(top: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.error_outline_rounded,
                            color: AppColors.risk,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              color: AppColors.risk,
                              fontSize: 13,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(_isRegister ? 'Buat akun' : 'Masuk'),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              const Icon(
                Icons.lock_outline_rounded,
                size: 15,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Data hanya tersimpan di perangkat ini, tanpa server.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _strengthMeter() {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _password,
      builder: (BuildContext context, TextEditingValue v, Widget? _) {
        if (v.text.isEmpty) return const SizedBox(width: 0);
        final _Strength s = _Strength.of(v.text);
        return Padding(
          padding: const EdgeInsets.only(top: 12, right: 2),
          child: Row(
            children: <Widget>[
              for (int i = 0; i < 3; i++) ...<Widget>[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    height: 3,
                    decoration: BoxDecoration(
                      color: i < s.level ? s.color : AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                if (i < 2) const SizedBox(width: 5),
              ],
              const SizedBox(width: 10),
              Text(
                s.label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: s.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({required this.wide, required this.compact});

  final bool wide;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double topInset = wide ? 0 : MediaQuery.paddingOf(context).top;
    final double edge = wide ? 56 : 24;
    final double headlineSize = wide ? 38 : (compact ? 27 : 31);

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const _Wordmark(),
        SizedBox(height: wide ? 44 : (compact ? 26 : 34)),
        Text.rich(
          TextSpan(
            children: <InlineSpan>[
              const TextSpan(text: 'Uang bulananmu,\nlebih '),
              const TextSpan(
                text: 'terkendali',
                style: TextStyle(
                  color: AppColors.primaryOnInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const TextSpan(text: '.'),
            ],
          ),
          style: TextStyle(
            fontSize: headlineSize,
            fontWeight: FontWeight.w800,
            height: 1.14,
            letterSpacing: -1,
            color: AppColors.onInk,
          ),
        ),
        if (!compact) ...<Widget>[
          const SizedBox(height: 12),
          const Text(
            'Catat pemasukan dan pengeluaran, atur budget, dan tahu '
            'sisa uang harianmu.',
            style: TextStyle(
              fontSize: 14,
              height: 1.55,
              color: AppColors.onInkMuted,
            ),
          ),
          const SizedBox(height: 22),
          const _MetaLine(),
        ],
        SizedBox(height: wide ? 40 : (compact ? 22 : 28)),
        SizedBox(
          height: wide ? 76 : 48,
          child: const CustomPaint(
            painter: _TrendPainter(),
            size: Size.infinite,
          ),
        ),
      ],
    );

    return ClipRRect(
      borderRadius: wide
          ? BorderRadius.zero
          : const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Container(
        color: AppColors.ink,
        padding: EdgeInsets.fromLTRB(
          edge,
          topInset + (wide ? 56 : (compact ? 22 : 30)),
          edge,
          wide ? 56 : 0,
        ),
        child: wide ? Center(child: content) : content,
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.onInk,
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(
            Icons.savings_rounded,
            color: AppColors.ink,
            size: 20,
          ),
        ),
        const SizedBox(width: 11),
        const Text(
          'MAHASISWAKU',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.2,
            color: AppColors.onInk,
          ),
        ),
      ],
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 18,
      runSpacing: 8,
      children: <Widget>[
        _MetaItem('Offline'),
        _MetaItem('Tanpa server'),
        _MetaItem('Gratis'),
      ],
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 4,
          height: 4,
          decoration: const BoxDecoration(
            color: AppColors.primaryOnInk,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            color: AppColors.onInkMuted,
          ),
        ),
      ],
    );
  }
}

class _AuthTabs extends StatelessWidget {
  const _AuthTabs({required this.isRegister, required this.onChanged});

  final bool isRegister;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _Tab(
          label: 'Masuk',
          selected: !isRegister,
          onTap: onChanged == null ? null : () => onChanged!(false),
        ),
        const SizedBox(width: 28),
        _Tab(
          label: 'Daftar',
          selected: isRegister,
          onTap: onChanged == null ? null : () => onChanged!(true),
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        hoverColor: AppColors.surfaceMuted,
        splashColor: AppColors.primarySoft,
        highlightColor: AppColors.primarySoft,
        child: SizedBox(
          height: 48,
          child: Align(
            alignment: Alignment.bottomLeft,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.only(bottom: 9),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: selected ? AppColors.primary : Colors.transparent,
                    width: 2.5,
                  ),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: -0.2,
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textTertiary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Garis tren halus di dasar panel merek — merujuk pada grafik arus kas.
class _TrendPainter extends CustomPainter {
  const _TrendPainter();

  static const List<double> _points = <double>[
    0.72,
    0.66,
    0.78,
    0.58,
    0.64,
    0.46,
    0.54,
    0.34,
    0.42,
    0.24,
    0.3,
    0.12,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final double stepX = size.width / (_points.length - 1);

    final Path line = Path();
    for (int i = 0; i < _points.length; i++) {
      final Offset p = Offset(i * stepX, size.height * _points[i]);
      if (i == 0) {
        line.moveTo(p.dx, p.dy);
      } else {
        line.lineTo(p.dx, p.dy);
      }
    }

    final Path area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      line,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TrendPainter oldDelegate) => false;
}

class _Strength {
  const _Strength(this.level, this.label, this.color);

  final int level;
  final String label;
  final Color color;

  static _Strength of(String raw) {
    int score = 0;
    if (raw.length >= 6) score++;
    if (raw.length >= 10) score++;
    final bool hasLetter = raw.contains(RegExp(r'[A-Za-z]'));
    final bool hasDigit = raw.contains(RegExp(r'[0-9]'));
    final bool hasSymbol = raw.contains(RegExp(r'[^A-Za-z0-9]'));
    final bool mixedCase =
        raw.contains(RegExp(r'[a-z]')) && raw.contains(RegExp(r'[A-Z]'));
    if (hasLetter && hasDigit) score++;
    if (hasSymbol || mixedCase) score++;

    if (score <= 1) return const _Strength(1, 'Lemah', AppColors.risk);
    if (score == 2) return const _Strength(2, 'Sedang', AppColors.warning);
    return const _Strength(3, 'Kuat', AppColors.income);
  }
}
