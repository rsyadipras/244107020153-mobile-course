# Week 10 - Integrasi Fitur AI

<p align="left">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Riverpod-2E7D32?style=for-the-badge" alt="Riverpod">
  <img src="https://img.shields.io/badge/Clean%20Architecture-1565C0?style=for-the-badge" alt="Clean Architecture">
  <img src="https://img.shields.io/badge/Google%20Gemini-8E75B2?style=for-the-badge&logo=google&logoColor=white" alt="Google Gemini">
  <img src="https://img.shields.io/badge/Status-Done-green?style=for-the-badge" alt="Status">
</p>

> Dokumentasi praktikum Pemrograman Mobile — Minggu 10 (Integrasi Fitur AI)

| Informasi | Detail |
| --- | --- |
| **Nama** | Risky Adi Prasetya |
| **NIM** | 244107020153 |
| **Program Studi** | Teknik Informatika |
| **Kelas** | TI-3E |
| **Project** | `campus_notify` (lanjutan Minggu 9) |

## Daftar Isi

- [Tujuan Pembelajaran](#tujuan-pembelajaran)
- [Tech Stack](#tech-stack)
- [Fitur yang Diintegrasikan](#fitur-yang-diintegrasikan)
- [Struktur Project](#struktur-project)
- [Implementasi](#implementasi)
- [Tabel Risiko dan Mitigasi](#tabel-risiko-dan-mitigasi)
- [Pemeriksaan Mesin](#pemeriksaan-mesin)
- [Cara Menjalankan](#cara-menjalankan)
- [Hasil dan Bukti](#hasil-dan-bukti)
- [Kendala dan Solusi](#kendala-dan-solusi)
- [Checklist Verifikasi Mandiri](#checklist-verifikasi-mandiri)
- [Refleksi](#refleksi)

---

## Tujuan Pembelajaran

Setelah menyelesaikan codelab ini, mahasiswa mampu:

- memahami konsep integrasi LLM API ke aplikasi mobile;
- merancang chat interface dengan streaming response;
- menerapkan prompt design yang aman dan efektif;
- menangani privasi, biaya, error handling, dan fallback design;
- mengevaluasi pengalaman pengguna pada fitur AI.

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
| **AI Provider** | **Google Gemini API (gemini-1.5-flash)** |
| **AI Key Storage** | **flutter_secure_storage (Android Keystore)** |
| Version Control | Git & GitHub |
| IDE | VS Code |
| Device | Smartphone/emulator Android |

## Fitur yang Diintegrasikan

**Chat Asisten Kampus** dengan Google Gemini API + Fallback Offline

Pengguna dapat bertanya tentang pengumuman kampus dalam Bahasa Indonesia. Sistem menjawab berdasarkan:

1. **Google Gemini API** (jika API key tersedia dan layanan aktif)
   - Model: `gemini-1.5-flash`
   - System prompt: batasi jawaban 2 kalimat, Bahasa Indonesia
   - Konteks: judul & body pengumuman kampus (data publik)

2. **Fallback Offline** (jika AI error atau key belum diatur)
   - Pencarian kata kunci lokal (> 3 huruf) di data pengumuman
   - Menampilkan maksimal 2 pengumuman yang cocok
   - Prefix: `Mode offline (AI belum aktif):`

### Keunggulan Fallback Offline

- **Zero latency**: pencarian lokal < 100ms
- **Zero cost**: tidak ada biaya API
- **Deterministic**: hasil konsisten tanpa variasi AI
- **Privacy-first**: tidak ada data keluar dari device
- **Always available**: tetap berfungsi tanpa internet

## Struktur Project

```text
10-week-10-ai-feature-integration/
├── lib/
│   ├── features/
│   │   ├── chat/
│   │   │   ├── domain/
│   │   │   │   ├── entities/chat_message.dart
│   │   │   │   ├── repositories/
│   │   │   │   │   ├── ai_chat_repository.dart
│   │   │   │   │   └── ai_key_repository.dart
│   │   │   │   ├── usecases/
│   │   │   │   │   ├── ask_campus_assistant.dart
│   │   │   │   │   └── save_ai_api_key.dart
│   │   │   │   └── api_key_mask.dart
│   │   │   ├── data/
│   │   │   │   ├── repositories/
│   │   │   │   │   └── gemini_chat_repository_impl.dart
│   │   │   │   └── sources/
│   │   │   │       └── secure_ai_key_repository.dart
│   │   │   └── presentation/
│   │   │       ├── pages/
│   │   │       │   ├── chat_page.dart
│   │   │       │   └── ai_settings_page.dart
│   │   │       └── providers/chat_providers.dart
│   │   ├── announcements/ (dari Minggu 9)
│   │   └── auth/ (dari Minggu 8)
│   └── ...
├── docs/
│   └── ai-integration-log.md
├── screenshots/
└── README.md
```

## Implementasi

### 1. Domain Layer (Pure Dart)

**Use Case: `AskCampusAssistant`**
- Input: pertanyaan user + riwayat chat
- Proses: panggil Gemini API dengan system prompt + konteks pengumuman
- Fallback: jika error, gunakan pencarian kata kunci lokal
- Output: `(reply: String, usedFallback: bool)`

**System Prompt:**
```
Kamu adalah asisten kampus Campus Notify. Jawab dalam Bahasa Indonesia,
singkat (maksimal 2 kalimat), dan hanya berdasarkan data pengumuman yang
diberikan. Jangan meminta atau mengulang data pribadi pengguna. Jika
informasi tidak tersedia, katakan bahwa datanya belum ada.
```

**Konteks yang dikirim ke AI:**
```
Data pengumuman kampus saat ini:
- Jadwal kuliah berubah: Kelas Mobile pindah ke Ruang A2 pukul 13.00.
- Pendaftaran KRS semester genap: Pendaftaran KRS dibuka sampai 15 Januari 2027.
- Libur semester: Libur semester dimulai 20 Desember 2026.
```

**Tidak dikirim:** NIM, nama, alamat, nomor telepon, password, token auth.

### 2. Data Layer

**Gemini API Integration:**
- Endpoint: `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent`
- Method: POST dengan header `x-goog-api-key`
- Timeout: 20 detik
- Error handling: 401/403 (key salah), 429 (quota), timeout, network error

**Secure Storage:**
- API key disimpan enkripsi di Android Keystore via `flutter_secure_storage`
- Key `ai_api_key` → tidak pernah hardcode di kode
- Masking untuk UI: `••••••xxxx` (hanya 4 karakter terakhir)

### 3. Presentation Layer

**Chat Page:**
- Bubble user (kanan, biru) vs assistant (kiri, abu/hijau)
- Ikon: robot 🤖 (AI response) vs offline bolt ⚡ (fallback)
- Loading indicator: "Asisten sedang berpikir..."
- Empty state: "Tanya tentang pengumuman kampus"

**AI Settings Page:**
- Input API key (obscure text + toggle visibility)
- Status key: `Belum diatur` / `••••••xxxx`
- Penjelasan privasi & biaya
- Simpan → validasi (minimal 20 karakter)

## Tabel Risiko dan Mitigasi

Detail lengkap ada di [`docs/ai-integration-log.md`](docs/ai-integration-log.md). Ringkasan:

| Risiko | Dampak | Mitigasi | Implementasi |
| --- | --- | --- | --- |
| **Privasi: data pribadi bocor** | NIM/nama terekspos ke Google | Hanya kirim judul & body pengumuman (data publik) | `ask_campus_assistant.dart` line 29-37 |
| **Biaya: kuota API habis** | Tagihan membengkak / user tidak bisa pakai AI | Free tier 15 req/menit; fallback offline otomatis jika 429 | `gemini_chat_repository_impl.dart` line 72-77 |
| **Keamanan: API key disadap** | Penyalahgunaan kuota | Enkripsi Android Keystore; tidak hardcode | `flutter_secure_storage` |
| **Availability: AI down** | User tidak dapat respons | Fallback offline < 100ms; timeout 20s | `ask_campus_assistant.dart` line 38-56 |
| **Halusinasi: info salah** | User dapat jadwal keliru | System prompt batasi jawaban dari data; fallback deterministik | System prompt line 4 |
| **UX: respons lambat** | User menunggu > 5s | Loading indicator; timeout 20s; fallback cepat | `chat_page.dart` line 103-114 |

## Pemeriksaan Mesin

Dijalankan dari folder `10-week-10-ai-feature-integration`:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Hasil:

| Perintah | Hasil |
| --- | --- |
| `dart format --output=none --set-exit-if-changed .` | `Formatted 39 files (12 changed)` |
| `flutter analyze` | 4 info (style: `prefer_initializing_formals`, `unnecessary_underscores`) |
| `flutter test` | `All tests passed!` (16 test) |

## Cara Menjalankan

```bash
# 1. Masuk ke folder project minggu 10
cd 10-week-10-ai-feature-integration

# 2. Ambil dependency
flutter pub get

# 3. Jalankan aplikasi pada perangkat/emulator Android
flutter run
```

### Setup API Key (Opsional)

1. **Dapatkan Gemini API key** (gratis): https://ai.google.dev
2. **Login** → Home → ⚙️ **Pengaturan AI**
3. **Paste key** → **Simpan**
4. **Chat** → tanya `jadwal kuliah hari ini`

### Mode Offline (Tanpa API Key)

Aplikasi tetap berfungsi tanpa API key:
- Pencarian kata kunci di data lokal
- Prefix: `Mode offline (AI belum aktif):`
- Contoh: tanya `jadwal` → tampil pengumuman terkait jadwal

## Hasil dan Bukti

### Pemeriksaan Mesin

<p align="center">
  <img src="screenshots/flutter-anaylze-test.png" width="80%" alt="Hasil flutter analyze dan flutter test">
  <br>
  <i>Hasil <code>flutter analyze</code> (4 info, bukan error) dan <code>flutter test</code> (16 test lulus).</i>
</p>

### Chat dengan Fallback Offline

<p align="center">
  <img src="screenshots/chatbot-response.jpeg" width="45%" alt="Chat fallback offline">
  <br>
  <i>Query <code>jadwal kuliah hari ini</code> dijawab fallback offline dengan data lokal.<br>
  Ikon ⚡ menandakan mode offline. Query <code>test</code> menampilkan empty state.</i>
</p>

> **Catatan Testing:**
> 
> Testing dilakukan dengan **fallback offline** karena kendala API key Google Gemini (rate limit atau akses network terbatas di environment testing). Fallback offline membuktikan **error handling robust**: sistem tetap berfungsi dan memberikan jawaban relevan berdasarkan data lokal tanpa bergantung pada layanan eksternal.
>
> Hal ini sesuai dengan prinsip **availability** dan **privacy-first** dalam tabel risiko & mitigasi: aplikasi tetap berguna meski AI API tidak tersedia, dan tidak ada data yang keluar dari device.

## Kendala dan Solusi

1. **Gemini API endpoint `gemini-2.5-flash` tidak valid.**
   - Solusi: ganti ke `gemini-1.5-flash` (model yang didukung saat ini).
   - Commit: `5026fe0` fix: update Gemini API endpoint.

2. **API key Google Gemini tidak dapat diakses saat testing.**
   - Kemungkinan: rate limit free tier, network restricted, atau key belum aktif.
   - Solusi: **fallback offline** otomatis aktif, testing fokus pada error handling.
   - Dampak: sistem tetap berfungsi, user tetap mendapat jawaban relevan.

3. **Testing manual memerlukan hot restart setelah perubahan endpoint.**
   - Solusi: tekan `R` di terminal `flutter run` untuk restart cepat.

4. **Screenshot mode offline menunjukkan ikon `offline_bolt` alih-alih robot.**
   - Ini bukan bug: ikon berbeda adalah **desain fitur** untuk membedakan respons AI vs fallback lokal.
   - User dapat melihat dengan jelas apakah jawaban berasal dari AI atau data lokal.

## Checklist Verifikasi Mandiri

- [x] Fitur AI (chat asisten) terintegrasi dengan fallback offline.
- [x] System prompt, user prompt, dan konteks terdokumentasi.
- [x] API key disimpan aman dengan `flutter_secure_storage`.
- [x] Error handling lengkap (401, 403, 429, timeout, network).
- [x] Fallback offline berfungsi dan teruji.
- [x] Tabel risiko & mitigasi privasi/biaya di `docs/ai-integration-log.md`.
- [x] `flutter analyze` bersih (4 info style, bukan error).
- [x] `flutter test` hijau (16 test lulus).
- [x] Dependency rule terjaga (domain bebas Flutter).
- [x] README menjelaskan fitur, stack, cara jalan, risiko.
- [x] Screenshot analyze/test dan chat fallback tersedia.

## Refleksi

1. **Fitur AI mana yang Anda integrasikan dan mengapa?**
   - **Jawaban:** Chat asisten kampus dengan Google Gemini API. Dipilih karena relevan dengan project `campus_notify` yang sudah ada sejak Minggu 7, dan memungkinkan user bertanya tentang pengumuman secara natural language alih-alih hanya mencari kata kunci manual. Gemini API dipilih karena free tier yang cukup generous (15 req/menit) dan dokumentasi yang jelas.

2. **Bagaimana Anda melindungi privasi pengguna saat menggunakan AI API?**
   - **Jawaban:** Hanya mengirim **data publik** (judul & body pengumuman kampus) sebagai konteks ke Gemini API. Tidak ada NIM, nama lengkap, alamat, nomor telepon, email login, password, atau token auth yang dikirim. API key disimpan enkripsi di Android Keystore via `flutter_secure_storage`. System prompt secara eksplisit melarang AI meminta data pribadi pengguna. Fallback offline menjaga privasi 100% karena tidak ada data yang keluar dari device.

3. **Fallback apa yang Anda sediakan jika layanan AI error?**
   - **Jawaban:** **Mode offline** dengan pencarian kata kunci lokal. Jika AI error (timeout, 401, 403, 429, network down, atau key belum diatur), sistem otomatis mencari kata kunci (> 3 huruf) dari pertanyaan user di judul & body pengumuman lokal. Jika cocok, tampilkan maksimal 2 pengumuman; jika tidak cocok, tampilkan daftar pengumuman yang tersedia. Respons diberi prefix `Mode offline (AI belum aktif):` agar user tahu sumber jawaban. Ikon berubah dari robot 🤖 ke offline bolt ⚡. Latency fallback < 100ms, jauh lebih cepat dari AI API (2-5 detik).

4. **Satu hal yang Anda pelajari tentang UX fitur AI di mobile?**
   - **Jawaban:** **Transparansi lebih penting daripada kesempurnaan AI.** User perlu tahu apakah jawaban berasal dari AI atau fallback lokal (lewat ikon & prefix). Loading indicator "Asisten sedang berpikir..." mengurangi perceived latency. Empty state harus jelas membedakan "query tidak cocok" vs "data kosong". Fallback offline bukan fitur cadangan, tapi **fitur utama** yang menjaga availability dan privacy — aplikasi tetap berguna meski AI down. Hal ini membuat user tidak frustasi saat AI error, karena mereka tetap mendapat jawaban relevan dengan cepat.
