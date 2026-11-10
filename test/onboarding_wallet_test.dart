import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:keuangan_app/features/onboarding/onboarding_screen.dart';

void main() {
  Future<void> pumpOnboarding(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapNext(WidgetTester tester) async {
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
  }

  Future<void> goToWalletStep(WidgetTester tester) async {
    await pumpOnboarding(tester);

    await tester.tap(find.text('Mahasiswa'));
    await tester.pumpAndSettle();
    await tapNext(tester);

    await tester.enterText(find.byType(TextField).first, '2000000');
    await tester.pumpAndSettle();
    await tapNext(tester);

    await tester.tap(find.text('Orang tua'));
    await tester.pumpAndSettle();
    await tapNext(tester);

    await tester.tap(find.text('Menabung'));
    await tester.pumpAndSettle();
    await tapNext(tester);
  }

  testWidgets('langkah terakhir meminta saldo dompet dan bisa dilewati',
      (WidgetTester tester) async {
    await goToWalletStep(tester);

    expect(find.text('Langkah 5 dari 5'), findsOneWidget);
    expect(find.text('Dompet pertamamu'), findsOneWidget);
    expect(find.text('Saldo saat ini'), findsOneWidget);
    expect(find.text('Simpan & mulai'), findsOneWidget);
    expect(find.text('Lewati dulu'), findsOneWidget);
  });

  testWidgets('nama dompet kosong menonaktifkan tombol simpan',
      (WidgetTester tester) async {
    await goToWalletStep(tester);

    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    final FilledButton save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Simpan & mulai'),
    );
    expect(save.onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, 'DANA');
    await tester.pumpAndSettle();

    final FilledButton enabled = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Simpan & mulai'),
    );
    expect(enabled.onPressed, isNotNull);
  });
}
