import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:campus_notify/features/chat/domain/repositories/ai_key_repository.dart';
import 'package:campus_notify/features/chat/presentation/pages/ai_settings_page.dart';
import 'package:campus_notify/features/chat/presentation/providers/chat_providers.dart';

class _FakeAiKeyRepository implements AiKeyRepository {
  String? _key;

  @override
  Future<String?> readApiKey() async => _key;

  @override
  Future<void> saveApiKey(String key) async => _key = key;

  @override
  Future<void> clearApiKey() async => _key = null;
}

Widget _buildSettingsPage(_FakeAiKeyRepository repository) {
  return ProviderScope(
    overrides: [aiKeyRepositoryProvider.overrideWithValue(repository)],
    child: const MaterialApp(home: AiSettingsPage()),
  );
}

void main() {
  testWidgets('menampilkan status "Belum diatur" saat belum ada API key', (
    tester,
  ) async {
    await tester.pumpWidget(_buildSettingsPage(_FakeAiKeyRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan AI'), findsOneWidget);
    expect(find.text('Status API Key'), findsOneWidget);
    expect(find.text('Belum diatur'), findsOneWidget);
  });

  testWidgets('menampilkan pesan saat API key kosong', (tester) async {
    await tester.pumpWidget(_buildSettingsPage(_FakeAiKeyRepository()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan API Key'));
    await tester.pumpAndSettle();

    expect(find.text('API key tidak boleh kosong.'), findsOneWidget);
  });

  testWidgets('menampilkan pesan saat API key terlalu pendek', (tester) async {
    await tester.pumpWidget(_buildSettingsPage(_FakeAiKeyRepository()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'pendek');
    await tester.tap(find.text('Simpan API Key'));
    await tester.pumpAndSettle();

    expect(find.text('API key terlihat terlalu pendek.'), findsOneWidget);
  });

  testWidgets('menyimpan API key valid dan menampilkan status tersamarkan', (
    tester,
  ) async {
    final repository = _FakeAiKeyRepository();
    await tester.pumpWidget(_buildSettingsPage(repository));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'AIzaSyAb8RN6IUHrfwYRMwPy6LO_4DY3VU9i',
    );
    await tester.tap(find.text('Simpan API Key'));
    await tester.pumpAndSettle();

    expect(find.text('API key berhasil disimpan.'), findsOneWidget);
    expect(find.text('••••••VU9i'), findsOneWidget);
    expect(
      await repository.readApiKey(),
      'AIzaSyAb8RN6IUHrfwYRMwPy6LO_4DY3VU9i',
    );
  });
}
