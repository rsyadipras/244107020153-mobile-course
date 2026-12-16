import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/domain/repositories/announcement_repository.dart';
import 'package:campus_notify/features/announcements/presentation/pages/home_page.dart';
import 'package:campus_notify/features/announcements/presentation/providers/announcement_providers.dart';

class _FakeAnnouncementRepository implements AnnouncementRepository {
  _FakeAnnouncementRepository(this.items);

  final List<Announcement> items;

  @override
  Future<({List<Announcement> items, Failure? failure})>
  fetchAnnouncements() async {
    return (items: items, failure: null);
  }

  @override
  Future<({Announcement? item, Failure? failure})> fetchAnnouncementById(
    String id,
  ) async {
    return (item: null, failure: null);
  }
}

void main() {
  testWidgets('menampilkan empty state saat query pencarian tidak cocok', (
    tester,
  ) async {
    final repository = _FakeAnnouncementRepository([
      Announcement(
        id: 1,
        title: 'Jadwal kuliah berubah',
        body: 'Kelas Mobile pindah ke Ruang A2.',
        publishedAt: DateTime(2026, 12, 1),
      ),
      Announcement(
        id: 2,
        title: 'Pendaftaran KRS',
        body: 'Pendaftaran KRS dibuka sampai 15 Januari 2027.',
        publishedAt: DateTime(2026, 12, 2),
      ),
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          announcementRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jadwal kuliah berubah'), findsOneWidget);
    expect(find.text('Pendaftaran KRS'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('search-announcement-field')),
      'zzz-tidak-ada',
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Tidak ada pengumuman yang cocok dengan "zzz-tidak-ada".'),
      findsOneWidget,
    );
    expect(find.text('Jadwal kuliah berubah'), findsNothing);
  });
}
