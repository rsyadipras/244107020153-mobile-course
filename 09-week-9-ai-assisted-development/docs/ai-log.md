# AI Log — Minggu 9 (AI-Assisted Development)

Dokumen ini mencatat prompt, konteks, output awal AI, keputusan terima/tolak,
bukti bug/halusinasi, dan hasil verifikasi untuk fitur **pencarian judul
pengumuman** pada project `campus_notify`.

## 1. Prompt 5 Slot

```text
Peran: senior Flutter developer
Konteks: project campus_notify (feature-first Clean Architecture:
  presentation -> domain <- data, Riverpod, mock repository).
  Entity Announcement { id, title, body, publishedAt }.
  Use case GetAnnouncements ada di
  lib/features/announcements/domain/usecases/get_announcements.dart.
  Halaman daftar ada di
  lib/features/announcements/presentation/pages/home_page.dart.
Tugas: tambah fitur pencarian judul pengumuman + empty state.
  Pencarian harus case-insensitive, mengabaikan spasi awal/akhir query,
  dan query kosong menampilkan semua pengumuman.
Batas: jangan ubah arsitektur feature-first; aturan filter harus di domain
  (use case murni Dart, tanpa import Flutter), bukan di widget;
  jangan panggil repository langsung dari widget; maksimal satu fitur kecil.
Output: use case SearchAnnouncements, provider Riverpod, perubahan HomePage,
  3 test case search + 1 widget test empty state, dan cara menjalankan test.
```

Konteks yang ditempel ke AI hanya potongan file kontrak/entity/use case di
atas. Tidak ada token, API key, password, atau isi `.env` yang disertakan.

## 2. Output Awal AI

AI mengusulkan:

1. `lib/features/announcements/domain/usecases/search_announcements.dart`
   berupa class murni `SearchAnnouncements` dengan method `call`.
2. `searchAnnouncementsProvider` dan state query di
   `announcement_providers.dart`.
3. `TextField` pencarian + teks empty state di `home_page.dart`.
4. `test/search_filter_test.dart` dan `test/search_empty_state_test.dart`.

Versi awal use case yang dihasilkan AI:

```dart
class SearchAnnouncements {
  const SearchAnnouncements();

  List<Announcement> call(List<Announcement> items, String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return items;
    return items.where((item) => item.title.contains(trimmed)).toList();
  }
}
```

## 3. Verifikasi 6 Langkah

| Langkah | Yang dilakukan | Hasil |
| --- | --- | --- |
| 1. Baca tiap baris | Membaca use case, provider, perubahan `HomePage`, dan kedua file test | Dipahami; tidak ada method fiktif |
| 2. Cek import domain | `Select-String` pada `domain/**/*.dart` untuk `flutter`, `material_ui`, `/data/`, `/presentation/` | 0 hasil — domain bebas Flutter/data |
| 3. Cek API | `contains`, `trim`, `toLowerCase`, `NotifierProvider`, `FutureProvider` dicek lewat autocomplete/analyzer | Semua API valid, analyzer bersih |
| 4. `flutter analyze` | Dijalankan dari `09-week-9-ai-assisted-development` | `No issues found!` |
| 5. Test sukses & gagal | 4 unit test search + 1 widget test empty state | Semua lulus (16 test total) |
| 6. Uji manual | Query kosong, cocok (`jadwal`), tak cocok (`test`) pada aplikasi berjalan | Sesuai — bukti `screenshots/search-match.jpeg` dan `screenshots/search-empty.jpeg` |

Perintah bukti:

```bash
cd 09-week-9-ai-assisted-development
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Hasil:

| Perintah | Hasil |
| --- | --- |
| `dart format --output=none --set-exit-if-changed .` | `Formatted 28 files (0 changed)`, exit 0 |
| `flutter analyze` | `No issues found!` |
| `flutter test` | `All tests passed!` (16 test, termasuk 4 unit test search dan 1 widget test empty state) |

Bukti grep dependency rule:

```powershell
Select-String -Path "lib\features\announcements\domain\**\*.dart" `
  -Pattern "flutter|material_ui|/data/|/presentation/"
# hasil: tidak ada match (0 hasil)
```

## 4. Bug/Halusinasi AI dan Cara Membuktikannya

**Bug:** output awal AI memakai `item.title.contains(trimmed)` yang
**case-sensitive**. Test untuk pencarian `'jadwal'` pada judul
`'Jadwal Kuliah Berubah'` gagal karena huruf besar/kecil tidak cocok.

