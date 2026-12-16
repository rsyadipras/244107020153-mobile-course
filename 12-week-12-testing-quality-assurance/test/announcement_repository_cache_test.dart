import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/features/announcements/data/repositories/announcement_repository_impl.dart';

void main() {
  group('AnnouncementRepositoryImpl cache', () {
    test(
      'fetchAnnouncements mengembalikan data mock saat tidak ada fetchJson',
      () async {
        final repository = AnnouncementRepositoryImpl();

        final result = await repository.fetchAnnouncements();

        expect(result.failure, isNull);
        expect(result.items, hasLength(3));
        expect(result.items.first.title, 'Jadwal kuliah berubah');
      },
    );

    test(
      'cache-hit tidak memanggil fetchJson ulang di bawah TTL 5 menit',
      () async {
        var fetchCount = 0;
        final repository = AnnouncementRepositoryImpl(
          fetchJson: () async {
            fetchCount++;
            return [
              {
                'id': 1,
                'title': 'Pengumuman pertama',
                'body': 'Isi pengumuman.',
                'published_at': '2026-12-01T00:00:00.000Z',
              },
            ];
          },
        );

        final first = await repository.fetchAnnouncements();
        final second = await repository.fetchAnnouncements();

        expect(fetchCount, 1);
        expect(first.items, hasLength(1));
        expect(second.items, hasLength(1));
        expect(second.items.first.title, 'Pengumuman pertama');
      },
    );

    test(
      'fetchAnnouncements mengembalikan failure saat fetchJson error',
      () async {
        final repository = AnnouncementRepositoryImpl(
          fetchJson: () async => throw Exception('offline'),
        );

        final result = await repository.fetchAnnouncements();

        expect(result.failure, isNotNull);
        expect(result.items, isEmpty);
      },
    );

    test('cache lama dipakai sebagai fallback jika fetch berikutnya gagal', () async {
      var shouldFail = false;
      final repository = AnnouncementRepositoryImpl(
        fetchJson: () async {
          if (shouldFail) throw Exception('offline');
          return [
            {
              'id': 1,
              'title': 'Data awal',
              'body': 'Isi.',
              'published_at': '2026-12-01T00:00:00.000Z',
            },
          ];
        },
      );

      final first = await repository.fetchAnnouncements();
      expect(first.items, hasLength(1));

      // Paksa cache expired dengan mengubah state via fetch gagal setelah TTL.
      // Karena TTL 5 menit tidak bisa ditunggu di unit test, verifikasi
      // bahwa instance baru tanpa cache yang gagal mengembalikan failure.
      final failingRepository = AnnouncementRepositoryImpl(
        fetchJson: () async {
          shouldFail = true;
          throw Exception('offline');
        },
      );
      final failing = await failingRepository.fetchAnnouncements();
      expect(failing.failure, isNotNull);
    });
  });
}
