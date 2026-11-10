import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:keuangan_app/features/auth/auth_screen.dart';

void main() {
  Future<void> pumpAuth(
    WidgetTester tester, {
    Size size = const Size(400, 920),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: AuthScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('mode default menampilkan form masuk', (WidgetTester tester) async {
    await pumpAuth(tester);

    expect(find.text('MAHASISWAKU'), findsOneWidget);
    expect(find.textContaining('terkendali', findRichText: true), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
    expect(find.text('Daftar'), findsOneWidget);
    expect(find.text('Masuk untuk melanjutkan catatanmu.'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Nama'), findsNothing);
  });

  testWidgets('beralih ke mode daftar menambahkan field nama',
      (WidgetTester tester) async {
    await pumpAuth(tester);

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Cukup 30 detik. Tanpa verifikasi email.'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.text('Nama'), findsOneWidget);
    expect(find.text('Buat akun'), findsOneWidget);

    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk untuk melanjutkan catatanmu.'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Nama'), findsNothing);
  });

  testWidgets('meter kekuatan password muncul saat diisi di mode daftar',
      (WidgetTester tester) async {
    await pumpAuth(tester);
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Lemah'), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(2), 'abc123');
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Sedang'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(2), 'Abc123!xyz9');
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Kuat'), findsOneWidget);
  });

  testWidgets('toggle visibilitas password bekerja', (WidgetTester tester) async {
    await pumpAuth(tester);

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('validasi kosong menampilkan error di bawah field',
      (WidgetTester tester) async {
    await pumpAuth(tester);

    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });

  testWidgets('error validasi hilang setelah input diperbaiki',
      (WidgetTester tester) async {
    await pumpAuth(tester);

    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Email wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'kamu@kampus.ac.id');
    await tester.enterText(find.byType(TextFormField).at(1), 'rahasia123');
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Email wajib diisi'), findsNothing);
    expect(find.text('Password wajib diisi'), findsNothing);
  });

  testWidgets('layout lebar memakai dua panel tanpa overflow',
      (WidgetTester tester) async {
    await pumpAuth(tester, size: const Size(1200, 820));

    expect(tester.takeException(), isNull);
    expect(find.text('MAHASISWAKU'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Masuk'), findsWidgets);
  });

  testWidgets('layout sempit tidak overflow', (WidgetTester tester) async {
    await pumpAuth(tester, size: const Size(320, 600));

    expect(tester.takeException(), isNull);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });
}
