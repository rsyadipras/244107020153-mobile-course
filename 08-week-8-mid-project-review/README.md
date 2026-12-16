# Week 08 - Mid Project Review & Code Review

<p align="left">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Riverpod-2E7D32?style=for-the-badge" alt="Riverpod">
  <img src="https://img.shields.io/badge/Clean%20Architecture-1565C0?style=for-the-badge" alt="Clean Architecture">
  <img src="https://img.shields.io/badge/GitHub%20Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white" alt="GitHub Actions">
  <img src="https://img.shields.io/badge/Status-On%20Progress-yellow?style=for-the-badge" alt="Status">
</p>

> Dokumentasi praktikum Pemrograman Mobile — Minggu 8 (Mid Project Review & Code Review)

| Informasi | Detail |
| --- | --- |
| **Nama** | Risky Adi Prasetya |
| **NIM** | 244107020153 |
| **Program Studi** | Teknik Informatika |
| **Kelas** | TI-3E |
| **Project** | `campus_notify` (lanjutan Minggu 7) |

## Daftar Isi

- [Tujuan Pembelajaran](#tujuan-pembelajaran)
- [Tech Stack](#tech-stack)
- [Status Paruh Semester](#status-paruh-semester)
- [Peta Issue dan PR](#peta-issue-dan-pr)
- [Fitur Utama](#fitur-utama)
- [Struktur Project](#struktur-project)
- [Praktikum 1 — Audit Riwayat dan Branching](#praktikum-1--audit-riwayat-dan-branching)
- [Praktikum 2 — Commit Berkualitas dan PR Kecil](#praktikum-2--commit-berkualitas-dan-pr-kecil)
- [Praktikum 3 — Review, AI Review, dan Tindak Lanjut](#praktikum-3--review-ai-review-dan-tindak-lanjut)
- [Pemeriksaan Mesin dan CI](#pemeriksaan-mesin-dan-ci)
- [Cara Menjalankan](#cara-menjalankan)
- [Hasil dan Bukti](#hasil-dan-bukti)
- [Kendala dan Solusi](#kendala-dan-solusi)
- [Checklist Verifikasi Mandiri](#checklist-verifikasi-mandiri)
- [Refleksi](#refleksi)

---

## Tujuan Pembelajaran

Setelah menyelesaikan codelab ini, mahasiswa mampu:

- menjelaskan Git Flow dan strategi branching (`main`, `develop`, `feature/*`, `fix/*`);
- menulis commit dan Pull Request yang berkualitas dan mudah direview;
- melakukan peer code review yang konstruktif dengan checklist terstruktur;
- menjalankan static analysis dan formatter (`flutter analyze`, `dart format`) hingga bersih;
- menilai kesiapan project tengah semester dan menindaklanjuti hasil review;
- memverifikasi saran review dari AI sebelum diterapkan.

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
| CI | GitHub Actions (`flutter analyze`, `dart format`, `flutter test`) |
| Version Control | Git & GitHub |
| IDE | VS Code |
| Device | Smartphone/emulator Android |

## Status Paruh Semester

| Aspek | Status | Bukti |
| --- | --- | --- |
| Struktur feature-first | Selesai | Tiga grep sterilitas 0 hasil |
| `flutter analyze` | Bersih | `No issues found!` |
| `dart format` | Rapi | `dart format --output=none --set-exit-if-changed .` exit 0 |
| `flutter test` | Hijau | 11 test lulus |
| Commit kecil & jelas | Selesai (lokal) | `cc95be8`, `9d7348c` |
| Issue + PR kecil | Selesai | Issue #1, PR #2 merged ke `develop` |
| Review kode | Mandiri (self-review) + review awal AI | Tidak ada reviewer sejawat; self-review dan verifikasi AI terdokumentasi di `docs/review-checklist.md` dan `docs/ai-review-vs-keputusan.md` |
| CI workflow | Hijau | `.github/workflows/ci.yml`, bukti `screenshots/ci-action.png` |
| README + screenshot + cara jalan | Selesai | Screenshot analyze/test, issue, CI, dan aplikasi (`app-login-validation.jpeg`) tersedia |

## Peta Issue dan PR

| Item | Status | Tautan |
| --- | --- | --- |
| Issue validasi login | Ditutup (Done) | https://github.com/rsyadipras/244107020153-mobile-course/issues/1 |
| PR `feat/login-validation` | Merged ke `develop` (`8f789aa`) | https://github.com/rsyadipras/244107020153-mobile-course/pull/2 |
| CI | Hijau pada PR #2 | `.github/workflows/ci.yml` |

> Issue #1 sudah ditutup manual setelah verifikasi.

## Fitur Utama

- Login dengan email/password (mock) dan validasi domain di `Login` use case.
- Penyimpanan token aman dengan `flutter_secure_storage`.
- Routing dengan GoRouter dan guard login.
- Daftar dan detail pengumuman kampus.
- Notifikasi FCM foreground/background/terminated dengan deep link.
- CI GitHub Actions untuk format, analyze, dan test.

## Struktur Project

```text
08-week-8-mid-project-review/
├── README.md
├── docs/
│   ├── ai-prompt.md
│   ├── ai-output-awal.md
│   ├── ai-review-vs-keputusan.md
│   └── review-checklist.md
├── screenshots/
├── lib/
│   ├── core/
│   ├── features/
│   │   ├── auth/
│   │   │   ├── data/
│   │   │   ├── domain/
│   │   │   └── presentation/
│   │   └── announcements/
│   │       ├── data/
│   │       ├── domain/
│   │       └── presentation/
│   ├── messaging/
│   ├── main.dart
│   └── routes.dart
├── test/
└── pubspec.yaml
```

## Praktikum 1 — Audit Riwayat dan Branching

Perintah audit:

```bash
git log --oneline -15
git branch -a
git status
```

Hasil audit:

- Semua commit lama langsung ke `main` dan belum ada branch `develop`.
- Beberapa pesan commit belum memakai format `tipe(scope): deskripsi`.
- Belum ada issue/PR yang tercatat.
- Ada file lama layer-first yang tidak terpakai dan masih menghasilkan info analyze.

Tindak lanjut:

```bash
git checkout -b develop
git checkout -b feat/login-validation
```

Branch lokal yang dibuat:

```text
develop                -> integrasi mingguan
feat/login-validation  -> validasi login + test
```

Detail audit dan tabel perbaikan pesan commit ada di
[`docs/review-checklist.md`](docs/review-checklist.md).

## Praktikum 2 — Commit Berkualitas dan PR Kecil

Commit yang dibuat:

| Branch | Commit | Pesan |
| --- | --- | --- |
| `develop` | `cc95be8` | `chore(week8): siapkan project campus_notify dari minggu 7` |
| `feat/login-validation` | `9d7348c` | `feat(auth): validasi email dan password di use case login + test` |

Perubahan fitur pada PR:

- `Login` use case memvalidasi email (trim + mengandung `@`) dan password
  minimal 6 karakter.
- `AuthRepositoryImpl.login` tidak lagi menduplikasi validasi bisnis.
- `test/login_test.dart`: test trim email, email invalid, password pendek.
- `test/widget_test.dart`: fake `TokenStore` + test pesan validasi email.

Template PR lengkap (masalah, solusi, cara uji) tersedia di
[`docs/review-checklist.md`](docs/review-checklist.md).

## Praktikum 3 — Review, AI Review, dan Tindak Lanjut

Karena tidak ada reviewer sejawat, review dilakukan **mandiri (self-review)**
sebelum merge, dibantu review awal AI yang diverifikasi. Checklist
self-review (9 poin) dan keputusan tindak lanjut tercatat di
[`docs/review-checklist.md`](docs/review-checklist.md) bagian 4.

Prompt review AI dan output awal tersimpan di:

- [`docs/ai-prompt.md`](docs/ai-prompt.md)
- [`docs/ai-output-awal.md`](docs/ai-output-awal.md)
- [`docs/ai-review-vs-keputusan.md`](docs/ai-review-vs-keputusan.md)

Ringkasan keputusan:

| Temuan AI | Keputusan |
| --- | --- |
| Duplikasi validasi di use case & repository | Terima + refactor |
| Widget test butuh fake `TokenStore` | Terima |
| Test trim email/password pendek belum ada | Terima |
| Detail pengumuman langsung ke repository | Tolak (over-engineering, sesuai keputusan Minggu 7) |
| Pesan error `Exception:` ganda | Terima sebagai backlog terpisah |

## Pemeriksaan Mesin dan CI

Dijalankan dari folder `08-week-8-mid-project-review`:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Hasil:

| Perintah | Hasil |
| --- | --- |
| `dart format --output=none --set-exit-if-changed .` | Exit 0 |
| `flutter analyze` | `No issues found!` |
| `flutter test` | `All tests passed!` (11 test) |

CI workflow: `.github/workflows/ci.yml` (trigger `pull_request`, menjalankan
`flutter pub get`, `dart format`, `flutter analyze`, `flutter test` di folder
`08-week-8-mid-project-review`).

## Cara Menjalankan

```bash
# 1. Masuk ke folder project minggu 8
cd 08-week-8-mid-project-review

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

## Hasil dan Bukti

### Pemeriksaan mesin

<p align="center">
  <img src="screenshots/flutter-analyze-test.png" width="80%" alt="Hasil flutter analyze dan flutter test">
  <br>
  <i>Hasil <code>flutter analyze</code> (No issues found) dan <code>flutter test</code> (All tests passed).</i>
</p>

### Issue dan Pull Request

<p align="center">
  <img src="screenshots/issue.png" width="80%" alt="Issue #1 validasi login">
  <br>
  <i>Issue #1: Validasi email dan password login belum terpusat di use case.</i>
</p>

### CI GitHub Actions

<p align="center">
  <img src="screenshots/ci-action.png" width="80%" alt="CI hijau pada PR #2">
  <br>
  <i>Workflow <code>ci / verify (pull_request)</code> hijau pada PR #2.</i>
</p>

### Aplikasi Berjalan

<p align="center">
  <img src="screenshots/app-login-validation.jpeg" width="45%" alt="Pesan validasi email pada aplikasi">
  <br>
  <i>Halaman login menampilkan pesan <code>Masukkan email yang valid</code> setelah email tidak valid diisi.</i>
</p>

> **Catatan review:** tidak ada reviewer sejawat yang tersedia, sehingga review
> dilakukan mandiri (self-review) ditambah review awal AI yang diverifikasi.
> Karena itu tidak ada screenshot `pr-review.png` dari reviewer manusia; bukti
> review ada di `docs/review-checklist.md` dan `docs/ai-review-vs-keputusan.md`.

## Kendala dan Solusi

1. **Analyzer Flutter 3.50 melaporkan 7 info `deprecated_member_use` untuk
   `package:flutter/material.dart`.**
   - Solusi: migrasi import ke `package:material_ui/material_ui.dart` dan
     menambahkan dependency `material_ui` di `pubspec.yaml`.
2. **Widget test baru timeout karena `FlutterSecureStorage` asli dipanggil di
   test.**
   - Solusi: override `tokenStoreProvider` dengan fake `TokenStore` di test.
3. **File lama layer-first (`lib/data`, `lib/pages`, `lib/providers`) masih
   tertinggal dan tidak dipakai.**
   - Solusi: dihapus pada project Minggu 8 agar struktur feature-first bersih.

## Checklist Verifikasi Mandiri

- [x] Branch dari `develop`, commit kecil dengan format konvensional.
- [x] `flutter analyze` bersih.
- [x] `dart format --set-exit-if-changed .` rapi.
- [x] `flutter test` hijau.
- [x] Tabel usulan AI vs keputusan final terdokumentasi di `docs/`.
- [x] CI workflow tersedia.
- [x] Issue + PR kecil dibuat dan PR #2 di-merge ke `develop`.
- [x] CI hijau dan screenshot analyze/test, issue, CI tersedia.
- [x] Review kode dilakukan mandiri (self-review) + review awal AI (tidak ada reviewer sejawat).
- [x] Screenshot aplikasi (`app-login-validation.jpeg`) tersedia.

## Refleksi

1. **Apa beda LGTM buta dengan approve yang bertanggung jawab? Apa risikonya bagi tim?**
   - **Jawaban:** LGTM buta adalah menyetujui PR tanpa membaca kode, menjalankan
     test, atau memeriksa dampak. Approve yang bertanggung jawab berarti
     reviewer memeriksa kebenaran, arsitektur, dan test, lalu memberi keputusan
     berdasarkan bukti. Risiko LGTM buta bagi tim adalah bug, pelanggaran
     arsitektur, dan regresi lolos ke `develop`/`main` tanpa terdeteksi.

2. **Kapan komentar wajib berstatus request changes, dan kapan cukup saran?**
   - **Jawaban:** *Request changes* wajib ketika ada bug kebenaran, pelanggaran
     dependency rule, risiko keamanan, atau test penting yang gagal/kurang.
     Cukup saran ketika komentar bersifat peningkatan keterbacaan, optimasi
     kecil, atau ide yang bisa ditindaklanjuti terpisah tanpa memblokir merge.

3. **Bagian mana dari review AI yang Anda tolak atau sederhanakan, dan mengapa?**
   - **Jawaban:** Saran membuat `GetAnnouncementById` use case untuk detail
     pengumuman ditolak karena hanya wrapper CRUD satu baris tanpa aturan
     bisnis; sesuai keputusan Minggu 7 itu over-engineering. Perbaikan pesan
     error `Exception:` ganda disederhanakan menjadi backlog terpisah agar PR
     validasi login tetap satu tujuan.

4. **Satu hal konkret yang Anda perbaiki setelah review mandiri/AI — apa dampaknya?**
   - **Jawaban:** Karena tidak ada reviewer sejawat, review dilakukan mandiri
     dibantu review awal AI. Validasi email/password dipindahkan ke `Login` use
     case dan duplikasinya di `AuthRepositoryImpl` dihapus. Dampaknya aturan
     bisnis login hanya ada di domain, lebih mudah diuji dengan fake repository,
     dan widget test menjadi deterministik setelah `TokenStore` dioverride.
