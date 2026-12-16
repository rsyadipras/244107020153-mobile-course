# Laporan Pengujian & Jaminan Kualitas (Week 12)

**Project:** Campus Notify  
**Author:** Risky Adi Prasetya (244107020153)  
**Tanggal:** 17 Desember 2026

## 1. Ringkasan

Pengujian pada project `campus_notify` mencakup tiga level:

| Level | Jumlah Test | File | Status |
| --- | --- | --- | --- |
| Unit test | 32 | 9 file | Lulus semua |
| Widget test | 12 | 4 file (termasuk widget test dari minggu sebelumnya) | Lulus semua |
| Integration test | 1 skenario | `integration_test/app_test.dart` | Ditulis, belum dijalankan (tidak ada device terhubung) |
| **Total** | **44 test** | **13 file `test/` + 1 integration test** | **44 passed** |

Hasil `flutter test --coverage`:

- **44 test lulus**, 0 gagal
- **Coverage baris: 61.6%** (397 dari 644 baris)

## 2. Skenario yang Diuji

Minimal tiga skenario (termasuk kasus tepi dan kegagalan) untuk fitur utama:

| # | Skenario | Jenis | File Test | Hasil |
| --- | --- | --- | --- | --- |
| 1 | Login sukses: email di-trim lalu diteruskan ke repository | Unit | `test/login_test.dart` | Lulus |
| 2 | Login dengan email tanpa `@` ditolak tanpa memanggil repository | Unit (input tidak valid) | `test/login_test.dart` | Lulus |
| 3 | Login dengan password < 6 karakter ditolak | Unit (input tidak valid) | `test/login_test.dart` | Lulus |
| 4 | GetAnnouncements meneruskan daftar dari repository | Unit | `test/get_annoucements_test.dart` | Lulus |
| 5 | GetAnnouncements meneruskan `NetworkFailure` tanpa melempar exception | Unit (kegagalan) | `test/get_annoucements_test.dart` | Lulus |
| 6 | Pencarian pengumuman tidak membedakan huruf besar/kecil | Unit | `test/search_filter_test.dart` | Lulus |
| 7 | Pencarian mengabaikan spasi awal/akhir query | Unit (kasus tepi) | `test/search_filter_test.dart` | Lulus |
| 8 | Pencarian query kosong mengembalikan semua item | Unit (kasus tepi) | `test/search_filter_test.dart` | Lulus |
| 9 | Pencarian tidak cocok mengembalikan daftar kosong | Unit (kasus tepi) | `test/search_filter_test.dart` | Lulus |
| 10 | SaveAiApiKey menerima key valid (>= 20 karakter) | Unit | `test/save_ai_api_key_test.dart` | Lulus |
| 11 | SaveAiApiKey menolak key kosong | Unit (input tidak valid) | `test/save_ai_api_key_test.dart` | Lulus |
| 12 | SaveAiApiKey menolak key terlalu pendek (< 20 karakter) | Unit (input tidak valid) | `test/save_ai_api_key_test.dart` | Lulus |
| 13 | SaveAiApiKey melakukan trim sebelum validasi | Unit (kasus tepi) | `test/save_ai_api_key_test.dart` | Lulus |
| 14 | `maskApiKey` mengembalikan "Belum diatur" untuk null/kosong | Unit | `test/mask_api_key_test.dart` | Lulus |
| 15 | `maskApiKey` menyamarkan semua karakter kecuali 4 terakhir | Unit | `test/mask_api_key_test.dart` | Lulus |
| 16 | AskCampusAssistant mengembalikan jawaban AI jika berhasil | Unit | `test/ask_campus_assistant_test.dart` | Lulus |
| 17 | AskCampusAssistant memakai fallback offline jika AI error | Unit (kegagalan) | `test/ask_campus_assistant_test.dart` | Lulus |
| 18 | AskCampusAssistant memakai fallback jika reply AI kosong | Unit (kasus tepi) | `test/ask_campus_assistant_test.dart` | Lulus |
| 19 | AskCampusAssistant menolak pertanyaan kosong tanpa memanggil AI | Unit (input tidak valid) | `test/ask_campus_assistant_test.dart` | Lulus |
| 20 | Fallback mencocokkan kata kunci di judul/body pengumuman | Unit | `test/ask_campus_assistant_test.dart` | Lulus |
| 21 | Fallback menampilkan daftar pengumuman jika query tidak cocok | Unit (kasus tepi) | `test/ask_campus_assistant_test.dart` | Lulus |
| 22 | Repository cache: mock data dikembalikan saat tanpa `fetchJson` | Unit | `test/announcement_repository_cache_test.dart` | Lulus |
| 23 | Repository cache: cache-hit tidak memanggil `fetchJson` ulang (< TTL) | Unit | `test/announcement_repository_cache_test.dart` | Lulus |
| 24 | Repository cache: `fetchJson` error mengembalikan failure | Unit (kegagalan) | `test/announcement_repository_cache_test.dart` | Lulus |
| 25 | Repository cache: instance baru gagal tanpa cache mengembalikan failure | Unit (kegagalan) | `test/announcement_repository_cache_test.dart` | Lulus |
| 26 | `routeFromMessage` menangani route kosong & tanpa slash | Unit | `test/auth_push_test.dart` | Lulus |
| 27 | Pengguna belum login diarahkan ke halaman login | Widget | `test/widget_test.dart` | Lulus |
| 28 | Form login menampilkan "Masukkan email yang valid" | Widget (input tidak valid) | `test/widget_test.dart` | Lulus |
| 29 | Home menampilkan empty state saat hasil pencarian tidak cocok | Widget | `test/search_empty_state_test.dart` | Lulus |
| 30 | Chat menampilkan empty state awal | Widget | `test/chat_page_widget_test.dart` | Lulus |
| 31 | Chat mengirim pertanyaan dan menampilkan jawaban AI | Widget (interaksi) | `test/chat_page_widget_test.dart` | Lulus |
| 32 | Chat menampilkan jawaban fallback + ikon offline saat AI error | Widget (kegagalan) | `test/chat_page_widget_test.dart` | Lulus |
| 33 | Chat tidak mengirim pertanyaan kosong | Widget (input tidak valid) | `test/chat_page_widget_test.dart` | Lulus |
| 34 | Tombol hapus riwayat mengosongkan chat | Widget (interaksi) | `test/chat_page_widget_test.dart` | Lulus |
| 35 | AI Settings menampilkan status "Belum diatur" | Widget | `test/ai_settings_page_widget_test.dart` | Lulus |
| 36 | AI Settings menampilkan pesan saat API key kosong | Widget (input tidak valid) | `test/ai_settings_page_widget_test.dart` | Lulus |
| 37 | AI Settings menampilkan pesan saat API key terlalu pendek | Widget (input tidak valid) | `test/ai_settings_page_widget_test.dart` | Lulus |
| 38 | AI Settings menyimpan API key valid & menampilkan status tersamarkan | Widget (interaksi) | `test/ai_settings_page_widget_test.dart` | Lulus |
| 39 | Alur utama: login → home → cari pengumuman → buka chat → kirim pertanyaan | Integration | `integration_test/app_test.dart` | Belum dijalankan (tidak ada device) |

