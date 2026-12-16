# Laporan CI/CD & Automation (Week 13)

**Project:** Campus Notify  
**Author:** Risky Adi Prasetya (244107020153)  
**Tanggal:** 17 Desember 2026

## 1. Ringkasan

Pipeline CI/CD telah ditambahkan ke repository menggunakan **GitHub Actions**. Workflow otomatis menjalankan pemeriksaan format, analisis statis, pengujian, dan build aplikasi Android (APK & AAB) setiap kali ada push atau pull request ke branch `develop` atau `main`.

| Komponen | Detail |
| --- | --- |
| **Platform CI/CD** | GitHub Actions |
| **Workflow file** | `.github/workflows/flutter-ci.yml` |
| **Trigger** | `push`, `pull_request` (branch: `develop`, `main`), `workflow_dispatch` |
| **Runner** | `ubuntu-latest` |
| **Flutter channel** | `stable` |
| **Artifact** | APK & AAB (retention: 7 hari) |

## 2. Alur CI/CD

```
1. Commit/PR → GitHub repository
2. GitHub Actions runner menyiapkan Flutter SDK stable
3. Jalankan flutter pub get (13-week-13-ci-cd-automation/)
4. Jalankan dart format --set-exit-if-changed (memastikan kode terformat)
5. Jalankan flutter analyze --fatal-infos (deteksi error & warning)
6. Jalankan flutter test --coverage (44 test harus lulus)
7. Build flutter build apk --release
8. Build flutter build appbundle --release
9. Upload APK & AAB sebagai artifact (actions/upload-artifact@v4)
10. ✅ Pipeline selesai → badge hijau / ❌ gagal → badge merah
```

Setiap langkah harus berhasil agar langkah berikutnya dijalankan. Jika salah satu langkah gagal, pipeline berhenti dan memberikan feedback error.

## 3. Workflow Configuration

File: `.github/workflows/flutter-ci.yml`

### Event Triggers

- **`push`**: setiap push ke branch `develop` atau `main`
- **`pull_request`**: setiap PR yang target branch `develop` atau `main`
- **`workflow_dispatch`**: manual trigger dari tab Actions (untuk testing atau re-run)

### Concurrency

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

Mencegah multiple run workflow untuk ref yang sama berjalan bersamaan. Run yang sedang berjalan akan dibatalkan jika ada push baru.

### Permissions

```yaml
permissions:
  contents: read
```

Hanya membaca kode repository (principle of least privilege). Tidak memberi akses write karena workflow ini hanya melakukan pemeriksaan dan build, tidak mengubah code atau membuat release.

### Steps Detail

| # | Step | Perintah | Tujuan |
| --- | --- | --- | --- |
| 1 | Checkout code | `actions/checkout@v4` | Ambil source code dari repository |
| 2 | Setup Flutter | `subosito/flutter-action@v2` | Install Flutter SDK stable di runner |
| 3 | Get dependencies | `flutter pub get` | Download semua package yang diperlukan |
| 4 | Check formatting | `dart format --output=none --set-exit-if-changed .` | Memastikan kode mengikuti Dart style guide |
| 5 | Analyze code | `flutter analyze --fatal-infos` | Static analysis, treat info sebagai error (strict) |
| 6 | Run tests | `flutter test --coverage` | Jalankan 44 unit+widget test, generate coverage |
| 7 | Build APK | `flutter build apk --release` | Build signed release APK untuk Android |
| 8 | Build AAB | `flutter build appbundle --release` | Build App Bundle (format distribusi Play Store) |
| 9 | Upload artifacts | `actions/upload-artifact@v4` | Simpan APK & AAB, dapat diunduh dari halaman run (7 hari) |

Semua step (kecuali checkout & setup) dijalankan dengan `working-directory: 13-week-13-ci-cd-automation` karena project berada di subfolder.

## 4. Versioning

### Semantic Versioning

Format: `MAJOR.MINOR.PATCH+BUILD`

