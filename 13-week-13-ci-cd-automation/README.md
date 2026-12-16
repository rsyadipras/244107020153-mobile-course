# Week 13 - CI/CD & Automation

<p align="left">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/GitHub%20Actions-2088FF?style=for-the-badge&logo=github-actions&logoColor=white" alt="GitHub Actions">
  <img src="https://img.shields.io/badge/CI%2FCD-00D26A?style=for-the-badge" alt="CI/CD">
  <img src="https://img.shields.io/badge/Status-Done-green?style=for-the-badge" alt="Status">
</p>

> Dokumentasi praktikum Pemrograman Mobile — Minggu 13 (CI/CD & Automation)

| Informasi | Detail |
| --- | --- |
| **Nama** | Risky Adi Prasetya |
| **NIM** | 244107020153 |
| **Program Studi** | Teknik Informatika |
| **Kelas** | TI-3E |
| **Project** | `campus_notify` (lanjutan Minggu 12) |

## Daftar Isi

- [Tujuan Pembelajaran](#tujuan-pembelajaran)
- [Tech Stack](#tech-stack)
- [Pipeline CI/CD](#pipeline-cicd)
- [Workflow Configuration](#workflow-configuration)
- [Versioning](#versioning)
- [Artifacts](#artifacts)
- [Security & Secrets](#security--secrets)
- [Pemeriksaan Lokal](#pemeriksaan-lokal)
- [Cara Menjalankan](#cara-menjalankan)
- [Hasil dan Bukti](#hasil-dan-bukti)
- [Kendala dan Solusi](#kendala-dan-solusi)
- [Checklist Verifikasi Mandiri](#checklist-verifikasi-mandiri)
- [Refleksi](#refleksi)

---

## Tujuan Pembelajaran

Setelah menyelesaikan codelab ini, mahasiswa mampu:

- menjelaskan alur CI/CD dari commit hingga artefak aplikasi;
- membuat workflow untuk format, analisis, test, dan build Android;
- menyimpan APK/AAB sebagai artefak yang dapat ditinjau;
- menggunakan versioning dan memahami batasan penyimpanan secret.

## Tech Stack

| Komponen | Detail |
| --- | --- |
| Framework | Flutter 3.x & Dart 3.x |
| State management | flutter_riverpod |
| Routing | go_router |
| Testing | flutter_test, integration_test |
| **CI/CD Platform** | **GitHub Actions** |
| **Runner** | **ubuntu-latest** |
| **Workflow trigger** | **push, pull_request, workflow_dispatch** |
| **Build output** | **APK & AAB (Android)** |
| **Artifact storage** | **GitHub Actions artifacts (7 days retention)** |
| Version Control | Git & GitHub |
| IDE | VS Code |

## Pipeline CI/CD

Workflow otomatis berjalan pada setiap push atau pull request ke branch `develop` atau `main`:

```
┌─────────────────────────────────────────────────────────────┐
│  1. Trigger (push/PR)                                       │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│  2. Setup Runner (ubuntu-latest)                            │
│     - Checkout code (actions/checkout@v4)                   │
│     - Install Flutter stable (subosito/flutter-action@v2)   │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│  3. Dependencies (flutter pub get)                          │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│  4. Format Check (dart format --set-exit-if-changed)        │
│     ❌ Gagal jika kode tidak terformat                       │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│  5. Static Analysis (flutter analyze --fatal-infos)         │
│     ❌ Gagal jika ada error/warning/info                     │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│  6. Run Tests (flutter test --coverage)                     │
│     ❌ Gagal jika ada test yang tidak lulus                  │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│  7. Build APK (flutter build apk --release)                 │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│  8. Build AAB (flutter build appbundle --release)           │
└────────────────────┬────────────────────────────────────────┘
                     │
┌────────────────────▼────────────────────────────────────────┐
│  9. Upload Artifacts (actions/upload-artifact@v4)           │
│     - app-release.apk                                       │
│     - app-release.aab                                       │
│     - Retention: 7 hari                                     │
└────────────────────┬────────────────────────────────────────┘
                     │
                     ▼
              ✅ Pipeline Success
```

Setiap langkah harus berhasil agar pipeline dilanjutkan. Jika salah satu gagal, pipeline berhenti dan memberikan feedback error.

## Workflow Configuration

### File: `.github/workflows/flutter-ci.yml`

```yaml
name: Flutter CI

on:
  push:
    branches: [develop, main]
  pull_request:
    branches: [develop, main]
  workflow_dispatch:

permissions:
  contents: read

concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  test-and-build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      
      - name: Get dependencies
        run: flutter pub get
        working-directory: 13-week-13-ci-cd-automation
      
      - name: Check formatting
        run: dart format --output=none --set-exit-if-changed .
        working-directory: 13-week-13-ci-cd-automation
      
      - name: Analyze code
        run: flutter analyze --fatal-infos
        working-directory: 13-week-13-ci-cd-automation
      
      - name: Run tests with coverage
        run: flutter test --coverage
        working-directory: 13-week-13-ci-cd-automation
      
      - name: Build APK
        run: flutter build apk --release
        working-directory: 13-week-13-ci-cd-automation
      
      - name: Build App Bundle
        run: flutter build appbundle --release
        working-directory: 13-week-13-ci-cd-automation
      
      - name: Upload artifacts
        uses: actions/upload-artifact@v4
        with:
          name: android-builds
          path: |
            13-week-13-ci-cd-automation/build/app/outputs/flutter-apk/app-release.apk
            13-week-13-ci-cd-automation/build/app/outputs/bundle/release/app-release.aab
          if-no-files-found: error
          retention-days: 7
```

### Event Triggers

- **`push`**: setiap push ke branch `develop` atau `main`
- **`pull_request`**: setiap PR yang target branch `develop` atau `main`
- **`workflow_dispatch`**: manual trigger dari tab Actions (untuk testing atau re-run)

### Concurrency

Mencegah multiple run workflow untuk ref yang sama berjalan bersamaan. Run yang sedang berjalan akan dibatalkan jika ada push baru ke ref yang sama.

### Permissions

`contents: read` — hanya membaca kode repository (principle of least privilege). Pipeline ini tidak mengubah code atau membuat release, sehingga tidak perlu akses write.

## Versioning

### Semantic Versioning: `MAJOR.MINOR.PATCH+BUILD`

```
1.0.1+2
│ │ │  │
│ │ │  └─ Build number (increment setiap build)
│ │ └──── Patch version (bug fixes, backward compatible)
│ └─────── Minor version (new features, backward compatible)
└────────── Major version (breaking changes, incompatible API)
```

**Current version:** `1.0.1+2`

| Version | Build | Tanggal | Perubahan |
| --- | --- | --- | --- |
| `1.0.0+1` | 1 | 16 Des 2026 | Baseline dari Week 12 (testing & QA selesai) |
| `1.0.1+2` | 2 | 17 Des 2026 | Tambah CI/CD pipeline, fix analyze infos |

### Best Practices

- **Naikkan build number** setiap kali upload ke Play Store (meskipun version name sama).
- **Naikkan PATCH** (1.0.0 → 1.0.1) untuk bug fixes kecil.
- **Naikkan MINOR** (1.0.1 → 1.1.0) untuk fitur baru, reset PATCH ke 0.
- **Naikkan MAJOR** (1.1.0 → 2.0.0) untuk perubahan arsitektur/API yang tidak kompatibel.
- **Git tag** (`v1.0.1`) harus match dengan version untuk traceability.

## Artifacts

### APK (Android Package Kit)

- **Path:** `build/app/outputs/flutter-apk/app-release.apk`
- **Size:** ~50-70 MB
- **Use case:** Direct install untuk testing internal, distribusi di luar Play Store
- **Signing:** Debug signing (untuk produksi perlu keystore production)

### AAB (Android App Bundle)

- **Path:** `build/app/outputs/bundle/release/app-release.aab`
- **Size:** ~40-60 MB (lebih kecil karena dynamic delivery)
- **Use case:** Upload ke Google Play Store (format resmi untuk distribusi)
- **Signing:** Debug signing (untuk produksi perlu keystore production dengan `jarsigner`)

### Download Artifacts

1. Buka tab **Actions** di repository GitHub
2. Pilih workflow run yang ingin dilihat
3. Scroll ke section **Artifacts**
4. Download `android-builds.zip` (berisi APK & AAB)
5. Extract dan install APK di device Android atau upload AAB ke Play Console

**Retention:** 7 hari (setelah itu artifact otomatis terhapus dari GitHub)

## Security & Secrets

### Current State (Debug Build)

Workflow ini **tidak menggunakan secret** karena:
- Build adalah debug release (tidak ada production keystore)
- Tidak ada API key yang di-inject via `--dart-define` (API key Gemini disimpan user di device via secure storage)
- Tidak ada upload otomatis ke layanan eksternal

### Production Checklist (untuk rilis nyata)

1. **Keystore signing:**
   - Generate keystore production: `keytool -genkey -v -keystore campus-notify-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias campus-notify`
   - Simpan keystore sebagai **GitHub Secret**: `KEYSTORE_FILE` (base64 encoded)
   - Simpan password sebagai Secret: `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`
   - Inject signing config di workflow menggunakan secrets

2. **Environment variables:**
   - API base URL (jika ada backend real): simpan di Secret atau hardcode di kode (URL publik bukan rahasia)
   - Firebase config: `google-services.json` sudah di-commit (aman, hanya berisi config publik)

3. **Permissions:**
   - Jangan memberi `contents: write` tanpa alasan jelas
   - Jangan print secret ke log dengan `echo $SECRET`

### Risk Assessment

| Risiko | Level | Mitigasi |
| --- | --- | --- |
| Keystore production bocor | High | Jangan commit keystore, gunakan GitHub Secret |
| API key ter-commit | High | API key Gemini disimpan di device (secure storage), bukan di build-time |
| Artifact di-download unauthorized | Medium | Artifact public untuk repo public; gunakan private repo untuk produksi |
| Workflow di-tamper (PR dari fork) | Medium | PR dari fork tidak mendapat akses ke Secrets (GitHub protection) |
| Build fail tidak terdeteksi | Low | Pipeline gagal → badge merah di README, notifikasi email otomatis |

## Pemeriksaan Lokal

Sebelum push, **wajib** jalankan pemeriksaan yang sama di lokal untuk menghindari pipeline failure:

```bash
cd 13-week-13-ci-cd-automation

# 1. Format
dart format --output=none --set-exit-if-changed .

# 2. Analyze
flutter analyze --fatal-infos

# 3. Test
flutter test --coverage

# 4. Build (opsional, untuk memastikan build berhasil)
flutter build apk --release
```

Jika salah satu perintah gagal, perbaiki sebelum commit/push.

## Cara Menjalankan

### Trigger Otomatis

Workflow akan berjalan otomatis saat:
- Push ke branch `develop` atau `main`
- Membuat pull request ke branch `develop` atau `main`

### Trigger Manual

1. Buka tab **Actions** di repository GitHub
2. Pilih workflow "Flutter CI"
3. Klik tombol **"Run workflow"**
4. Pilih branch yang ingin di-run
5. Klik **"Run workflow"** hijau

### Melihat Status Workflow

1. Buka repository di GitHub
2. Tab **Actions** → pilih workflow "Flutter CI"
3. Pilih run yang ingin dilihat (berdasarkan commit atau PR)
4. Klik job `test-and-build` untuk melihat log setiap step

### Re-run Workflow

- Klik tombol **"Re-run jobs"** di halaman workflow run (jika failure karena transient error seperti network timeout)

## Hasil dan Bukti

### Workflow Run

Workflow **Flutter CI** berhasil dijalankan pada branch `develop`:

| Item | Nilai |
| --- | --- |
| Commit | `88e90ea` — `fix(week13): apply dart format so CI formatting check passes` |
| Run URL | https://github.com/rsyadipras/244107020153-mobile-course/actions/runs/49926268246 |
| Status | ✅ **success** (semua step hijau) |

Hasil setiap step (dari GitHub Actions API):

| Step | Status |
| --- | --- |
| Set up job | ✅ success |
| actions/checkout@v4 | ✅ success |
| subosito/flutter-action@v2 | ✅ success |
| Get dependencies | ✅ success |
| Check formatting | ✅ success |
| Analyze code | ✅ success (0 issues) |
| Run tests with coverage | ✅ success (44 test) |
| Build APK | ✅ success |
| Build App Bundle | ✅ success |
| Upload artifacts | ✅ success |

> **Catatan bukti:** screenshot halaman workflow run tidak disertakan (dilewati). Verifikasi dapat dilakukan langsung melalui tautan run di atas; status tiap step dicatat pada tabel sebelumnya.

### Artifacts

Artifact berhasil ter-upload oleh step `Upload artifacts`:

| Item | Nilai |
| --- | --- |
| Nama artifact | `android-builds` |
| Ukuran | 77.817.782 byte (~74 MB, zip berisi APK + AAB) |
| Retention | 7 hari |

Isi artifact:
- `app-release.apk` — APK release untuk install langsung / testing internal
- `app-release.aab` — App Bundle untuk upload ke Play Store

> **Catatan bukti:** screenshot section Artifacts tidak disertakan (dilewati); nama, ukuran, dan isi artifact di atas dibaca dari GitHub Actions API.

### Commit History

```
88e90ea fix(week13): apply dart format so CI formatting check passes
48a283f Merge branch 'feat/ci-cd-automation' into develop
ac5d10b docs: update progress badge to week 13
bdd618a docs(week13): add CI/CD documentation and workflow guide
5ac4a27 fix(week13): resolve analyze infos and format for CI strict mode
19a7734 chore(week13): bump version to 1.0.1+2 for CI/CD demo
7ad33f6 feat(week13): add GitHub Actions CI/CD workflow
57fbe82 chore(week13): setup project campus_notify from week 12
```

## Kendala dan Solusi

1. **`flutter analyze --fatal-infos` gagal karena 4 info style (`prefer_initializing_formals`, `unnecessary_underscores`).**
   - Solusi: perbaiki dengan menggunakan initializing formal `this._keyRepository` dan ganti `_, __` dengan nama parameter eksplisit `previous, next` atau `context, state`.
   - Commit: `fix(week13): resolve analyze infos for CI strict mode`.

2. **Working directory harus eksplisit di setiap step karena project berada di subfolder `13-week-13-ci-cd-automation/`.**
   - Solusi: tambahkan `working-directory: 13-week-13-ci-cd-automation` di semua step kecuali checkout & setup Flutter.

3. **Artifact path harus menyertakan folder prefix karena runner berada di root repo.**
   - Solusi: gunakan path lengkap `13-week-13-ci-cd-automation/build/app/outputs/...` alih-alih path relatif.

4. **Workflow hanya trigger pada branch `develop` & `main`, jadi tidak berjalan saat masih di branch fitur.**
   - Solusi: merge ke `develop` lalu push; workflow otomatis berjalan pada commit merge.

5. **CI run pertama (`48a283f`) gagal di step `Check formatting` sehingga analyze, test, dan build ter-skip.**
   - **Penyebab:** `dart format --output=none --set-exit-if-changed .` hanya **memeriksa** format, tidak menuliskan perubahan. Saat itu 7 file masih belum terformat (`home_page.dart`, `gemini_chat_repository_impl.dart`, `chat_providers.dart`, `main.dart`, `ai_settings_page_widget_test.dart`, `mask_api_key_test.dart`, `save_ai_api_key_test.dart`), padahal pemeriksaan lokal sebelumnya hanya dijalankan pada folder `lib`.
   - **Solusi:** jalankan `dart format .` (tanpa `--output=none`) agar file benar-benar diformat, verifikasi ulang dengan `dart format --output=none --set-exit-if-changed .` (hasil `0 changed`, exit 0), lalu commit `fix(week13): apply dart format so CI formatting check passes`.
   - **Hasil:** run berikutnya (`88e90ea`) lulus di semua step.
   - **Pelajaran:** jalankan pemeriksaan format pada **seluruh project** (termasuk `test/`), dan gunakan perintah yang sama persis dengan CI.

6. **Log job GitHub Actions tidak bisa diunduh tanpa autentikasi admin.**
   - Solusi: gunakan GitHub REST API untuk membaca status run/job/step (`/actions/runs`, `/actions/runs/{id}/jobs`, `/actions/runs/{id}/artifacts`) sehingga bisa memastikan step mana yang gagal tanpa membuka log.

## Checklist Verifikasi Mandiri

- [x] Workflow file `.github/workflows/flutter-ci.yml` dibuat dengan format, analyze, test, build APK & AAB.
- [x] Event trigger: push & pull_request ke `develop` & `main`, plus `workflow_dispatch`.
- [x] Permissions: `contents: read` (principle of least privilege).
- [x] Concurrency: cancel-in-progress untuk menghindari duplicate runs.
- [x] Artifact upload: APK & AAB dengan retention 7 hari.
- [x] Versioning: `1.0.1+2` (semantic versioning dengan build number increment).
- [x] Pemeriksaan lokal: `dart format`, `flutter analyze --fatal-infos`, `flutter test` lulus.
- [x] Dokumentasi: `docs/ci-cd-report.md` lengkap dengan risk assessment & troubleshooting.
- [x] README menjelaskan pipeline, versioning, artifacts, security, cara menjalankan.
- [x] Refleksi 3 pertanyaan jobsheet dijawab.
- [x] Workflow berhasil dijalankan di GitHub Actions & semua step hijau (`88e90ea`).
- [x] Artifact `android-builds` (~74 MB) ter-upload dan dapat diunduh dari halaman run.
- [ ] Screenshot workflow run & artifacts download (dilewati; bukti berupa tautan run + data dari Actions API).

## Refleksi

1. **Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?**

   **Jawaban:** Pipeline CI menemukan masalah **sebelum merge** sehingga mencegah kode yang rusak masuk ke branch utama:
   
   - **Format yang tidak konsisten** (spasi, indentasi, trailing comma) → `dart format --set-exit-if-changed` mendeteksi dan menolak commit yang belum diformat, memaksa developer menjalankan `dart format .` lokal terlebih dahulu.
   - **Analyze errors & warnings** (unused imports, type errors, null safety violations) → `flutter analyze --fatal-infos` men-treat bahkan info kecil seperti `prefer_initializing_formals` atau `unnecessary_underscores` sebagai error, memastikan kode mengikuti best practices.
   - **Test regresi** (bug baru yang merusak test existing) → `flutter test` menjalankan 44 test unit+widget, langsung mendeteksi jika perubahan kode merusak logika/UI yang sudah teruji.
   - **Build failures** (dependency conflict, gradle error, missing asset) → `flutter build apk/appbundle` mendeteksi masalah kompilasi atau konfigurasi Android yang tidak terlihat saat `flutter run` di mode debug.
   
   Tanpa CI, masalah ini hanya terdeteksi saat review manual (bisa terlewat) atau saat merge sudah terjadi (terlambat, perlu revert). **CI membuat quality gate otomatis yang konsisten** — tidak ada "lupa jalankan test" atau "di device saya berhasil" yang lolos ke production.

2. **Informasi apa yang Anda butuhkan untuk menyelidiki build yang gagal?**

   **Jawaban:** Untuk troubleshooting build yang gagal, saya butuh:
   
   a. **Log lengkap per step** (dari GitHub Actions UI) → klik job yang gagal, lihat step mana yang error (format? analyze? test? build?), baca error message lengkap (line number, file, stack trace).
   
   b. **Commit SHA & branch** → untuk reproduce lokal dengan `git checkout <SHA>`, jalankan perintah yang sama yang gagal di CI (`flutter analyze`, `flutter test`, dll.).
   
   c. **Diff perubahan** (Files changed tab di PR) → untuk identifikasi apakah failure disebabkan oleh perubahan di PR ini atau masalah pre-existing yang baru ketahuan.
   
   d. **Environment context** (Flutter version, Dart version, dependencies) → workflow menggunakan Flutter `stable`, tapi kadang failure disebabkan oleh perbedaan versi SDK atau package. Log step "Setup Flutter" menunjukkan versi eksak yang dipakai.
   
   e. **Previous successful run** (untuk comparison) → jika build tiba-tiba gagal tanpa perubahan kode (transient error seperti network timeout, pub.dev down), bandingkan dengan run sebelumnya yang sukses untuk memastikan bukan masalah kode.
   
   f. **Artifact dari run sebelumnya** (jika build sempat berhasil sebagian) → misalnya analyze lulus tapi test gagal, download artifact untuk verifikasi manual apakah APK masih bisa diinstall meski test gagal.
   
   **Workflow log adalah sumber kebenaran** — semua perintah tercatat dengan output lengkap, berbeda dengan "di local saya berhasil" yang tidak reproducible.

3. **Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?**

   **Jawaban:** Meski CI otomatis, **rilis ke production tetap perlu human approval** untuk bagian-bagian ini:
   
   a. **Signing production keystore** — workflow ini menggunakan debug signing. Sebelum rilis ke Play Store, perlu inject production keystore (dari GitHub Secret) dan verifikasi signature valid. **Risk:** keystore yang salah/bocor bisa buat aplikasi tidak bisa diupdate.
   
   b. **Manual testing di device** — CI menjalankan test unit+widget (44 test), tapi **tidak menjalankan integration test** (butuh emulator/device) dan **tidak menguji di berbagai ukuran layar/OS version** (Pixel 5 vs Samsung Galaxy vs Oppo). Bug UI atau performa yang device-specific tidak terdeteksi CI. Perlu QA manual atau cloud testing (Firebase Test Lab).
   
   c. **Review changelog & version** — apakah version bump sudah benar (1.0.1 → 1.0.2 untuk patch, → 1.1.0 untuk fitur)? Apakah commit messages sudah jelas untuk user (changelog)?
   
   d. **Security audit** — apakah ada secret yang bocor di commit history? Apakah dependency baru punya CVE (vulnerability)? CI tidak menjalankan security scan otomatis.
   
   e. **Play Store metadata** — deskripsi aplikasi, screenshot, privacy policy, target audience. CI hanya menghasilkan APK/AAB, tidak mengurus konten Play Store.
   
   f. **Rollout strategy** — rilis langsung 100% user atau staged rollout (10% → 50% → 100%)? Jika ada bug kritis, perlu rollback cepat. Workflow ini **tidak deploy otomatis** — artifact hanya disimpan untuk review, bukan langsung ke Play Store.
   
   **Pipeline CI/CD yang ideal:** CI otomatis (format/analyze/test/build) → human approval → CD otomatis (upload ke Play Store internal track) → staged rollout dengan monitoring. Week 13 ini baru cover **CI only** (continuous integration), **CD** (continuous deployment) masih manual.

## Referensi

- [GitHub Actions documentation](https://docs.github.com/actions)
- [Flutter CI/CD best practices](https://docs.flutter.dev/deployment/cd)
- [Semantic Versioning](https://semver.org/)
- [Android app signing](https://docs.flutter.dev/deployment/android#signing-the-app)
- [GitHub Secrets management](https://docs.github.com/actions/security-guides/using-secrets-in-github-actions)
- [actions/checkout](https://github.com/actions/checkout)
- [subosito/flutter-action](https://github.com/subosito/flutter-action)
- [actions/upload-artifact](https://github.com/actions/upload-artifact)