## 3. Fake Repository

Pengujian tidak memakai API/penyimpanan sungguhan. Dependensi diganti dengan fake yang perilakunya dikendalikan test:

| Kontrak | Fake | Dipakai di | Tujuan |
| --- | --- | --- | --- |
| `AnnouncementRepository` | `FakeAnnouncementRepository` / `_FakeAnnouncementRepository` | `get_annoucements_test.dart`, `ask_campus_assistant_test.dart`, `chat_page_widget_test.dart`, `search_empty_state_test.dart` | Mengontrol daftar pengumuman & kondisi failure tanpa network |
| `AuthRepository` | `FakeAuthRepository` | `login_test.dart` | Memeriksa pemanggilan repository, mencatat email/password yang diterima |
| `AiChatRepository` | `FakeAiChatRepository` / `_FakeAiChatRepository` | `ask_campus_assistant_test.dart`, `chat_page_widget_test.dart` | Simulasi sukses, reply kosong, dan exception |
| `AiKeyRepository` | `FakeAiKeyRepository` / `_FakeAiKeyRepository` | `save_ai_api_key_test.dart`, `ai_settings_page_widget_test.dart` | Menyimpan key di memori, tanpa `flutter_secure_storage`/platform channel |
| `TokenStore` | `_FakeTokenStore` | `widget_test.dart` | Simulasi status belum login tanpa secure storage |

Manfaat fake: test cepat (tanpa network/delay nyata), deterministik (hasil selalu sama), bisa menguji jalur error yang sulit dipicu dengan API asli.

## 4. Hasil Pemeriksaan Mesin

Dijalankan dari folder `12-week-12-testing-quality-assurance`:

```bash
flutter pub get
flutter analyze
flutter test --coverage
```

| Perintah | Hasil |
| --- | --- |
| `flutter analyze` | 4 info (style: `prefer_initializing_formals`, `unnecessary_underscores`) — tidak ada error/warning |
| `flutter test --coverage` | **All tests passed! 44 test** |
| Coverage (`coverage/lcov.info`) | **61.6%** (397 / 644 baris) |

