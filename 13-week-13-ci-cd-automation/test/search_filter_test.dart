import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/domain/usecases/search_announcements.dart';

void main() {
  final items = [
    Announcement(
      id: 1,
      title: 'Jadwal Kuliah Berubah',
      publishedAt: DateTime(2026, 12, 1),
    ),
    Announcement(
      id: 2,
      title: 'Pendaftaran KRS',
      publishedAt: DateTime(2026, 12, 2),
    ),
    Announcement(
      id: 3,
      title: 'Jadwal Ujian Akhir',
      publishedAt: DateTime(2026, 12, 3),
    ),
  ];
  const search = SearchAnnouncements();

  group('SearchAnnouncements', () {
    test('mengembalikan semua item saat query kosong', () {
      expect(search(items, ''), hasLength(3));
      expect(search(items, '   '), hasLength(3));
    });

    test('mencari judul tanpa membedakan huruf besar/kecil', () {
      final result = search(items, 'jadwal');
      expect(result, hasLength(2));
      expect(
        result.map((e) => e.title),
        containsAll(['Jadwal Kuliah Berubah', 'Jadwal Ujian Akhir']),
      );
    });

    test('mengabaikan spasi di awal dan akhir query', () {
      final result = search(items, '  krs  ');
      expect(result, hasLength(1));
      expect(result.single.title, 'Pendaftaran KRS');
    });

    test('mengembalikan daftar kosong jika query tidak cocok', () {
      expect(search(items, 'zzz-tidak-ada'), isEmpty);
    });
  });
}
