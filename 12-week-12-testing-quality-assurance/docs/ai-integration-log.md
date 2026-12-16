# AI Integration Log — Minggu 10 (Integrasi Fitur AI)

Dokumen ini mencatat implementasi fitur **chat asisten kampus dengan Google Gemini API**, termasuk fallback offline, tabel risiko/mitigasi privasi dan biaya, serta hasil verifikasi untuk project `campus_notify`.

## 1. Fitur yang Diintegrasikan

**Chat Asisten Kampus** — pengguna dapat bertanya tentang pengumuman kampus dalam Bahasa Indonesia, dan asisten menjawab berdasarkan:
1. **Google Gemini API** (jika API key tersedia dan layanan aktif)
2. **Fallback offline** (pencarian kata kunci lokal jika AI error atau key belum diatur)

Contoh pertanyaan:
- "Jadwal kuliah hari ini?"
- "Kapan pendaftaran KRS?"
- "Ada pengumuman apa saja?"

## 2. Arsitektur Integrasi

```
┌─────────────────┐      ┌──────────────────────┐
│   ChatPage      │─────→│  AskCampusAssistant  │ (domain use case)
│  (UI + Input)   │      │  - trim & validasi   │
└─────────────────┘      │  - sistem prompt     │
                         │  - fallback logic    │
                         └──────────┬───────────┘
                                    │
                   ┌────────────────┴────────────────┐
                   │                                 │
         ┌─────────▼──────────┐         ┌──────────▼─────────────┐
         │ GeminiChatRepo     │         │ AnnouncementRepository │
         │ - POST Gemini API  │         │ - data pengumuman      │
         │ - parse respons    │         │   (konteks lokal)      │
         │ - error handling   │         └────────────────────────┘
         └────────────────────┘
                   │
         ┌─────────▼──────────┐
         │ SecureAiKeyRepo    │
         │ - flutter_secure   │
         │   _storage         │
         └────────────────────┘
```

**Dependency rule terjaga:**
- Domain (`AskCampusAssistant`) tidak import Flutter, HTTP, atau Firebase
- Data layer (`GeminiChatRepositoryImpl`) mengimplementasi kontrak domain
- Presentation hanya memanggil use case lewat provider Riverpod

## 3. Prompt Design

### System Prompt
```
Kamu adalah asisten kampus Campus Notify. Jawab dalam Bahasa Indonesia,
singkat (maksimal 2 kalimat), dan hanya berdasarkan data pengumuman yang
diberikan. Jangan meminta atau mengulang data pribadi pengguna. Jika
informasi tidak tersedia, katakan bahwa datanya belum ada.
```

### Konteks yang dikirim ke AI
Hanya judul dan body pengumuman kampus:
```
Data pengumuman kampus saat ini:
- Jadwal kuliah berubah: Kelas Mobile pindah ke Ruang A2 pukul 13.00.
- Pendaftaran KRS semester genap: Pendaftaran KRS dibuka sampai 15 Januari 2027.
- Libur semester: Libur semester dimulai 20 Desember 2026.
```

**Tidak dikirim:** NIM, nama lengkap, alamat, nomor telepon, password, token auth.

### Fallback Logic (Mode Offline)
Jika API error atau key belum diatur:
1. Cari kata kunci (> 3 huruf) dari pertanyaan di judul/body pengumuman lokal
2. Jika cocok: tampilkan maksimal 2 pengumuman pertama yang cocok
3. Jika tidak cocok: tampilkan daftar judul pengumuman yang tersedia
4. Prefix respons dengan `Mode offline (AI belum aktif):`

## 4. Implementasi Teknis

| File | Deskripsi |
| --- | --- |
| `lib/features/chat/domain/usecases/ask_campus_assistant.dart` | Use case murni: trim, validasi, panggil AI repo, fallback jika error |
| `lib/features/chat/domain/repositories/ai_chat_repository.dart` | Kontrak repository chat AI |
| `lib/features/chat/domain/repositories/ai_key_repository.dart` | Kontrak repository API key |
| `lib/features/chat/domain/entities/chat_message.dart` | Entity pesan (text, isUser, isFallback) |
| `lib/features/chat/domain/api_key_mask.dart` | Helper masking API key untuk UI |
| `lib/features/chat/domain/usecases/save_ai_api_key.dart` | Use case validasi & simpan API key |
| `lib/features/chat/data/repositories/gemini_chat_repository_impl.dart` | Implementasi HTTP POST ke Gemini API v1beta |
| `lib/features/chat/data/sources/secure_ai_key_repository.dart` | Implementasi `flutter_secure_storage` untuk API key |
| `lib/features/chat/presentation/providers/chat_providers.dart` | Riverpod providers: chat state, ask assistant, key status |
| `lib/features/chat/presentation/pages/chat_page.dart` | UI chat dengan bubble user/assistant, loading, empty state |
| `lib/features/chat/presentation/pages/ai_settings_page.dart` | UI simpan API key, status key, penjelasan privasi/risiko |

