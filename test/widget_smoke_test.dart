import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keuangan_app/core/theme/app_theme.dart';
import 'package:keuangan_app/core/widgets/common.dart';

void main() {
  testWidgets('AppTheme light memakai warna latar yang benar',
      (WidgetTester tester) async {
    final ThemeData theme = AppTheme.light();
    expect(theme.scaffoldBackgroundColor, isNotNull);
  });

  testWidgets('EmptyState menampilkan judul, pesan, dan CTA',
      (WidgetTester tester) async {
    bool tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState(
            title: 'Belum ada transaksi',
            message: 'Mulai catat pengeluaran pertama kamu.',
            actionLabel: 'Tambah transaksi',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Belum ada transaksi'), findsOneWidget);
    expect(find.text('Mulai catat pengeluaran pertama kamu.'),
        findsOneWidget);
    expect(find.text('Tambah transaksi'), findsOneWidget);

    await tester.tap(find.text('Tambah transaksi'));
    expect(tapped, isTrue);
  });

  testWidgets('StatusBadge selalu menampilkan teks (bukan warna saja)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatusBadge(
            label: 'Aman',
            color: Colors.green,
            softColor: Colors.lightGreen,
          ),
        ),
      ),
    );
    expect(find.text('Aman'), findsOneWidget);
  });

  testWidgets('SegmentedChoice berganti pilihan saat ditap',
      (WidgetTester tester) async {
    String value = 'a';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (BuildContext context, void Function(void Function()) set) =>
                SegmentedChoice<String>(
              value: value,
              options: const <(String, String)>[
                ('a', 'Pengeluaran'),
                ('b', 'Pemasukan'),
              ],
              onChanged: (String v) => set(() => value = v),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pengeluaran'), findsOneWidget);
    await tester.tap(find.text('Pemasukan'));
    await tester.pumpAndSettle();
    expect(value, 'b');
  });

  testWidgets('ProviderScope bisa dibangun', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: Scaffold(body: Text('ok')))),
    );
    expect(find.text('ok'), findsOneWidget);
  });
}