- **MAJOR** (1): breaking changes, incompatible API
- **MINOR** (0): fitur baru, backward compatible
- **PATCH** (1): bug fixes, backward compatible
- **BUILD** (+2): build number, increment setiap build

**Current version:** `1.0.1+2`
- Version name: `1.0.1` (PATCH bump dari `1.0.0`)
- Build number: `2` (increment dari `1`)

### Version History (Week 13)

| Version | Build | Tanggal | Perubahan |
| --- | --- | --- | --- |
| `1.0.0+1` | 1 | 16 Des 2026 | Baseline dari Week 12 (testing & QA selesai) |
| `1.0.1+2` | 2 | 17 Des 2026 | Tambah CI/CD pipeline, minor doc update |

### Best Practices

- **Naikkan build number** setiap kali upload ke Play Store atau distribusi internal (meskipun version name sama).
- **Naikkan PATCH** untuk bug fixes kecil (1.0.0 → 1.0.1).
- **Naikkan MINOR** untuk fitur baru (1.0.1 → 1.1.0, reset PATCH ke 0, naikkan BUILD).
- **Naikkan MAJOR** untuk perubahan arsitektur/API yang tidak kompatibel (1.1.0 → 2.0.0).
- **Git tag** harus match dengan version (`v1.0.1`) untuk traceability.

## 5. Artifacts

### APK (Android Package)

- **Path:** `build/app/outputs/flutter-apk/app-release.apk`
- **Size:** ~50-70 MB (tergantung dependencies)
- **Use case:** Direct install untuk testing internal, distribusi di luar Play Store
- **Signing:** Debug/unsigned (untuk produksi perlu keystore signing)

### AAB (Android App Bundle)

- **Path:** `build/app/outputs/bundle/release/app-release.aab`
- **Size:** ~40-60 MB (lebih kecil dari APK karena dynamic delivery)
- **Use case:** Upload ke Google Play Store (format resmi untuk distribusi)
- **Signing:** Debug/unsigned (untuk produksi perlu keystore signing dengan `jarsigner`)

### Artifact Storage

- **Retention:** 7 hari (configurable di workflow: `retention-days: 7`)
- **Download:** Tab **Actions** → pilih workflow run → scroll ke **Artifacts** section
- **Naming:** `android-builds` (berisi APK & AAB dalam satu zip)

Artifact tidak otomatis ter-deploy ke Play Store. Ini hanya menyimpan build result untuk review dan testing manual.

## 6. Security & Secrets

### Secret Management

**Tidak ada secret yang disimpan di workflow ini** karena:
- Build adalah debug release (tidak ada production keystore)
- Tidak ada API key yang di-inject via `--dart-define` (API key Gemini disimpan user di device via secure storage)
- Tidak ada upload otomatis ke layanan eksternal

### Production Checklist (untuk rilis nyata)

1. **Keystore signing:**
   - Generate keystore production: `keytool -genkey -v -keystore campus-notify-release.jks ...`
   - Simpan keystore sebagai **GitHub Secret**: `KEYSTORE_FILE` (base64 encoded)
   - Simpan password sebagai Secret: `KEYSTORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`
   - Inject signing config di workflow menggunakan `echo ${{ secrets.KEYSTORE_FILE }} | base64 -d > android/app/keystore.jks`

2. **Environment variables:**
   - API base URL (jika ada backend real): simpan di Secret atau hardcode di kode (URL publik bukan rahasia)
   - Firebase config: `google-services.json` sudah di-commit (aman, hanya berisi config publik)

3. **Permissions:**
   - Jangan memberi `contents: write` tanpa alasan jelas
   - Jangan print secret ke log dengan `echo $SECRET` (akan ter-mask tapi tetap risk)

### Risk Assessment

| Risiko | Level | Mitigasi |
| --- | --- | --- |
| Keystore production bocor | **High** | Jangan commit keystore, gunakan GitHub Secret dengan rotation policy |
| API key ter-commit | **High** | API key Gemini disimpan di device (secure storage), tidak di build-time |
| Artifact di-download unauthorized | **Medium** | Artifact public untuk repo public; gunakan private repo untuk produksi |
| Workflow di-tamper (PR dari fork) | **Medium** | PR dari fork tidak mendapat akses ke Secrets (GitHub protection) |
| Build fail tidak terdeteksi | **Low** | Pipeline gagal → badge merah di README, notifikasi email otomatis |