### 4.1 Rincian Coverage per File

| File | Hit | Found | % |
| --- | --- | --- | --- |
| `lib/features/chat/domain/usecases/ask_campus_assistant.dart` | 36 | 36 | 100% |
| `lib/features/chat/domain/api_key_mask.dart` | 5 | 5 | 100% |
| `lib/features/chat/domain/usecases/save_ai_api_key.dart` | 6 | 6 | 100% |
| `lib/features/announcements/domain/usecases/search_announcements.dart` | 6 | 6 | 100% |
| `lib/features/announcements/domain/usecases/get_announcements.dart` | 3 | 3 | 100% |
| `lib/features/auth/domain/usecases/login.dart` | 5 | 5 | 100% |
| `lib/core/failures.dart`, `lib/core/format.dart` | 7 | 7 | 100% |
| `lib/features/chat/presentation/pages/chat_page.dart` | 87 | 89 | 97.8% |
| `lib/features/chat/presentation/pages/ai_settings_page.dart` | 47 | 50 | 94% |
| `lib/features/announcements/presentation/pages/home_page.dart` | 41 | 50 | 82% |
| `lib/routes.dart` | 4 | 5 | 80% |
| `lib/features/auth/presentation/pages/login_page.dart` | 32 | 41 | 78% |
| `lib/features/announcements/data/repositories/announcement_repository_impl.dart` | 26 | 34 | 76.5% |
| `lib/features/chat/presentation/providers/chat_providers.dart` | 25 | 34 | 73.5% |
| `lib/main.dart` | 34 | 50 | 68% |
| `lib/features/announcements/presentation/providers/announcement_providers.dart` | 14 | 22 | 63.6% |
| `lib/features/announcements/data/models/announcement_model.dart` | 9 | 15 | 60% |
| `lib/features/chat/domain/entities/chat_message.dart` | 2 | 3 | 66.7% |
| `lib/features/auth/presentation/providers/auth_providers.dart` | 4 | 27 | 14.8% |
| `lib/features/auth/data/sources/token_store.dart` | 1 | 7 | 14.3% |
| `lib/features/auth/data/repositories/auth_repository_impl.dart` | 1 | 12 | 8.3% |
| `lib/features/announcements/presentation/pages/announcement_page.dart` | 0 | 16 | 0% |
| `lib/features/chat/data/repositories/gemini_chat_repository_impl.dart` | 0 | 47 | 0% |
| `lib/features/chat/data/sources/secure_ai_key_repository.dart` | 0 | 7 | 0% |
| `lib/messaging/push_service.dart` | 0 | 65 | 0% |

## 5. Temuan yang Belum Terselesaikan

Bagian dengan coverage rendah/belum teruji dan alasannya:

1. **`gemini_chat_repository_impl.dart` (0%)** — bergantung pada HTTP client (`http`) dan endpoint Gemini eksternal. Dapat diuji dengan `MockClient`/fake HTTP client di iterasi berikutnya untuk memverifikasi parsing respons & penanganan status 401/403/429.
2. **`secure_ai_key_repository.dart` (0%)** — membungkus plugin `flutter_secure_storage` (platform channel). Perlu test dengan method channel mock atau diuji lewat integration test.
3. **`push_service.dart` (0%)** — bergantung pada Firebase Messaging & local notifications plugin; lebih cocok diuji manual/integration test dengan Firebase test.
4. **`announcement_page.dart` (0%)** — halaman detail belum memiliki widget test (hanya alur daftar yang diuji).
5. **`auth_repository_impl.dart` (8.3%)** — mock auth dengan `Future.delayed`; jalur login sukses diuji lewat widget/integration test, jalur refresh belum.
6. **Integration test belum dijalankan** — `flutter devices` hanya mendeteksi Windows/Chrome/Edge, tidak ada perangkat Android/emulator terhubung. Perintah yang disiapkan:
   ```bash
   flutter test integration_test/app_test.dart -d <device_id>
   ```
7. **Cache TTL 5 menit** belum diuji untuk kasus cache kedaluwarsa (expiry) karena waktu tunggu nyata; perlu dependency injection jam (`DateTime Function() now`) agar bisa diuji deterministik.

## 6. Cara Menjalankan Pengujian

```bash
cd 12-week-12-testing-quality-assurance

# 1. Ambil dependency
flutter pub get

# 2. Analisis statis
flutter analyze

# 3. Unit + widget test dengan coverage
flutter test --coverage

# 4. Integration test (butuh emulator/perangkat Android aktif)
flutter test integration_test/app_test.dart -d <device_id>
```