Bukti test merah sebelum perbaikan:

```text
00:00 +0: SearchAnnouncements mengembalikan semua item saat query kosong
00:00 +1: SearchAnnouncements mencari judul tanpa membedakan huruf besar/kecil
00:00 +1 -1: SearchAnnouncements mencari judul tanpa membedakan huruf besar/kecil [E]
  Expected: an object with length of <2>
    Actual: []
     Which: has length of <0>
  test\search_filter_test.dart 33:7

00:00 +1 -2: SearchAnnouncements mengabaikan spasi di awal dan akhir query [E]
  Expected: an object with length of <1>
    Actual: []
     Which: has length of <0>
  test\search_filter_test.dart 42:7
```

Perbaikan kecil di use case domain:

```dart
final normalized = query.trim().toLowerCase();
if (normalized.isEmpty) return items;
return items
    .where((item) => item.title.toLowerCase().contains(normalized))
    .toList();
```

Setelah perbaikan, `flutter test test/search_filter_test.dart` lulus semua dan
`flutter analyze` tetap bersih. Akar masalah: AI menganggap judul sudah
lowercase, padahal data mock dan data nyata bisa memiliki huruf kapital.

## 5. Tabel Terima / Tolak Saran AI

| Saran / temuan AI | Keputusan | Alasan teknis | Bukti |
| --- | --- | --- | --- |
| Buat `SearchAnnouncements` sebagai use case murni di domain | Terima | Aturan pencarian mudah diuji tanpa widget/Flutter; menjaga dependency rule | `domain/usecases/search_announcements.dart`, grep domain 0 hasil, 4 unit test lulus |
| Filter case-insensitive dengan `toLowerCase()` + `trim()` | Terima + perbaiki bug | Output awal case-sensitive; test merah membuktikan bug | Test merah di bagian 4, test hijau setelah perbaikan |
| Empty state ketika query tidak cocok dan saat daftar kosong | Terima | UX menjelaskan kenapa daftar kosong dan menyebut query pengguna | `home_page.dart`, `test/search_empty_state_test.dart` |
| Pindahkan filter langsung ke `HomePage` dengan `.where` | Tolak | Melanggar pemisahan layer: aturan bisnis di UI sulit diuji dan mencampur tampilan dengan logika | Use case tetap di domain; widget hanya memanggil provider |
| Tambahkan debounce 300 ms pada `TextField` | Tolak | Daftar pengumuman masih in-memory (3 item mock) dan filter sinkron; debounce menambah kompleksitas tanpa manfaat terukur | `SearchAnnouncements.call` sinkron; tidak ada I/O per ketikan |
| Ganti `NotifierProvider` ke `StateNotifierProvider` | Tolak | `StateNotifierProvider` sudah deprecated di Riverpod 3; `NotifierProvider` adalah API yang dipakai project | `pubspec.lock` Riverpod 3.4.3, `flutter analyze` bersih |

## 6. Refactor ke Clean Architecture

Alur setelah refactor:

```text
HomePage (TextField + empty state)
  -> announcementSearchQueryProvider (Notifier<String>, state saja)
  -> filteredAnnouncementsProvider
  -> SearchAnnouncements (domain, aturan filter murni)
  -> announcementsProvider -> GetAnnouncements -> repository
```

- Widget tidak memanggil repository atau menjalankan `.where` sendiri.
- `SearchAnnouncements` hanya menerima `List<Announcement>` dan `String query`,
  tanpa import Flutter.
- File use case hanya ~12 baris, jauh di bawah batas 80 baris.
- Data mock ditambah menjadi 3 pengumuman (`Jadwal kuliah berubah`,
  `Pendaftaran KRS semester genap`, `Libur semester`) agar uji manual query
  cocok/tidak cocok bermakna.

## 7. Checklist Verifikasi AI

- [x] Prompt 5 slot + konteks terdokumentasi di dokumen ini.
- [x] `flutter analyze` bersih dan `flutter test` hijau.
- [x] Minimal 1 temuan AI terbukti benar lewat test merah lalu diperbaiki
      (bug case-sensitive).
- [x] Minimal 1 temuan AI ditolak dengan alasan teknis tertulis (filter di
      widget, debounce, `StateNotifierProvider`).
- [x] Keputusan tiap file: terima / terima + refactor / tolak + tulis manual.
- [x] Uji manual 3 query + screenshot (`flutter-analyze.png`, `search-match.jpeg`, `search-empty.jpeg`).
