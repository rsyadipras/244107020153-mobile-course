import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:campus_notify/features/auth/domain/repositories/token_store.dart';
import 'package:campus_notify/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_notify/main.dart';

class _FakeTokenStore implements TokenStore {
  @override
  Future<void> clear() async {}

  @override
  Future<String?> readAccess() async => null;

  @override
  Future<String?> readRefresh() async => null;

  @override
  Future<void> save({required String access, required String refresh}) async {}
}

ProviderContainer _container() {
  return ProviderContainer(
    overrides: [tokenStoreProvider.overrideWithValue(_FakeTokenStore())],
  );
}

void main() {
  testWidgets('pengguna yang belum login diarahkan ke halaman login', (
    tester,
  ) async {
    final container = _container();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MyApp(container: container, enablePush: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Login Campus Notify'), findsOneWidget);
    expect(find.text('Masuk untuk melihat pengumuman kampus'), findsOneWidget);
  });

  testWidgets('form login menampilkan pesan saat email tidak valid', (
    tester,
  ) async {
    final container = _container();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MyApp(container: container, enablePush: false),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'bukan-email');
    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Masukkan email yang valid'), findsOneWidget);
  });
}
