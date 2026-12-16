import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:campus_notify/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('alur utama: login, cari pengumuman, lalu buka chat asisten', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // 1. Halaman login tampil untuk pengguna yang belum login.
    expect(find.text('Login Campus Notify'), findsOneWidget);

    // 2. Login dengan email dan password valid (mock auth).
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'risky@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'rahasia123');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // 3. Home page menampilkan daftar pengumuman.
    expect(find.text('Campus Notify'), findsOneWidget);
    expect(find.text('Pengumuman terbaru'), findsOneWidget);
    expect(find.text('Jadwal kuliah berubah'), findsOneWidget);

    // 4. Cari pengumuman berdasarkan judul.
    await tester.enterText(
      find.byKey(const Key('search-announcement-field')),
      'jadwal',
    );
    await tester.pumpAndSettle();
    expect(find.text('Jadwal kuliah berubah'), findsOneWidget);
    expect(find.text('Pendaftaran KRS semester genap'), findsNothing);

    // 5. Buka halaman chat asisten.
    await tester.tap(find.byTooltip('Chat Asisten'));
    await tester.pumpAndSettle();
    expect(find.text('Chat Asisten Kampus'), findsOneWidget);

    // 6. Kirim pertanyaan dan pastikan balasan muncul (AI atau fallback).
    await tester.enterText(find.byType(TextField), 'jadwal kuliah');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('jadwal kuliah'), findsOneWidget);
    expect(find.textContaining('Jadwal kuliah berubah'), findsWidgets);
  });
}