## 5. Verifikasi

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
| `flutter analyze` | 4 info (style, bukan error): `prefer_initializing_formals`, `unnecessary_underscores` |
| `flutter test` | `All tests passed!` (16 test) |

## 6. Tabel Risiko & Mitigasi

| Risiko | Dampak | Mitigasi | Bukti |
| --- | --- | --- | --- |
| **Privasi: data pribadi bocor ke AI** | NIM, nama, alamat terekspos ke pihak ketiga (Google) | Hanya kirim judul & body pengumuman sebagai konteks; tidak ada field user di payload | `ask_campus_assistant.dart` line 29-37: `_buildSystemPrompt` hanya map `title` dan `body` |
| **Biaya: kuota API habis** | User tidak bisa pakai AI, atau tagihan membengkak | Google Gemini API gratis sampai 15 req/menit & 1500 req/hari; fallback offline otomatis jika 429 (quota exceeded) | `gemini_chat_repository_impl.dart` line 72-77: deteksi status 429 → return failure → fallback aktif |
| **Keamanan: API key disadap** | Key bocor dari device → penyalahgunaan kuota | API key disimpan enkripsi di `flutter_secure_storage` (Android Keystore); tidak pernah hardcode di kode | `secure_ai_key_repository.dart` line 7-16: `FlutterSecureStorage`; grep `AQ.Ab8RN6` di `lib/` = 0 hasil |
| **Availability: layanan AI down** | User tidak dapat respons chat | Fallback offline: pencarian kata kunci di data lokal; timeout 20 detik → langsung fallback | `ask_campus_assistant.dart` line 38-56: `try-catch` → `usedFallback: true`; `gemini_chat_repository_impl.dart` line 48: timeout 20s |
| **Halusinasi: AI memberi info salah** | User mendapat jadwal/info keliru | System prompt batasi jawaban hanya dari data yang diberikan; respons fallback selalu dari data lokal asli | System prompt line 4: "hanya berdasarkan data pengumuman yang diberikan" |
| **UX: respons lambat** | User menunggu > 5 detik | Indikator loading "Asisten sedang berpikir..."; timeout 20 detik; fallback cepat (< 100ms) | `chat_page.dart` line 103-114: `CircularProgressIndicator` + teks loading |

## 7. Error Handling

| Error | HTTP Status | Respons ke User | Fallback |
| --- | --- | --- | --- |
| API key belum diatur | - | `API key belum diatur. Buka Pengaturan AI untuk mengaturnya.` | Ya (mode offline) |
| API key ditolak | 401, 403 | `API key ditolak. Periksa kembali key Gemini kamu.` | Ya |
| Kuota habis | 429 | `Kuota AI sedang penuh. Coba lagi beberapa saat.` | Ya |
| Timeout | TimeoutException | `Layanan AI terlalu lama merespons.` | Ya |
| Network error | - | `Tidak dapat terhubung ke layanan AI.` | Ya |
| Respons invalid | 200 tapi parse gagal | `Respons AI tidak valid.` | Ya |

Semua error di atas memicu fallback otomatis dengan prefix `Mode offline (AI belum aktif):`.

## 8. Testing Manual (Checklist)

- [ ] Simpan API key di Pengaturan AI → status berubah dari "Belum diatur" ke "••••••xxxx"
- [ ] Chat "jadwal kuliah" → respons dari Gemini API (ikon robot, tanpa prefix "Mode offline")
- [ ] Chat "cuaca hari ini" → respons fallback (ikon offline_bolt, prefix "Mode offline")
- [ ] Uninstall aplikasi → install ulang → chat tanpa simpan key → respons fallback
- [ ] API key salah → chat → respons fallback dengan pesan error
- [ ] Mode airplane → chat → respons fallback network error

## 9. Privasi & Keamanan Summary

**Data yang dikirim ke Google Gemini API:**
- System prompt (teks instruksi asisten)
- Riwayat chat (pertanyaan user + jawaban AI sebelumnya)
- Konteks: judul & body pengumuman kampus (data publik)

**Data yang TIDAK dikirim:**
- NIM, nama lengkap, alamat, nomor telepon
- Email login, password
- Token auth, refresh token
- FCM token, device ID
- Data pribadi lainnya

**Penyimpanan lokal:**
- API key: enkripsi di Android Keystore (via `flutter_secure_storage`)
- Riwayat chat: hanya di memori, hilang saat keluar aplikasi
- Tidak ada log chat yang disimpan ke file/database

**Compliance:**
- Google Gemini API [Terms of Service](https://ai.google.dev/gemini-api/terms)
- Data konteks (pengumuman kampus) adalah data publik institusi
- User consent: eksplisit saat menyimpan API key di Pengaturan AI
