# Week 09 - AI-Assisted Development / Vibe Coding

<p align="left">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Riverpod-2E7D32?style=for-the-badge" alt="Riverpod">
  <img src="https://img.shields.io/badge/Clean%20Architecture-1565C0?style=for-the-badge" alt="Clean Architecture">
  <img src="https://img.shields.io/badge/Status-On%20Progress-yellow?style=for-the-badge" alt="Status">
</p>

> Dokumentasi praktikum Pemrograman Mobile — Minggu 9 (AI-Assisted Development / Vibe Coding)

| Informasi | Detail |
| --- | --- |
| **Nama** | Risky Adi Prasetya |
| **NIM** | 244107020153 |
| **Program Studi** | Teknik Informatika |
| **Kelas** | TI-3E |
| **Project** | `campus_notify` (lanjutan Minggu 8) |

## Daftar Isi

- [Tujuan Pembelajaran](#tujuan-pembelajaran)
- [Tech Stack](#tech-stack)
- [Fitur yang Ditambahkan](#fitur-yang-ditambahkan)
- [Struktur Project](#struktur-project)
- [Praktikum 1 — Generate Satu Fitur Kecil](#praktikum-1--generate-satu-fitur-kecil)
- [Praktikum 2 — Verifikasi 6 Langkah](#praktikum-2--verifikasi-6-langkah)
- [Praktikum 3 — Debug dengan Test Merah dan Refactor](#praktikum-3--debug-dengan-test-merah-dan-refactor)
- [AI Prompt Challenge dan Tabel Terima/Tolak](#ai-prompt-challenge-dan-tabel-terimatolak)
- [Pemeriksaan Mesin](#pemeriksaan-mesin)
- [Cara Menjalankan](#cara-menjalankan)
- [Hasil dan Bukti](#hasil-dan-bukti)
- [Kendala dan Solusi](#kendala-dan-solusi)
- [Checklist Verifikasi Mandiri](#checklist-verifikasi-mandiri)
- [Refleksi](#refleksi)

---

## Tujuan Pembelajaran

Setelah menyelesaikan codelab ini, mahasiswa mampu:

- menjelaskan workflow AI-assisted development (prompt, generate, verify, test, refactor, explain);
- menulis prompt dan konteks yang efektif untuk fitur Flutter kecil;
- mengenali halusinasi dan keterbatasan AI pada kode Flutter;
- melakukan debugging dan refactoring kode hasil AI ke Clean Architecture;
- menguji kode hasil AI dengan `flutter analyze` dan test;
- mendokumentasikan prompt, hasil AI, keputusan terima/tolak, dan bukti uji di `docs/ai-log.md`.

## Tech Stack

| Komponen | Detail |
| --- | --- |
| Framework | Flutter 3.x & Dart 3.x |
| State management | flutter_riverpod |
| Routing | go_router |
| HTTP client | dio |
| Penyimpanan token | flutter_secure_storage |
| Auth | Mock auth provider dengan JWT simulasi |
| Push notification | firebase_core, firebase_messaging |
| Foreground notification | flutter_local_notifications |
| UI | material_ui |
| AI assistant | AI coding assistant sebagai generator + reviewer awal |
| Version Control | Git & GitHub |
| IDE | VS Code |
| Device | Smartphone/emulator Android |

## Fitur yang Ditambahkan

Satu fitur kecil berbasis AI: **pencarian judul pengumuman** di halaman Home.

- Pencarian dilakukan di use case domain murni `SearchAnnouncements`.
- Case-insensitive dan mengabaikan spasi di awal/akhir query.
- Query kosong/spasi saja menampilkan semua pengumuman.
- Empty state berbeda untuk query kosong (`Belum ada pengumuman.`) dan query
  yang tidak cocok (`Tidak ada pengumuman yang cocok dengan "<query>".`).
- Data mock diperluas menjadi 3 pengumuman agar uji manual bermakna:
  `Jadwal kuliah berubah`, `Pendaftaran KRS semester genap`, `Libur semester`.

## Struktur Project

```text
09-week-9-ai-assisted-development/
├── README.md
├── docs/
│   └── ai-log.md
├── screenshots/
├── lib/
│   ├── core/
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   ├── announcements/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   │   └── usecases/
│   │   │   │       ├── get_announcements.dart
│   │   │   │       └── search_announcements.dart
│   │   │   └── presentation/
│   │   │       ├── pages/home_page.dart
│   │   │       └── providers/announcement_providers.dart
│   │   └── messaging/
│   ├── main.dart
│   └── routes.dart
├── test/
│   ├── search_filter_test.dart
│   ├── search_empty_state_test.dart
│   └── ...
└── pubspec.yaml
```

## Praktikum 1 — Generate Satu Fitur Kecil

Prompt 5 slot lengkap, konteks, dan output awal AI tersimpan di
[`docs/ai-log.md`](docs/ai-log.md). Ringkasan prompt:

- **Peran:** senior Flutter developer.
- **Konteks:** `campus_notify` feature-first Clean Architecture, Riverpod,
  entity `Announcement`, use case `GetAnnouncements`, `HomePage`.
- **Tugas:** pencarian judul pengumuman case-insensitive + trim + empty state.
- **Batas:** aturan filter di domain, tanpa import Flutter di domain, widget
  tidak memanggil repository langsung.
- **Output:** use case, provider, perubahan halaman, 3 test search + 1 widget
  test empty state.

Keputusan file:

| File | Keputusan |
| --- | --- |
| `lib/features/announcements/domain/usecases/search_announcements.dart` | Terima + perbaiki bug case-sensitive |
| `lib/features/announcements/presentation/providers/announcement_providers.dart` | Terima + refactor state query ke `NotifierProvider` |
| `lib/features/announcements/presentation/pages/home_page.dart` | Terima, widget hanya memanggil provider |
| `lib/features/announcements/data/repositories/announcement_repository_impl.dart` | Tambah data mock untuk uji manual |
| `test/search_filter_test.dart` | Terima, 4 unit test |
| `test/search_empty_state_test.dart` | Terima, 1 widget test empty state |

## Praktikum 2 — Verifikasi 6 Langkah

| Langkah | Hasil |
| --- | --- |
| Baca tiap baris | Semua dipahami, tidak ada method fiktif |
| Cek import domain | Grep `flutter/material_ui/data/presentation` di domain = 0 hasil |
| Cek API | `contains`, `trim`, `toLowerCase`, `NotifierProvider`, `FutureProvider` valid |
| `flutter analyze` | `No issues found!` |
| Test search | 4 unit test + 1 widget test lulus |
| Uji manual | Query kosong, cocok (`jadwal`), tak cocok (`test`) pada aplikasi berjalan | Sesuai — bukti di `screenshots/search-match.jpeg` dan `screenshots/search-empty.jpeg` |

**Bukti bug AI:** output awal memakai `item.title.contains(trimmed)`
(case-sensitive) sehingga test `'jadwal'` dan `'  krs  '` gagal
(`Expected length <2>, Actual []` dan `Expected length <1>, Actual []`).
Perbaikannya memakai `query.trim().toLowerCase()` dan
`item.title.toLowerCase().contains(normalized)`. Detail test merah dan
perbaikan ada di [`docs/ai-log.md`](docs/ai-log.md) bagian 4.

## Praktikum 3 — Debug dengan Test Merah dan Refactor

Alur setelah refactor:

```text
HomePage (TextField + empty state)
  -> announcementSearchQueryProvider (Notifier<String>)
  -> filteredAnnouncementsProvider
  -> SearchAnnouncements (domain, aturan filter murni)
  -> announcementsProvider -> GetAnnouncements -> repository
```

Implementasi use case domain:

```dart
class SearchAnnouncements {
  const SearchAnnouncements();

  List<Announcement> call(List<Announcement> items, String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return items;
    return items
        .where((item) => item.title.toLowerCase().contains(normalized))
        .toList();
  }
}
```

Provider Riverpod yang ditambahkan:

```dart
final searchAnnouncementsProvider = Provider<SearchAnnouncements>((ref) {
  return const SearchAnnouncements();
});

final announcementSearchQueryProvider =
    NotifierProvider<AnnouncementSearchQueryNotifier, String>(
      AnnouncementSearchQueryNotifier.new,
    );

final filteredAnnouncementsProvider = FutureProvider<List<Announcement>>((
  ref,
) async {
  final items = await ref.watch(announcementsProvider.future);
  final query = ref.watch(announcementSearchQueryProvider);
  return ref.watch(searchAnnouncementsProvider)(items, query);
});
```

## AI Prompt Challenge dan Tabel Terima/Tolak

Prompt review yang dipakai:

```text
Review kode search Flutter ini sebagai senior dev.
Konteks: feature-first (presentation->domain<-data),
Riverpod, mock repository.
Fokus: kebenaran, arsitektur, test. Abaikan style.
Beri 3 temuan + level blocker/saran + alasan.
```

| Temuan / saran AI | Keputusan | Alasan teknis | Bukti |
| --- | --- | --- | --- |
| `SearchAnnouncements` di domain | Terima | Aturan filter murni, mudah diuji | Grep domain 0 hasil, 4 test lulus |
| Case-insensitive + trim | Terima + perbaiki | Output awal case-sensitive, test merah membuktikan | Test merah → hijau di `ai-log.md` |
| Empty state dengan query | Terima | UX jelas saat hasil kosong | Widget test empty state lulus |
| Filter `.where` di `HomePage` | Tolak | Melanggar pemisahan layer dan sulit diuji | Aturan tetap di use case |
| Debounce 300 ms | Tolak | Data in-memory 3 item, filter sinkron; over-engineering | `SearchAnnouncements.call` sinkron |
| `StateNotifierProvider` | Tolak | Deprecated di Riverpod 3; project memakai `NotifierProvider` | `pubspec.lock` Riverpod 3.4.3 |

## Pemeriksaan Mesin

Dijalankan dari folder `09-week-9-ai-assisted-development`:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Hasil:

| Perintah | Hasil |
| --- | --- |
| `dart format --output=none --set-exit-if-changed .` | `Formatted 28 files (0 changed)`, exit 0 |
| `flutter analyze` | `No issues found!` |
| `flutter test` | `All tests passed!` (16 test) |
| `flutter test test/search_filter_test.dart` | 4 test lulus |
| `flutter test test/search_empty_state_test.dart` | 1 test lulus |

## Cara Menjalankan

```bash
# 1. Masuk ke folder project minggu 9
cd 09-week-9-ai-assisted-development

# 2. Ambil dependency
flutter pub get

# 3. Jalankan aplikasi pada perangkat/emulator Android
flutter run
```

Menjalankan pemeriksaan:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Uji manual pencarian di halaman Home (setelah login):

1. Query kosong → ketiga pengumuman tampil.
2. Ketik `jadwal` → tampil `Jadwal kuliah berubah`.
3. Ketik `test` → tampil empty state
   `Tidak ada pengumuman yang cocok dengan "test".`

## Hasil dan Bukti

### Pemeriksaan Mesin

<p align="center">
  <img src="screenshots/flutter-analyze.png" width="80%" alt="Hasil flutter analyze dan flutter test">
  <br>
  <i>Hasil <code>flutter analyze</code> (No issues found) dan <code>flutter test</code> (16 test lulus).</i>
</p>

### Pencarian Cocok

<p align="center">
  <img src="screenshots/search-match.jpeg" width="45%" alt="Pencarian judul pengumuman cocok">
  <br>
  <i>Query <code>jadwal</code> menampilkan pengumuman <code>Jadwal kuliah berubah</code>.</i>
</p>

### Empty State Pencarian

<p align="center">
  <img src="screenshots/search-empty.jpeg" width="45%" alt="Empty state pencarian tidak cocok">
  <br>
  <i>Query <code>test</code> menampilkan <code>Tidak ada pengumuman yang cocok dengan "test".</code></i>
</p>

## Kendala dan Solusi

1. **Output awal AI case-sensitive.** Pencarian `'jadwal'` tidak menemukan
   `'Jadwal kuliah berubah'`.
   - Solusi: normalisasi query dan judul dengan `toLowerCase()`, diuji dengan
     test merah lalu hijau.
2. **Analyzer Flutter 3.50 menandai `package:flutter/material.dart` sebagai
   deprecated.** File baru memakai `package:material_ui/material_ui.dart`
   mengikuti project Minggu 8.
3. **`StateNotifierProvider` sudah deprecated di Riverpod 3.**
   - Solusi: memakai `NotifierProvider` untuk state query pencarian.

## Checklist Verifikasi Mandiri

- [x] Prompt 5 slot + konteks di `docs/ai-log.md`.
- [x] `flutter analyze` bersih, `flutter test` hijau.
- [x] `dart format --set-exit-if-changed .` rapi.
- [x] 1 temuan AI dibuktikan benar lewat test (bug case-sensitive) lalu diperbaiki.
- [x] 1 temuan AI ditolak dengan alasan teknis tertulis.
- [x] Fitur search + empty state berjalan di domain use case murni.
- [x] README menjelaskan fitur, prompt, stack, cara jalan, dan hasil.
- [x] Screenshot `flutter-analyze.png`, `search-match.jpeg`, dan
      `search-empty.jpeg` tersedia.

## Refleksi

1. **Satu halusinasi AI apa yang Anda temukan dan bagaimana membuktikannya?**
   - **Jawaban:** AI yakin pencarian judul sudah benar, tetapi memakai
     `contains` yang case-sensitive. Dibuktikan dengan unit test `'jadwal'`
     dan `'  krs  '` yang gagal (`Expected length <2>, Actual []` dan
     `Expected length <1>, Actual []`), lalu diperbaiki dengan `toLowerCase()`
     pada query dan judul.

2. **Prompt mana yang paling membantu dan apa yang Anda ubah?**
   - **Jawaban:** Prompt 5 slot dengan batas arsitektur yang tegas ("filter di
     domain, widget tidak memanggil repository") paling membantu karena output
     langsung mengarah ke use case murni. Yang saya ubah: menambah syarat
     case-insensitive, trim, dan empty state agar hasilnya bisa diuji dengan
     test spesifik.

3. **Satu refactor apa yang Anda lakukan pada kode AI?**
   - **Jawaban:** Memindahkan aturan filter ke `SearchAnnouncements` di domain
     dan menyambungkannya lewat `filteredAnnouncementsProvider`, sehingga
     `HomePage` hanya menampilkan state dan tidak menjalankan `.where` sendiri.
     State query juga dipindah ke `NotifierProvider` agar sesuai Riverpod 3.

4. **Keputusan terima/tolak mana yang paling sulit?**
   - **Jawaban:** Menolak saran debounce 300 ms. Sekilas terlihat lebih
     "produksi", tetapi untuk daftar in-memory tiga item dan filter sinkron,
     debounce menambah state timer yang tidak perlu diuji. Saya menolaknya
     dengan alasan teknis dan mencatatnya di `docs/ai-log.md`; jika nanti data
     berasal dari API, debounce bisa ditambahkan sebagai kebutuhan terpisah.
