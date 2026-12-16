# Review Checklist — Minggu 8

Dokumen ini berisi audit riwayat Git, perbaikan pesan commit (simulasi),
template PR, checklist review, dan status kesiapan project tengah semester.

## 1. Audit Riwayat Git

Perintah yang dijalankan:

```bash
git log --oneline -15
git branch -a
git status
```

### Temuan audit

| No | Temuan | Bukti | Tindakan |
| --- | --- | --- | --- |
| 1 | Semua commit sebelumnya langsung di `main` | `git branch -a` hanya menampilkan `main` | Buat branch `develop` untuk integrasi dan `feat/*` untuk perubahan fitur |
| 2 | Beberapa pesan commit terlalu umum dan tidak memakai scope | `feat: implement practicum 2`, `docs: update README` | Tulis ulang 3 contoh pesan commit ke format `tipe(scope): deskripsi` (tabel di bawah) |
| 3 | Belum ada Pull Request/issue yang tercatat di repo | `git log` hanya berisi commit langsung | Siapkan PR kecil `feat/login-validation` dengan template masalah → solusi → cara uji |
| 4 | Ada file lama layer-first yang tidak dipakai (`lib/data`, `lib/pages`, `lib/providers`) | grep import tidak menemukan pemakaian | Dihapus saat menyiapkan project Minggu 8 agar struktur feature-first bersih |
| 5 | `flutter analyze` mengeluarkan 7 info `deprecated_member_use` untuk `package:flutter/material.dart` | Output analyze project Minggu 6 | Migrasi import ke `package:material_ui/material_ui.dart` dan tambah dependency `material_ui` |
| 6 | Widget test bergantung pada `FlutterSecureStorage` asli | `pumpAndSettle timed out` saat test baru | Override `tokenStoreProvider` dengan fake `TokenStore` di test |

### Branching yang diterapkan

```text
main                  -> selalu rilis, tidak disentuh langsung
develop               -> integrasi mingguan (basis PR)
feat/login-validation -> fitur kecil: validasi login + test
```

Branch lokal yang dibuat:

```text
develop                (dari main, commit cc95be8)
feat/login-validation  (dari develop, commit 9d7348c)
```

> **Status push:** belum ada `git push` tanpa konfirmasi pengguna. Branch
> `develop` dan `feat/login-validation` masih lokal sampai pengguna menyetujui
> push dan membuat PR di GitHub.

## 2. Perbaikan Pesan Commit (Simulasi)

| Sebelum | Sesudah (konvensional) | Alasan |
| --- | --- | --- |
| `c0e101d feat: implement practicum 2` | `feat(notes): tambah entity, model, repository, dan use case catatan` | Menyebut scope fitur (`notes`) dan isi perubahan yang spesifik |
| `9579d14 feat: implement AI challenge` | `docs(week7): tambah dokumentasi AI challenge dan bukti pengujian FCM` | Perubahan didominasi dokumentasi/bukti, bukan fitur runtime |
| `9450026 feat: implement refactoring and testing on project week 6` | `refactor(week7): pisahkan layer auth dan announcements + test` | Menyebut jenis perubahan (`refactor`), scope (`week7`), dan hasil utama |

Format yang dipakai: `tipe(scope): deskripsi singkat` dengan tipe
`feat`, `fix`, `refactor`, `test`, `docs`, `chore`.

## 3. Template PR Kecil

Judul:

```text
feat(auth): validasi email dan password di use case login + test
```

Isi PR:

```text
Masalah:
Validasi email/password masih tersebar di UI dan repository. Aturan bisnis
login belum berada di use case domain sehingga sulit diuji terisolasi.

Solusi:
- Pindahkan validasi email (trim + harus mengandung @) dan password minimal
  6 karakter ke Login use case.
- Hapus validasi duplikat di AuthRepositoryImpl.login.
- Tambah unit test Login use case dan widget test validasi form login.

Cara uji:
1) cd 08-week-8-mid-project-review
2) flutter pub get
3) dart format --output=none --set-exit-if-changed .
4) flutter analyze
5) flutter test
6) Manual: buka halaman login, isi email "bukan-email", tekan Login,
   pastikan pesan "Masukkan email yang valid" muncul.

Closes #<nomor-issue>
```

> Nomor issue diisi setelah issue dibuat di GitHub. Teks issue yang disarankan:
> **Judul:** `Validasi email dan password login belum terpusat di use case`
> **Isi:** Validasi saat ini ada di UI dan repository; perlu dipusatkan di
> `Login` use case agar dapat diuji dan konsisten.

## 4. Review Mandiri (Self-Review) dan Review Awal AI

> **Status reviewer sejawat:** tidak tersedia — repo dikerjakan mandiri dan
> tidak ada pasangan untuk review PR. Sebagai gantinya dilakukan **self-review**
> sebelum merge ditambah **review awal AI** yang diverifikasi. PR #2 di-merge
> sendiri oleh pemilik repo setelah CI hijau.