## 7. Pemeriksaan Lokal vs CI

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

## 8. Monitoring & Troubleshooting

### Melihat Status Workflow

1. Buka repository di GitHub
2. Tab **Actions** → pilih workflow "Flutter CI"
3. Pilih run yang ingin dilihat (berdasarkan commit atau PR)
4. Klik job `test-and-build` untuk melihat log setiap step

### Troubleshooting Common Failures

| Error | Penyebab | Solusi |
| --- | --- | --- |
| `dart format` failed | Kode tidak terformat | Jalankan `dart format .` lokal, commit hasil format |
| `flutter analyze` failed | Error atau warning di kode | Perbaiki error, jalankan `flutter analyze` lokal sampai bersih |
| `flutter test` failed | Test gagal atau coverage turun | Debug test yang gagal, perbaiki kode, re-run test lokal |
| `flutter build apk` failed | Dependency conflict, gradle error | Cek `android/build.gradle.kts`, jalankan `flutter clean && flutter pub get` |
| Artifact upload failed | Path salah atau file tidak ada | Verifikasi path `build/app/outputs/...` sesuai struktur Flutter |

### Re-run Workflow

- Klik tombol **"Re-run jobs"** di halaman workflow run (jika failure karena transient error seperti network timeout)
- Atau trigger manual via **workflow_dispatch** (tab Actions → pilih workflow → "Run workflow")

### Hasil Run Aktual

| Run | Commit | Status | Catatan |
| --- | --- | --- | --- |
| [49925243014](https://github.com/rsyadipras/244107020153-mobile-course/actions/runs/49925243014) | `48a283f` | ❌ failure | Gagal di step **Check formatting** (7 file belum diformat), step setelahnya skipped |
| [49926268246](https://github.com/rsyadipras/244107020153-mobile-course/actions/runs/49926268246) | `88e90ea` | ✅ success | Semua step hijau, artifact `android-builds` (~74 MB) ter-upload |

**Analisis kegagalan pertama:** step `Check formatting` memakai `dart format --output=none --set-exit-if-changed .` yang hanya memeriksa (tidak menulis). Pemeriksaan lokal saat itu hanya mencakup folder `lib`, sehingga 4 file di `test/` dan beberapa file `lib/` yang berubah akibat perbaikan analyze belum terformat. Perbaikan: jalankan `dart format .` (menulis perubahan) lalu commit. Pipeline berikutnya lulus penuh — ini contoh nyata manfaat CI sebagai *quality gate*: masalah terdeteksi otomatis sebelum masuk ke branch utama.

## 9. Next Steps (Future Improvements)

1. **Code coverage upload:**
   - Gunakan `codecov/codecov-action` atau `coveralls` untuk track coverage history
   - Badge coverage di README

2. **Automated release:**
   - Workflow terpisah untuk tag `v*.*.*` yang upload ke Play Store via `fastlane`
   - Generate changelog dari commit messages

3. **Multiple environments:**
   - Build variant: dev, staging, production dengan `--dart-define`
   - Environment-specific Firebase projects

4. **Notification:**
   - Slack/Discord notification saat build fail
   - Email summary untuk weekly build statistics

5. **Caching:**
   - Cache `~/.pub-cache` untuk speed up `flutter pub get` (~30s faster)
   - Cache Gradle dependencies (~1-2 menit faster)

## 10. Referensi

- [GitHub Actions documentation](https://docs.github.com/actions)
- [Flutter CI/CD best practices](https://docs.flutter.dev/deployment/cd)
- [Semantic Versioning](https://semver.org/)
- [Android app signing](https://docs.flutter.dev/deployment/android#signing-the-app)
- [GitHub Secrets management](https://docs.github.com/actions/security-guides/using-secrets-in-github-actions)
