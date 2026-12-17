import '../../../../core/failures.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';
import '../models/announcement_model.dart';

class AnnouncementRepositoryImpl implements AnnouncementRepository {
  AnnouncementRepositoryImpl({this.fetchJson});

  final Future<List<Map<String, Object?>>> Function()? fetchJson;

  /// Cache in-memory untuk strategi stale-while-revalidate.
  /// Data disimpan sebagai hasil terakhir agar tidak fetch ulang terus-menerus.
  List<Announcement>? _cacheItems;
  DateTime? _cacheTime;
  static const _cacheTtl = Duration(minutes: 5);

  bool get _hasFreshCache {
    if (_cacheItems == null || _cacheTime == null) return false;
    return DateTime.now().difference(_cacheTime!) < _cacheTtl;
  }

  @override
  Future<({List<Announcement> items, Failure? failure})>
  fetchAnnouncements() async {
    // 1. Cache-first: jika cache masih segar, langsung kembalikan tanpa fetch.
    if (_hasFreshCache) {
      return (items: _cacheItems!, failure: null);
    }

    try {
      if (fetchJson != null) {
        final rows = await fetchJson!();
        final items = rows
            .map((row) => AnnouncementModel.fromJson(row).toEntity())
            .toList();
        _saveCache(items);
        return (items: items, failure: null);
      }

      await Future.delayed(const Duration(milliseconds: 300));
      final mockData = [
        Announcement(
          id: 1,
          title: 'Jadwal kuliah berubah',
          body: 'Kelas Mobile pindah ke Ruang A2 pukul 13.00.',
          publishedAt: DateTime.now(),
        ),
        Announcement(
          id: 2,
          title: 'Pendaftaran KRS semester genap',
          body: 'Pendaftaran KRS dibuka sampai 15 Januari 2027.',
          publishedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        Announcement(
          id: 3,
          title: 'Libur semester',
          body: 'Libur semester dimulai 20 Desember 2026.',
          publishedAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ];
      _saveCache(mockData);
      return (items: mockData, failure: null);
    } catch (error) {
      // Fallback ke cache lama jika fetch gagal (stale data lebih baik daripada error).
      if (_cacheItems != null) {
        return (items: _cacheItems!, failure: null);
      }
      return (
        items: const <Announcement>[],
        failure: NetworkFailure('Gagal memuat pengumuman: $error'),
      );
    }
  }

  void _saveCache(List<Announcement> items) {
    _cacheItems = items;
    _cacheTime = DateTime.now();
  }

  @override
  Future<({Announcement? item, Failure? failure})> fetchAnnouncementById(
    String id,
  ) async {
    try {
      await Future.delayed(const Duration(milliseconds: 200));
      final item = Announcement(
        id: int.tryParse(id) ?? 0,
        title: 'Pengumuman #$id',
        body: 'Jadwal kuliah Mobile berubah. Kelas dipindahkan ke Ruang A2 pukul 13.00.',
        publishedAt: DateTime.now(),
      );
      return (item: item, failure: null);
    } catch (error) {
      return (
        item: null,
        failure: NetworkFailure('Gagal mengambil detail pengumuman: $error'),
      );
    }
  }
}
