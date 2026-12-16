# Week 12 - Pengujian dan Jaminan Kualitas

<p align="left">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Riverpod-2E7D32?style=for-the-badge" alt="Riverpod">
  <img src="https://img.shields.io/badge/Clean%20Architecture-1565C0?style=for-the-badge" alt="Clean Architecture">
  <img src="https://img.shields.io/badge/Testing-6A1B9A?style=for-the-badge" alt="Testing">
  <img src="https://img.shields.io/badge/Status-Done-green?style=for-the-badge" alt="Status">
</p>

> Dokumentasi praktikum Pemrograman Mobile — Minggu 12 (Pengujian dan Jaminan Kualitas)

| Informasi | Detail |
| --- | --- |
| **Nama** | Risky Adi Prasetya |
| **NIM** | 244107020153 |
| **Program Studi** | Teknik Informatika |
| **Kelas** | TI-3E |
| **Project** | `campus_notify` (lanjutan Minggu 11) |

## Daftar Isi

- [Tujuan Pembelajaran](#tujuan-pembelajaran)
- [Tech Stack](#tech-stack)
- [Strategi Pengujian](#strategi-pengujian)
- [Skenario Pengujian](#skenario-pengujian)
- [Fake Repository](#fake-repository)
- [Implementasi](#implementasi)
- [Pemeriksaan Mesin](#pemeriksaan-mesin)
- [Cakupan Kode (Coverage)](#cakupan-kode-coverage)
- [Cara Menjalankan](#cara-menjalankan)
- [Hasil dan Bukti](#hasil-dan-bukti)
- [Kendala dan Solusi](#kendala-dan-solusi)
- [Temuan yang Belum Terselesaikan](#temuan-yang-belum-terselesaikan)
- [Checklist Verifikasi Mandiri](#checklist-verifikasi-mandiri)
- [Refleksi](#refleksi)

---

## Tujuan Pembelajaran

Setelah menyelesaikan codelab ini, mahasiswa mampu:

- menentukan bagian aplikasi yang perlu diuji dengan pengujian unit, widget, atau integrasi;
- menulis pengujian unit untuk logika dan kasus tepi;
- menguji tampilan serta interaksi widget Flutter;
- memisahkan dependensi agar kode mudah diuji, termasuk dengan fake repository;
- menjalankan pengujian integrasi dan menggunakan cakupan kode sebagai bahan evaluasi.

## Tech Stack

| Komponen | Detail |
| --- | --- |
| Framework | Flutter 3.x & Dart 3.x |
| State management | flutter_riverpod |
| Routing | go_router |
| HTTP client | dio, http |
| Penyimpanan token | flutter_secure_storage |
| Auth | Mock auth provider dengan JWT simulasi |
| Push notification | firebase_core, firebase_messaging |
| Foreground notification | flutter_local_notifications |
| UI | material_ui |
| AI Provider | Google Gemini API (gemini-1.5-flash) |
| **Unit & widget test** | **flutter_test (bawaan SDK Flutter)** |
| **Integration test** | **integration_test (SDK Flutter)** |
| **Coverage** | **`flutter test --coverage` → `coverage/lcov.info`** |
| Version Control | Git & GitHub |
| IDE | VS Code |
| Device | Smartphone/emulator Android (untuk integration test) |

## Strategi Pengujian

Proyek `campus_notify` diuji pada tiga level dengan pembagian tanggung jawab yang jelas:

| Level | Jumlah Test | File | Fokus | Status |
| --- | --- | --- | --- | --- |
| Unit test | 32 | 9 file | Use case, logika domain, parsing route, cache repository | ✅ Lulus |
| Widget test | 12 | 4 file | Tampilan & interaksi halaman (login, home, chat, AI settings) | ✅ Lulus |
| Integration test | 1 skenario | `integration_test/app_test.dart` | Alur utama end-to-end: login → home → cari → chat | ⏳ Ditulis, belum dijalankan (tidak ada device) |
| **Total** | **44 test** | **12 file `test/` + 1 integration test** | | **44 passed** |

Prinsip pemilihan level pengujian:

- **Domain/use case** (aturan bisnis murni Dart) → unit test, cepat, tanpa Flutter.
- **Repository dengan dependensi eksternal** (network, secure storage) → unit test dengan fake/dependency injection.
- **Halaman yang punya state & interaksi user** → widget test dengan `ProviderScope` override fake.
- **Keterhubungan antar halaman + routing + state asli** → integration test di device.

## Skenario Pengujian

Daftar lengkap 39+ skenario ada di [`docs/testing-report.md`](docs/testing-report.md). Ringkasan per fitur:

### 1. Autentikasi (`test/login_test.dart`, `test/widget_test.dart`)

| Skenario | Jenis Kasus | Hasil |
| --- | --- | --- |
| Login sukses: email di-trim lalu diteruskan ke repository | Sukses | Lulus |
| Login dengan email tanpa `@` ditolak tanpa memanggil repository | Input tidak valid | Lulus |
| Login dengan password < 6 karakter ditolak | Input tidak valid | Lulus |
| Pengguna belum login diarahkan ke halaman login | Widget / alur | Lulus |
| Form login menampilkan `"Masukkan email yang valid"` | Widget / input tidak valid | Lulus |

### 2. Pengumuman (`test/get_annoucements_test.dart`, `test/search_filter_test.dart`, `test/search_empty_state_test.dart`, `test/announcement_repository_cache_test.dart`)

| Skenario | Jenis Kasus | Hasil |
| --- | --- | --- |
| `GetAnnouncements` meneruskan daftar dari repository | Sukses | Lulus |
| `GetAnnouncements` meneruskan `NetworkFailure` tanpa melempar exception | Kegagalan | Lulus |
| Pencarian tidak membedakan huruf besar/kecil | Sukses | Lulus |
| Pencarian mengabaikan spasi awal/akhir query | Kasus tepi | Lulus |
| Query kosong mengembalikan semua item | Kasus tepi | Lulus |
| Query tidak cocok mengembalikan daftar kosong | Kasus tepi | Lulus |
| Home menampilkan empty state saat hasil pencarian tidak cocok | Widget | Lulus |
| Repository tanpa `fetchJson` mengembalikan data mock | Sukses | Lulus |
| Cache-hit tidak memanggil `fetchJson` ulang (< TTL 5 menit) | Sukses / cache | Lulus |
| `fetchJson` error mengembalikan failure | Kegagalan | Lulus |
| Instance baru tanpa cache yang gagal mengembalikan failure | Kegagalan | Lulus |

### 3. Chat Asisten AI (`test/ask_campus_assistant_test.dart`, `test/mask_api_key_test.dart`, `test/chat_page_widget_test.dart`)

| Skenario | Jenis Kasus | Hasil |
| --- | --- | --- |
| Mengembalikan jawaban AI jika berhasil | Sukses | Lulus |
| Memakai fallback offline jika AI melempar exception | Kegagalan | Lulus |
| Memakai fallback jika reply AI kosong | Kasus tepi | Lulus |
| Pertanyaan kosong ditolak tanpa memanggil AI | Input tidak valid | Lulus |
| Fallback mencocokkan kata kunci di judul/body pengumuman | Sukses | Lulus |
| Fallback menampilkan daftar pengumuman jika query tidak cocok | Kasus tepi | Lulus |
| `maskApiKey` → `"Belum diatur"` untuk null/kosong, `"••••"` untuk ≤ 4 karakter, 4 karakter terakhir untuk key panjang | Kasus tepi | Lulus |
| Chat menampilkan empty state awal | Widget | Lulus |
| Chat mengirim pertanyaan dan menampilkan jawaban AI | Widget / interaksi | Lulus |
| Chat menampilkan jawaban fallback + ikon offline saat AI error | Widget / kegagalan | Lulus |
| Chat tidak mengirim pertanyaan kosong | Widget / input tidak valid | Lulus |
| Tombol hapus riwayat mengosongkan chat | Widget / interaksi | Lulus |

### 4. Pengaturan API Key AI (`test/save_ai_api_key_test.dart`, `test/ai_settings_page_widget_test.dart`)

| Skenario | Jenis Kasus | Hasil |
| --- | --- | --- |
| `SaveAiApiKey` menerima key valid (≥ 20 karakter) | Sukses | Lulus |
| Menolak key kosong | Input tidak valid | Lulus |
| Menolak key terlalu pendek (< 20 karakter) | Input tidak valid | Lulus |
| Melakukan trim sebelum validasi | Kasus tepi | Lulus |
| AI Settings menampilkan status `"Belum diatur"` | Widget | Lulus |
| Menampilkan pesan saat API key kosong | Widget / input tidak valid | Lulus |
| Menampilkan pesan saat API key terlalu pendek | Widget / input tidak valid | Lulus |
| Menyimpan key valid & menampilkan status tersamarkan `••••••cdef` | Widget / interaksi | Lulus |

### 5. Push Notification (`test/auth_push_test.dart`)

| Skenario | Jenis Kasus | Hasil |
| --- | --- | --- |
| `routeFromMessage` menangani route kosong dan tanpa slash | Unit | Lulus |
| Payload membawa id pengumuman | Unit | Lulus |
| Refresh gagal → sesi dibersihkan (paksa login ulang) | Kegagalan | Lulus |

### 6. Integration Test (`integration_test/app_test.dart`)

Satu skenario alur utama:

1. Halaman login tampil untuk pengguna yang belum login.
2. Login dengan email & password valid (mock auth).
3. Home page menampilkan daftar pengumuman.
4. Cari pengumuman dengan kata kunci `jadwal` → hanya item cocok yang tampil.
5. Buka halaman chat asisten.
6. Kirim pertanyaan `jadwal kuliah` → balasan AI/fallback muncul.

> Status: **ditulis, belum dijalankan** karena `flutter devices` hanya mendeteksi Windows, Chrome, dan Edge (tidak ada emulator/perangkat Android yang terhubung). Lihat [Kendala dan Solusi](#kendala-dan-solusi).

## Fake Repository

Semua dependensi eksternal diganti fake agar test cepat, deterministik, dan bisa menguji jalur error yang sulit dipicu dengan layanan asli (network, secure storage, plugin platform channel):

| Kontrak | Fake | Dipakai di | Tujuan |
| --- | --- | --- | --- |
| `AnnouncementRepository` | `FakeAnnouncementRepository` / `_FakeAnnouncementRepository` | `get_annoucements_test.dart`, `ask_campus_assistant_test.dart`, `chat_page_widget_test.dart`, `search_empty_state_test.dart` | Mengontrol daftar pengumuman & kondisi failure tanpa network |
| `AuthRepository` | `FakeAuthRepository` | `login_test.dart` | Memeriksa pemanggilan repository & mencatat email/password yang diterima |
| `AiChatRepository` | `FakeAiChatRepository` / `_FakeAiChatRepository` | `ask_campus_assistant_test.dart`, `chat_page_widget_test.dart` | Simulasi sukses, reply kosong, dan exception |
| `AiKeyRepository` | `FakeAiKeyRepository` / `_FakeAiKeyRepository` | `save_ai_api_key_test.dart`, `ai_settings_page_widget_test.dart` | Menyimpan key di memori tanpa `flutter_secure_storage`/platform channel |
| `TokenStore` | `_FakeTokenStore` | `widget_test.dart` | Simulasi status belum login tanpa secure storage |

Pada repository cache (`announcement_repository_cache_test.dart`), alih-alih memakai HTTP client asli, `AnnouncementRepositoryImpl` diberi callback `fetchJson` palsu sehingga jumlah pemanggilan dan skenario error bisa dikontrol langsung dari test.

## Implementasi

### Struktur File Pengujian

```text
12-week-12-testing-quality-assurance/
├── lib/
│   └── ... (kode aplikasi dari Week 11, tanpa perubahan perilaku)
├── test/
│   ├── ai_settings_page_widget_test.dart          ← baru (4 widget test)
│   ├── announcement_repository_cache_test.dart    ← baru (4 unit test cache)
│   ├── ask_campus_assistant_test.dart             ← baru (6 unit test)
│   ├── auth_push_test.dart                        ← existing (4)
│   ├── chat_page_widget_test.dart                 ← baru (5 widget test)
│   ├── get_annoucements_test.dart                 ← existing (2)
│   ├── login_test.dart                            ← existing (3)
│   ├── mask_api_key_test.dart                     ← baru (5 unit test)
│   ├── save_ai_api_key_test.dart                  ← baru (4 unit test)
│   ├── search_empty_state_test.dart               ← existing (1)
│   ├── search_filter_test.dart                    ← existing (4)
│   └── widget_test.dart                           ← existing (2)
├── integration_test/
│   └── app_test.dart                              ← baru (1 skenario alur utama)
├── docs/
│   ├── ai-integration-log.md                      ← dari Week 10
│   ├── performance-report.md                      ← dari Week 11
│   └── testing-report.md                          ← baru (laporan lengkap)
├── screenshots/
└── README.md
```

### Perubahan Konfigurasi

- `pubspec.yaml`: menambahkan dev dependency `integration_test` dari SDK Flutter:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
```

Tidak ada perubahan pada kode fitur (`lib/`) di minggu ini — fokus pada penambahan dan perapian test.

## Pemeriksaan Mesin

Dijalankan dari folder `12-week-12-testing-quality-assurance`:

```bash
flutter pub get
flutter analyze
flutter test --coverage
```

Hasil:

| Perintah | Hasil |
| --- | --- |
| `dart format --output=none --set-exit-if-changed test integration_test` | Tidak ada perubahan format pada file test (6 file sudah diformat) |
| `flutter analyze` | 4 info (style: `prefer_initializing_formals`, `unnecessary_underscores`) — tidak ada error/warning |
| `flutter test --coverage` | **All tests passed! 44 test** |
| Coverage (`coverage/lcov.info`) | **61.6%** (397 / 644 baris) |

## Cakupan Kode (Coverage)

Coverage dihitung dari `coverage/lcov.info` yang dihasilkan `flutter test --coverage`:

```text
files=28  lines_found=644  lines_hit=397  coverage=61.6%
```

### File dengan Coverage Tinggi (Domain & Logika Inti)

| File | Hit / Found | % |
| --- | --- | --- |
| `lib/features/chat/domain/usecases/ask_campus_assistant.dart` | 36 / 36 | 100% |
| `lib/features/chat/domain/api_key_mask.dart` | 5 / 5 | 100% |
| `lib/features/chat/domain/usecases/save_ai_api_key.dart` | 6 / 6 | 100% |
| `lib/features/announcements/domain/usecases/search_announcements.dart` | 6 / 6 | 100% |
| `lib/features/announcements/domain/usecases/get_announcements.dart` | 3 / 3 | 100% |
| `lib/features/auth/domain/usecases/login.dart` | 5 / 5 | 100% |
| `lib/core/failures.dart`, `lib/core/format.dart` | 7 / 7 | 100% |
| `lib/features/chat/presentation/pages/chat_page.dart` | 87 / 89 | 97.8% |
| `lib/features/chat/presentation/pages/ai_settings_page.dart` | 47 / 50 | 94% |
| `lib/features/announcements/presentation/pages/home_page.dart` | 41 / 50 | 82% |
| `lib/features/announcements/data/repositories/announcement_repository_impl.dart` | 26 / 34 | 76.5% |
| `lib/features/auth/presentation/pages/login_page.dart` | 32 / 41 | 78% |
| `lib/routes.dart` | 4 / 5 | 80% |

### File dengan Coverage Rendah / 0%

| File | Hit / Found | % | Alasan |
| --- | --- | --- | --- |
| `lib/messaging/push_service.dart` | 0 / 65 | 0% | Bergantung plugin Firebase Messaging & local notifications |
| `lib/features/chat/data/repositories/gemini_chat_repository_impl.dart` | 0 / 47 | 0% | HTTP client ke endpoint Gemini eksternal (belum ada mock HTTP) |
| `lib/features/announcements/presentation/pages/announcement_page.dart` | 0 / 16 | 0% | Halaman detail belum diberi widget test |
| `lib/features/chat/data/sources/secure_ai_key_repository.dart` | 0 / 7 | 0% | Membungkus `flutter_secure_storage` (platform channel) |
| `lib/features/auth/data/repositories/auth_repository_impl.dart` | 1 / 12 | 8.3% | Mock auth dengan `Future.delayed`; jalur refresh belum diuji |
| `lib/features/auth/data/sources/token_store.dart` | 1 / 7 | 14.3% | Membungkus `flutter_secure_storage` |
| `lib/features/auth/presentation/providers/auth_providers.dart` | 4 / 27 | 14.8% | Sebagian besar jalur notifier belum diuji langsung |

Rincian lengkap per file ada di [`docs/testing-report.md`](docs/testing-report.md).

## Cara Menjalankan

```bash
# 1. Masuk ke folder project minggu 12
cd 12-week-12-testing-quality-assurance

# 2. Ambil dependency
flutter pub get

# 3. Analisis statis
flutter analyze

# 4. Jalankan unit + widget test dengan coverage
flutter test --coverage

# 5. (Opsional) Lihat laporan coverage HTML
# Linux/macOS: genhtml coverage/lcov.info -o coverage/html
# atau buka coverage/lcov.info langsung di VS Code (extension Coverage Gutters)

# 6. Integration test (butuh emulator/perangkat Android aktif)
flutter devices
flutter test integration_test/app_test.dart -d <device_id>
```

## Hasil dan Bukti

### Pemeriksaan Mesin

> Screenshot `flutter test --coverage` akan ditambahkan di `screenshots/flutter-test-coverage.png` (diambil oleh mahasiswa dari terminal).

**Output terminal `flutter analyze`:**

```text
Analyzing 12-week-12-testing-quality-assurance...

   info - Use an initializing formal to assign a parameter to a field. - lib\features\chat\data\repositories\gemini_chat_repository_impl.dart:16:9 - prefer_initializing_formals
   info - Unnecessary use of multiple underscores. - lib\main.dart:51:11 - unnecessary_underscores
   info - Unnecessary use of multiple underscores. - lib\main.dart:77:52 - unnecessary_underscores
   info - Unnecessary use of multiple underscores. - lib\main.dart:80:24 - unnecessary_underscores

4 issues found. (ran in 36.6s)
```

**Output terminal `flutter test --coverage`:**

```text
00:36 +43: loading ...
00:41 +44: All tests passed!
```

**Ringkasan coverage:**

```text
files=28 lines_found=644 lines_hit=397
coverage=61.6%
```

### Integration Test

File `integration_test/app_test.dart` sudah ditulis dan siap dijalankan begitu ada perangkat:

```bash
flutter test integration_test/app_test.dart -d <device_id>
```

Skenario di dalamnya mencakup login → home → cari pengumuman → buka chat → kirim pertanyaan. Screenshot hasil integration test (opsional) dapat disimpan di `screenshots/integration-test.png`.

## Kendala dan Solusi

1. **Integration test tidak bisa dijalankan karena tidak ada perangkat Android/emulator terhubung.**
   - `flutter devices` hanya menampilkan Windows (desktop), Chrome (web), dan Edge (web).
   - Solusi: integration test tetap ditulis sesuai jobsheet, dan dijalankan nanti saat emulator/perangkat tersedia dengan perintah `flutter test integration_test/app_test.dart -d <device_id>`. Keterbatasan ini dicatat jujur di README dan laporan pengujian.

2. **`dart format` dijalankan dari root repo sempat gagal menemukan file test.**
   - Solusi: selalu jalankan perintah dari folder `12-week-12-testing-quality-assurance` (atau sertakan path folder minggu).

3. **`pubspec.lock` dan folder `coverage/` tidak di-commit.**
   - Solusi: `coverage/` sudah ada di `.gitignore`; `pubspec.lock` mengikuti pola minggu-minggu sebelumnya (tidak di-commit untuk project aplikasi praktikum).

4. **Cache dengan TTL 5 menit tidak bisa menunggu expiry nyata di unit test.**
   - Solusi: test memverifikasi cache-hit (tidak memanggil `fetchJson` ulang) dan jalur failure; skenario expiry dicatat sebagai temuan yang perlu dependency injection jam (`DateTime Function() now`) agar deterministik.

## Temuan yang Belum Terselesaikan

1. **`gemini_chat_repository_impl.dart` (0%)** — perlu `MockClient`/fake HTTP client untuk memverifikasi parsing respons Gemini serta penanganan status 401/403/429/timeout.
2. **`secure_ai_key_repository.dart` & `token_store.dart` (0% / 14.3%)** — perlu mock method channel `flutter_secure_storage` atau pengujian integration.
3. **`push_service.dart` (0%)** — bergantung Firebase Messaging & local notifications; cocok diuji lewat integration/manual test dengan Firebase.
4. **`announcement_page.dart` (0%)** — halaman detail pengumuman belum punya widget test.
5. **Jalur refresh auth (`auth_repository_impl.dart`, 8.3%)** — belum diuji; `auth_providers.dart` juga baru sebagian kecil tercakup.
6. **Integration test belum dieksekusi** — menunggu perangkat/emulator Android.
7. **Expiry cache TTL 5 menit** — belum diuji deterministik karena belum ada injeksi jam.

## Checklist Verifikasi Mandiri

- [x] Unit test untuk logika dan kasus tepi fitur utama (login, get announcements, search, save/mask API key, ask assistant, cache repository).
- [x] Widget test untuk tampilan & interaksi fitur utama (login/redirect, search empty state, chat, AI settings) termasuk input tidak valid dan error.
- [x] Dependensi eksternal dipisahkan menggunakan fake repository.
- [x] Satu integration test alur utama ditulis di `integration_test/app_test.dart`.
- [x] `flutter analyze` bersih dari error/warning (4 info gaya kode).
- [x] `flutter test --coverage` hijau (44 test lulus) dengan coverage 61.6% tercatat.
- [x] Skenario, hasil test/analyze/coverage, dan temuan belum terselesaikan dicatat di README + `docs/testing-report.md`.
- [x] Refleksi 3 pertanyaan jobsheet dijawab.
- [ ] Integration test dieksekusi di perangkat/emulator (terkendala: tidak ada device terhubung).
- [ ] Screenshot `flutter test --coverage` di `screenshots/flutter-test-coverage.png` (menunggu screenshot dari mahasiswa).

## Refleksi

1. **Bug apa yang paling mungkin terlewat tanpa pengujian yang Anda tulis?**

   **Jawaban:** Bug yang paling mungkin terlewat adalah **regresi pada logika fallback offline dan validasi input API key**. Tanpa unit test `AskCampusAssistant`, perubahan kecil (misal: lupa menangani reply AI yang kosong/spasi, atau exception dari HTTP client) bisa membuat chat menampilkan bubble kosong atau crash, dan bug ini hanya muncul saat layanan AI sedang bermasalah — kondisi yang jarang terjadi saat demo manual. Hal yang sama berlaku untuk `SaveAiApiKey`: tanpa test, validasi panjang minimal 20 karakter dan trim bisa rusak tanpa disadari, sehingga API key tidak valid tersimpan atau key valid ditolak. Selain itu, **cache TTL di `AnnouncementRepositoryImpl`** rawan regresi (misal: lupa menyimpan timestamp atau salah kondisi cache-hit) yang dampaknya hanya terasa sebagai request berlebih, bukan error yang terlihat mata. Pengujian widget untuk chat dan AI settings juga menangkap bug UI seperti pesan error yang tidak muncul atau status key yang tidak tersamarkan.

2. **Bagian mana yang perlu fake, dan bagaimana fake itu membuat pengujian lebih konsisten?**

   **Jawaban:** Bagian yang perlu fake adalah semua **dependensi eksternal dan platform**: repository yang melakukan network/API call (`AnnouncementRepository`, `AiChatRepository`, `AuthRepository`), penyimpanan aman/plugin platform (`AiKeyRepository`, `TokenStore`), serta callback HTTP (`fetchJson` pada `AnnouncementRepositoryImpl`). Fake membuat pengujian konsisten karena: (a) **deterministik** — hasil selalu sama, tidak tergantung koneksi internet, rate limit Gemini, atau isi server; (b) **cepat** — tanpa `Future.delayed` 500ms atau round-trip network; (c) **bisa memicu jalur error** (exception, `NetworkFailure`, reply kosong, refresh gagal) yang sulit direproduksi dengan layanan asli; dan (d) **bisa memverifikasi interaksi** seperti jumlah pemanggilan `fetchJson` atau `askCalls` untuk memastikan cache benar-benar mencegah request ulang, serta argumen yang diteruskan (email yang sudah di-trim, key yang sudah di-trim).

3. **Apa perbedaan nilai yang diberikan pengujian widget dan pengujian integrasi pada fitur Anda?**

   **Jawaban:** **Widget test** memberi nilai pada verifikasi **satu halaman/komponen secara terisolasi**: apakah tampilan muncul (empty state, status key tersamarkan), apakah interaksi user bekerja (ketik lalu tekan kirim/delete), dan apakah state error ditampilkan (snackbar, ikon offline). Test ini cepat dan presisi untuk regresi UI, tetapi memakai override provider/fake sehingga tidak menguji keterhubungan antar halaman maupun implementasi provider asli. **Integration test** memberi nilai pada verifikasi **alur end-to-end yang nyata**: aplikasi dijalankan penuh (`app.main()`), melibatkan GoRouter, state provider asli, dan transisi antar halaman — dari halaman login (redirect karena belum login), login berhasil, tampil daftar pengumuman, filter pencarian, pindah ke chat, sampai mengirim pertanyaan dan menerima balasan. Integration test menangkap bug integrasi yang tidak terlihat di widget test (misal: route salah, provider tidak ter-override dengan benar, atau state tidak terbawa antar halaman), tetapi lebih lambat dan butuh device/emulator sehingga jumlahnya cukup satu skenario utama.