### 4.1 Self-review checklist

Checklist yang diperiksa sendiri pada PR #2 (`feat/login-validation`):

| No | Pemeriksaan | Hasil | Bukti |
| --- | --- | --- | --- |
| 1 | Kebenaran: email di-trim dan divalidasi mengandung `@`, password minimal 6 karakter | Sesuai | `lib/features/auth/domain/usecases/login.dart` |
| 2 | Tidak ada duplikasi aturan bisnis di data layer | Sesuai | `auth_repository_impl.dart` tidak lagi memvalidasi |
| 3 | Dependency rule: domain bebas Flutter/Dio/Firebase | Sesuai | Grep domain 0 hasil |
| 4 | Presentation tidak mengakses data mentah | Sesuai | Grep presentation 0 hasil |
| 5 | Error path diuji (email invalid, password pendek) | Sesuai | `test/login_test.dart` (3 test) |
| 6 | Widget test deterministik (tidak bergantung plugin) | Sesuai | Fake `TokenStore` di `test/widget_test.dart` |
| 7 | Format, analyze, test hijau | Sesuai | Tabel bagian 5 dan `screenshots/flutter-analyze-test.png` |
| 8 | PR kecil satu tujuan (< 300 baris) | Sesuai | Diff PR #2 hanya 4 file |
| 9 | Tidak ada secret/credential di perubahan | Sesuai | Tidak ada token/API key ditambah |

### 4.2 Review awal AI

Review awal AI (5 temuan, verifikasi, keputusan) ada di
[`ai-review-vs-keputusan.md`](ai-review-vs-keputusan.md). Ringkasan:

- 2 temuan kebenaran: duplikasi validasi dan pesan error exception mentah.
- 1 temuan arsitektur: detail pengumuman memanggil repository langsung.
- 1 temuan test: widget test butuh fake `TokenStore`; test trim email belum ada.
- 1 saran keterbacaan/UX: pesan error `Gagal memuat: $err`.

Keterbatasan: karena tidak ada reviewer manusia, review ini tidak memenuhi
syarat "minimal 1 PR direview pasangan". Hal tersebut dicatat apa adanya di
README.

## 5. Pemeriksaan Mesin

Dijalankan dari `08-week-8-mid-project-review` pada branch
`feat/login-validation`:

| Perintah | Hasil |
| --- | --- |
| `dart format --output=none --set-exit-if-changed .` | Lulus, exit 0 |
| `flutter analyze` | `No issues found!` |
| `flutter test` | `All tests passed!` (11 test) |
| Grep sterilitas presentation | 0 hasil |
| Grep sterilitas domain | 0 hasil |
| Grep instansiasi manual di presentation | 0 hasil |

## 6. Checklist Kesiapan Tengah Semester

- [x] Struktur feature-first terbukti (tiga grep sterilitas Minggu 7 nol hasil).
- [x] `flutter analyze` bersih.
- [x] `dart format --set-exit-if-changed` lulus.
- [x] `flutter test` hijau (11 test).
- [x] Commit kecil dengan pesan konvensional (`feat(auth): ...`).
- [x] CI workflow siap di `.github/workflows/ci.yml`.
- [x] README Minggu 8 memuat status, cara menjalankan, dan hasil.
- [x] Issue #1 dan PR #2 dibuat di GitHub.
- [x] CI hijau pada PR #2 (`screenshots/ci-action.png`).
- [x] PR #2 di-merge ke `develop` (commit `8f789aa`).
- [x] Review mandiri (self-review) dan review awal AI terdokumentasi.
- [x] Screenshot `flutter-analyze-test.png`, `issue.png`, `ci-action.png` tersedia.
- [ ] Screenshot `app-login-validation.png` diambil pengguna.
- [ ] Issue #1 ditutup manual di GitHub.
- [ ] Review sejawat manusia (tidak tersedia; diganti self-review + review AI).

## 7. Peta Issue / PR

| Item | Status | Tautan |
| --- | --- | --- |
| Issue #1 validasi login | Dibuat (masih open) | https://github.com/rsyadipras/244107020153-mobile-course/issues/1 |
| PR #2 `feat/login-validation` | Merged ke `develop` (commit `8f789aa`) | https://github.com/rsyadipras/244107020153-mobile-course/pull/2 |
| CI workflow | Hijau pada PR #2 | `.github/workflows/ci.yml`, bukti `screenshots/ci-action.png` |
| Review | Mandiri (self-review) + review awal AI (tidak ada reviewer sejawat) | Bagian 4 di dokumen ini dan `docs/ai-review-vs-keputusan.md` |

> Catatan: issue #1 belum tertutup otomatis meski PR memuat `Closes #1`.
> Tutup manual di GitHub setelah verifikasi. Tidak ada reviewer sejawat yang
> tersedia sehingga review dilakukan mandiri (self-review) dan dibantu review
> awal AI yang telah diverifikasi.
