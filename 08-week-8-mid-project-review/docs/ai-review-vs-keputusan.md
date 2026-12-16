# Review AI vs Keputusan Final — Minggu 8

Dokumen ini mencatat verifikasi saran AI pada PR `feat/login-validation`.
Prompt dan output awal tersimpan di [`ai-prompt.md`](ai-prompt.md) dan
[`ai-output-awal.md`](ai-output-awal.md).

## Tabel Usulan vs Keputusan

| ID | Temuan AI | Level | Keputusan | Alasan teknis | Bukti verifikasi |
| --- | --- | --- | --- | --- | --- |
| 1 | Validasi email/password terduplikasi di `Login` use case dan `AuthRepositoryImpl.login` | blocker | **Terima + refactor** | Aturan bisnis cukup di domain (`Login`). Data layer tidak perlu tahu aturan validasi login. | `git show 9d7348c -- 08-week-8-mid-project-review/lib/features/auth/data/repositories/auth_repository_impl.dart` menunjukkan blok validasi dihapus; `flutter test` hijau. |
| 2 | Widget test bergantung `FlutterSecureStorage` asli sehingga `pumpAndSettle` timeout | saran | **Terima** | Test harus deterministik dan tidak bergantung plugin perangkat. `tokenStoreProvider` dioverride dengan fake `TokenStore`. | Sebelum override: `pumpAndSettle timed out` pada `flutter test test/widget_test.dart`. Sesudah override: seluruh 11 test lulus. |
| 3 | Test belum mencakup trim email dan penolakan password pendek | saran | **Terima** | Kasus tepi penting untuk memastikan validasi domain benar dan repository tidak terpanggil saat input invalid. | `test/login_test.dart` berisi 3 test: trim email, email tanpa `@`, password < 6 karakter. `flutter test` hijau. |
| 4 | `announcementDetailProvider` memanggil repository langsung, sebaiknya lewat use case | saran | **Tolak** | Sesuai keputusan Minggu 7, CRUD satu baris boleh langsung repository → notifier/provider bila belum ada aturan bisnis. Menambah `GetAnnouncementById` hanya wrapper tanpa nilai tambah (over-engineering). | `lib/features/announcements/presentation/providers/announcement_providers.dart` baris 26-30; keputusan desain tercatat di README Minggu 7. |
| 5 | Pesan error `Gagal memuat: $err` berpotensi menampilkan `Exception:` ganda | saran | **Terima sebagai backlog** | Perbaikan pesan error tidak termasuk tujuan PR validasi login. Dicatat sebagai tindak lanjut terpisah agar PR tetap satu tujuan dan < 300 baris. | `lib/features/announcements/presentation/pages/home_page.dart` baris 43; `announcement_providers.dart` baris 19. |

## AI Verification Checklist

- **Apakah temuan benar-benar ada?**
  - Temuan 1: ya, dicek dengan `grep`/diff; sebelum refactor kedua file
    memiliki pengecekan `email.contains('@')` dan `password.length < 6`.
  - Temuan 2: ya, dibuktikan dengan test yang gagal `pumpAndSettle timed out`
    sebelum override fake `TokenStore`.
  - Temuan 3: ya, sebelum PR hanya ada test route/auth sederhana dan belum ada
    test use case `Login`.
  - Temuan 4: ya, ada di kode, tetapi bukan pelanggaran dependency rule
    (presentation masih memakai abstraksi `AnnouncementRepository` domain).
  - Temuan 5: ya, ada di kode; dampaknya UX, bukan blocker fungsi.
- **Apakah usulan melanggar dependency rule?**
  - Tidak. Semua usulan yang diterima menjaga `domain` bebas Flutter/Dio/
    Firebase dan tidak memindahkan akses data ke widget.
- **Apakah AI hanya nitpick style?**
  - Tidak. Temuan 1-3 menyangkut kebenaran, arsitektur, dan test.
- **Minimal 2 temuan AI terbukti benar dengan bukti, minimal 1 ditolak dengan alasan:**
  - Terbukti benar: temuan 1, 2, 3.
  - Ditolak dengan alasan: temuan 4.
- **Keputusan final dan alasan teknis:**
  - PR diterima dengan perubahan: validasi bisnis di `Login` use case,
    repository tidak menduplikasi validasi, ditambah unit test dan widget test.
  - Temuan 4 ditolak karena over-engineering sesuai keputusan Minggu 7.
  - Temuan 5 menjadi backlog terpisah.

## Bukti Pemeriksaan Mesin

Dijalankan dari folder `08-week-8-mid-project-review` pada branch
`feat/login-validation` (commit `9d7348c`):

| Perintah | Hasil |
| --- | --- |
| `dart format --output=none --set-exit-if-changed .` | Exit 0, 0 file berubah |
| `flutter analyze` | `No issues found!` |
| `flutter test` | `All tests passed!` (11 test) |
| Grep presentation steril | 0 hasil |
| Grep domain steril | 0 hasil |
| Grep instansiasi manual di presentation | 0 hasil |

Contoh grep yang dijalankan:

```powershell
# Presentation tidak boleh menyentuh data mentah
Get-ChildItem -Recurse -Filter *.dart 08-week-8-mid-project-review\lib\features |
  Where-Object { $_.FullName -match '\\presentation\\' } |
  Select-String -Pattern "Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode"

# Domain tidak boleh mengimpor framework/package data
Get-ChildItem -Recurse -Filter *.dart 08-week-8-mid-project-review\lib\features |
  Where-Object { $_.FullName -match '\\domain\\' } |
  Select-String -Pattern "import 'package:flutter|import 'package:dio|import 'package:sqflite|import 'package:firebase"
```

## Catatan Kejujuran

- Review AI di atas adalah review awal (sesuai peran AI di jobsheet Minggu 8),
  bukan pengganti review sejawat manusia. Karena tidak ada reviewer sejawat,
  review dilakukan mandiri (self-review) + review awal AI; statusnya dicatat
  apa adanya di [`review-checklist.md`](review-checklist.md).
- Tidak ada bukti dashboard/PR yang dibuat-buat. Seluruh screenshot yang
  dibutuhkan (analyze/test, issue, CI, dan aplikasi berjalan) sudah tersedia.
