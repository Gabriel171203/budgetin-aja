import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keuangan_app/state/privacy_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('default saldo terlihat dan toggle menyimpan preferensi', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(balanceVisibilityProvider), isFalse);

    await container.read(balanceVisibilityProvider.notifier).toggle();
    expect(container.read(balanceVisibilityProvider), isTrue);
    expect(
      (await SharedPreferences.getInstance()).getBool(kHideBalanceKey),
      isTrue,
    );

    await container.read(balanceVisibilityProvider.notifier).toggle();
    expect(container.read(balanceVisibilityProvider), isFalse);
  });

  test('preferensi tersimpan dipulihkan saat provider dibangun', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      kHideBalanceKey: true,
    });
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(container.read(balanceVisibilityProvider), isTrue);
  });
}
