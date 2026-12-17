# Week 14 - Deployment & Monitoring

<p align="left">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase">
  <img src="https://img.shields.io/badge/Crashlytics-FF6F00?style=for-the-badge" alt="Crashlytics">
  <img src="https://img.shields.io/badge/Status-Done-green?style=for-the-badge" alt="Status">
</p>

> Dokumentasi praktikum Pemrograman Mobile — Minggu 14 (Deployment & Monitoring)

| Informasi | Detail |
| --- | --- |
| **Nama** | Risky Adi Prasetya |
| **NIM** | 244107020153 |
| **Program Studi** | Teknik Informatika |
| **Kelas** | TI-3E |
| **Project** | `campus_notify` (lanjutan Minggu 13) |
| **Versi kandidat beta** | `1.0.2+3` |

## Daftar Isi

- [Tujuan Pembelajaran](#tujuan-pembelajaran)
- [Tech Stack](#tech-stack)
- [Alur Rilis Beta](#alur-rilis-beta)
- [Kandidat Rilis Beta](#kandidat-rilis-beta)
- [Crashlytics & Analytics](#crashlytics--analytics)
- [Kamus Event Analytics](#kamus-event-analytics)
- [Privasi & Keamanan Data](#privasi--keamanan-data)
- [Distribusi & Keterbatasan](#distribusi--keterbatasan)
- [Cara Menjalankan](#cara-menjalankan)
- [Hasil dan Bukti](#hasil-dan-bukti)
- [Kendala dan Solusi](#kendala-dan-solusi)
- [Checklist Verifikasi Mandiri](#checklist-verifikasi-mandiri)
- [Refleksi](#refleksi)
- [Referensi](#referensi)

---

## Tujuan Pembelajaran

Setelah menyelesaikan codelab ini, mahasiswa mampu:

- menjelaskan alur kandidat rilis hingga pengujian beta;
- menyiapkan versi aplikasi dan Android App Bundle (AAB) untuk pengujian internal;
- mengonfigurasi Firebase Crashlytics dan Analytics untuk pengujian;
- meninjau sinyal rilis dan menentukan tindak lanjut berdasarkan bukti;
- menggunakan AI secara bertanggung jawab saat menganalisis log.

## Tech Stack

| Komponen | Detail |
| --- | --- |
| Framework | Flutter 3.x & Dart 3.x |
| State management | flutter_riverpod |
| Routing | go_router |
| **Crash reporting** | **firebase_crashlytics 5.4.1** |
| **Analytics** | **firebase_analytics 12.6.1** |
| Firebase Core | firebase_core 4.15.2 |
| Plugin Gradle | `com.google.gms.google-services` 4.6.0, `com.google.firebase.crashlytics` 3.0.8 |
| Testing | flutter_test (45 test: 33 unit + 12 widget) |
| CI/CD | GitHub Actions (`flutter-ci-week14.yml`, JDK 21) |
| Version Control | Git & GitHub |

## Alur Rilis Beta

```
┌──────────────────────────────────────────────────────────────┐
│ 1. Kandidat rilis (commit + versi)                           │
│    version: 1.0.2+3  •  branch feat/deployment-monitoring    │
└───────────────────────────┬──────────────────────────────────┘
                            │
┌───────────────────────────▼──────────────────────────────────┐
│ 2. Pemeriksaan otomatis                                      │
│    dart format → flutter analyze --fatal-infos → flutter test│
└───────────────────────────┬──────────────────────────────────┘
                            │
┌───────────────────────────▼──────────────────────────────────┐
│ 3. Build AAB release                                         │
│    flutter build appbundle --release                         │
│    → build/app/outputs/bundle/release/app-release.aab        │
└───────────────────────────┬──────────────────────────────────┘
                            │
┌───────────────────────────▼──────────────────────────────────┐
│ 4. Distribusi testing (Play Console Internal / App Dist.)    │
│    ⚠️ belum dilakukan — akses & perangkat tidak tersedia     │
└───────────────────────────┬──────────────────────────────────┘
                            │
┌───────────────────────────▼──────────────────────────────────┐
│ 5. Monitoring pasca-rilis                                    │
│    Crashlytics (crash fatal/non-fatal) + Analytics (event)   │
│    → triage → tahan atau lanjutkan rollout                   │
└──────────────────────────────────────────────────────────────┘
```

## Kandidat Rilis Beta

| Item | Nilai |
| --- | --- |
| Version | `1.0.2+3` (versionName `1.0.2`, versionCode `3`) |
| Sebelumnya | `1.0.1+2` (Week 13) |
| Branch | `feat/deployment-monitoring` |
| Commit kandidat | `ff647cd` |
| AAB | `build/app/outputs/bundle/release/app-release.aab` (`51,1 MB` / `53.607.940` byte) |
| SHA-256 AAB | `d9bb330a2c2984c05d2a1407853c3e13025c787eed8e55140803b32b9aceb4a6` |
| Signing | Debug signing (bukan production keystore) |

### Perubahan dari versi sebelumnya

- Tambah `firebase_analytics` + `firebase_crashlytics`.
- Global error handler di `lib/main.dart` (`FlutterError.onError`, `PlatformDispatcher.instance.onError`).
- Lapisan abstraksi `Telemetry` di `lib/core/telemetry/` (pure Dart) + implementasi `FirebaseTelemetry`.
- Tombol **Masukan beta** di beranda (rating 1-5) → event `beta_feedback_sent`.
- Tap kartu pengumuman → event `announcement_opened`.
- Plugin Gradle Crashlytics + perbaikan deklarasi plugin google-services.
- Test baru: `test/beta_feedback_test.dart`.

## Crashlytics & Analytics

### Inisialisasi (`lib/main.dart`)

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await _configureMonitoring();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await initLocalNotifications();
  // ...
}

Future<void> _configureMonitoring() async {
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
}
```

### Abstraksi telemetri

```
lib/core/telemetry/
├── telemetry.dart             # abstract Telemetry + NoopTelemetry (pure Dart)
├── telemetry_events.dart      # konstanta nama event (pure Dart)
├── firebase_telemetry.dart    # FirebaseTelemetry (Analytics + Crashlytics)
└── telemetry_providers.dart   # telemetryProvider (Riverpod)
```

> Presentation tidak pernah memanggil Firebase langsung — hanya `ref.read(telemetryProvider)`. Di widget test, provider di-override dengan fake perekam event sehingga tidak memerlukan Firebase.

### Gradle

- `android/settings.gradle.kts` — deklarasi **kedua** plugin (`apply false`):
  ```kotlin
  id("com.google.gms.google-services") version "4.6.0" apply false
  id("com.google.firebase.crashlytics") version "3.0.8" apply false
  ```
- `android/app/build.gradle.kts` — apply google-services **sebelum** crashlytics:
  ```kotlin
  plugins {
      id("com.android.application")
      id("dev.flutter.flutter-gradle-plugin")
      id("com.google.gms.google-services")
      id("com.google.firebase.crashlytics")
  }
  ```

## Kamus Event Analytics

| Event | Trigger | Parameter | Tidak dikirim |
| --- | --- | --- | --- |
| `beta_feedback_sent` | Tekan **Kirim** pada dialog "Masukan beta" di beranda | `screen_name` = `'home'`, `rating` = `1..5` | Nama, email, NIM, API key, isi chat, teks bebas |
| `announcement_opened` | Tap kartu pengumuman di beranda | `source` = `'home'` | Judul/isi pengumuman, ID pengguna |

## Privasi & Keamanan Data

- Dialog beta **tanpa kolom teks bebas** — hanya 5 tombol bintang.
- `Telemetry` hanya menerima parameter kategorikal/angka; tidak ada email, token, atau ID pengguna.
- `google-services.json` **tidak di-commit** (sudah masuk `.gitignore` karena memuat API key klien Firebase). File disalin manual dari Firebase Console ke `android/app/` untuk build lokal, dan disuntikkan di CI dari secret `GOOGLE_SERVICES_JSON` (base64).
- Tidak ada keystore/password/token di repository maupun log.
- `--dart-define` yang terkompilasi ke aplikasi **bukan** tempat menyimpan secret; API key Gemini tetap di secure storage perangkat.

## Distribusi & Keterbatasan

**Status: belum didistribusikan.** Play Console Internal testing dan Firebase App Distribution belum dapat dipakai karena:

| Kebutuhan | Status |
| --- | --- |
| Akses Google Play Console | ❌ tidak tersedia |
| Firebase App Distribution (project/tester) | ❌ belum dikonfigurasi |
| Perangkat Android / emulator | ❌ tidak tersedia (`flutter devices` hanya Windows, Chrome, Edge) |
| AAB release lokal | ✅ tersedia (`51,1 MB`) |

Sesuai jobsheet, **tidak ada bukti dashboard/distribusi yang dibuat-buat**. Detail demonstrasi alternatif, langkah distribusi saat akses tersedia, dan checklist bukti ada di [`docs/release-report.md`](docs/release-report.md).

## Cara Menjalankan

```bash
cd 14-week-14-deployment-monitoring

# Prasyarat: JDK 21 (AGP 9 menjalankan lint dengan API JDK 21).
# Contoh di Windows: set JAVA_HOME ke JDK 21 sebelum build.
# export JAVA_HOME="C:/Program Files/Microsoft/jdk-21.0.13.103-hotspot"

# 0. Salin google-services.json dari Firebase Console ke android/app/
#    (file ini di-.gitignore dan tidak ada di repository).

# 1. Ambil dependency
flutter pub get

# 2. Pemeriksaan kandidat rilis
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test

# 3. Build AAB release
flutter build appbundle --release
# → build/app/outputs/bundle/release/app-release.aab
```

Setelah akses Play Console / Firebase App Distribution tersedia:

1. Upload `app-release.aab` ke **Internal testing** (atau App Distribution).
2. Undang tester, catat versi `1.0.2+3` + commit.
3. Minta tester menguji alur: login → daftar pengumuman → detail → chat AI → **Masukan beta**.
4. Verifikasi event `beta_feedback_sent` & error uji muncul di dashboard Firebase.

## Hasil dan Bukti

### Pemeriksaan lokal (commit kandidat `ff647cd`)

| Pemeriksaan | Perintah | Hasil |
| --- | --- | --- |
| Format | `dart format --output=none --set-exit-if-changed .` | ✅ 0 changed |
| Analyze | `flutter analyze --fatal-infos` | ✅ No issues found |
| Test | `flutter test` | ✅ 45 passed (33 unit + 12 widget) |
| Build AAB | `flutter build appbundle --release` | ✅ sukses dalam 1133,3 dtk, `51,1 MB` (SHA-256 `d9bb330a…eb4a6`) |

### CI Week 14

Workflow: `.github/workflows/flutter-ci-week14.yml`

| Item | Detail |
| --- | --- |
| Trigger | `push`/`pull_request` ke `develop` & `main` (path `14-week-14-deployment-monitoring/**`) + `workflow_dispatch` |
| Runner | `ubuntu-latest` + JDK 21 (Temurin) + Flutter stable |
| Langkah | `flutter pub get` → format check → `flutter analyze --fatal-infos` → `flutter test` → siapkan `google-services.json` dari secret → build APK → build AAB |
| Artifact | `week14-beta-candidate` (APK + AAB, retention 7 hari) |
| Secret | `GOOGLE_SERVICES_JSON` (base64 isi `google-services.json`); jika belum diatur, langkah build release dilewati dengan warning |

> Catatan: JDK 21 wajib karena lint AGP 9 memakai API JDK 21 (lihat Kendala #2).

| Run CI terakhir | Hasil |
| --- | --- |
| Run `49942447747` — commit `05a25aa` (merge `feat/deployment-monitoring` ke `develop`) | ✅ success |

### Yang dapat diverifikasi dari repo

- `test/beta_feedback_test.dart` — membuktikan event `beta_feedback_sent` dikirim dengan `{screen_name: 'home', rating: 4}` dan tombol kirim nonaktif sebelum rating dipilih.
- `lib/main.dart` — global error handler Crashlytics.
- `lib/core/telemetry/` — abstraksi & event dictionary.
- `docs/release-report.md` — laporan lengkap (distribusi, temuan, keputusan, rencana monitoring, penggunaan AI).

### Yang belum dapat diverifikasi (keterbatasan)

- ❌ Dashboard Firebase Analytics / Crashlytics (tidak ada akses akun).
- ❌ Instalasi & uji alur di perangkat Android (tidak ada perangkat/emulator).
- ❌ Bukti distribusi Play Console / App Distribution.

> **Catatan bukti:** screenshot tidak disertakan pada repo ini; seluruh angka di atas berasal dari output perintah lokal yang dijalankan pada commit kandidat.

## Kendala dan Solusi

1. **Build AAB gagal: `Could not create task ':app:uploadCrashlyticsMappingFileRelease' > Google-Services plugin not found.`**
   - **Analisis:** stack trace menunjukkan `AppIdFetcher.getGoogleServicesAppId` menangkap `NoClassDefFoundError` untuk `com.google.gms.googleservices.GoogleServicesTask`. Task `processReleaseGoogleServices` sebenarnya ada (dicek lewat `tasks.names`), tetapi class plugin google-services tidak terlihat oleh classloader plugin Crashlytics karena google-services dideklarasikan di `android/build.gradle.kts` sedangkan Crashlytics di `android/settings.gradle.kts`.
   - **Solusi:** pindahkan deklarasi `com.google.gms.google-services` (versi `4.6.0`) ke blok `plugins` `android/settings.gradle.kts` bersama Crashlytics, hapus blok `plugins` di `android/build.gradle.kts`. Build AAB sukses.
   - **Pelajaran:** plugin Gradle yang saling membutuhkan class (google-services ↔ Crashlytics) harus dideklarasikan di file yang sama agar berbagi classloader.

2. **Build AAB gagal di `:firebase_core:lintVitalAnalyzeRelease` dengan `NoSuchMethodError: java.util.List.removeLast()`.**
   - **Penyebab:** AGP 9.3.1 menjalankan lint yang memakai API JDK 21, sementara `JAVA_HOME` lokal masih JDK 17.
   - **Solusi:** instal Microsoft OpenJDK 21 dan jalankan build dengan `JAVA_HOME` ke JDK 21. Workflow CI Week 14 juga menambahkan `actions/setup-java@v4` (Temurin 21) untuk alasan yang sama.
   - **Bukti:** setelah `JAVA_HOME` diarahkan ke JDK 21, `flutter build appbundle --release` sukses.

3. **Peringatan Flutter: `firebase_analytics`, `firebase_core`, `firebase_crashlytics` masih menerapkan Kotlin Gradle Plugin (KGP).**
   - **Dampak:** versi Flutter berikutnya berpotensi gagal build jika plugin belum migrasi ke Built-in Kotlin.
   - **Solusi saat ini:** build masih sukses di Flutter 3.50.0; pantau rilis plugin Firebase dan upgrade. Workflow CI memakai `channel: stable` (lihat catatan risiko di `docs/release-report.md`).

4. **Tidak ada akses Play Console/Firebase App Distribution dan perangkat Android.**
   - **Solusi:** demonstrasikan kandidat rilis lewat build AAB lokal + test event + dokumentasi langkah distribusi; keterbatasan dicatat jujur di laporan (tidak mengarang bukti dashboard).

5. **Widget test tidak boleh menyentuh Firebase.**
   - **Solusi:** abstraksi `Telemetry` + override `telemetryProvider` dengan fake perekam event di test (pola yang sama seperti repository fake pada test lain).

## Checklist Verifikasi Mandiri

- [x] Kandidat beta dengan versi `1.0.2+3`, commit, AAB, dan hasil pemeriksaan tercatat.
- [x] Pemeriksaan lokal lulus: format, analyze `--fatal-infos`, 45 test.
- [x] AAB release berhasil dibangun (`flutter build appbundle --release`).
- [x] Firebase Crashlytics dikonfigurasi (dependency, Gradle plugin, global error handler).
- [x] Firebase Analytics dikonfigurasi + 2 event non-sensitif terdokumentasi.
- [x] Test event `beta_feedback_sent` lulus dan membuktikan tidak ada data pribadi terkirim.
- [x] `docs/release-report.md` dibuat (bukti, hasil uji, temuan, dampak, keputusan, langkah berikutnya, penggunaan AI).
- [x] Workflow CI Week 14 ditambahkan (JDK 21, format, analyze, 45 test, build APK & AAB, artifact).
- [x] README menjelaskan alur rilis beta, konfigurasi, kamus event, privasi, cara menjalankan, refleksi.
- [ ] Distribusi ke Internal testing / Firebase App Distribution (belum — akses & perangkat tidak tersedia, didokumentasikan).
- [ ] Verifikasi dashboard Crashlytics/Analytics (belum — tidak ada akses akun).
- [ ] Screenshot (dilewati; bukti berupa output perintah lokal & laporan).

## Refleksi

1. **Bukti apa yang diperlukan sebelum memperluas distribusi beta?**

   **Jawaban:** Sebelum memperluas dari internal testing ke audiens lebih besar, saya butuh bukti yang cukup kuat bahwa rilis tidak merusak alur utama:
   
   a. **Crash-free users & sessions dari Crashlytics** — minimal ≥ 99% crash-free users dan ≥ 99,5% crash-free sessions selama periode pengamatan (mis. 24–48 jam). Ini angka agregat, bukan bukti tunggal, jadi harus dicek bersama stack trace.
   
   b. **Tidak ada issue baru yang menyentuh alur utama** — login, daftar pengumuman, detail pengumuman, chat AI, dan masukan beta harus bebas crash fatal. Jika ada issue di alur utama, ekspansi ditahan dulu.
   
   c. **Bukti instalasi & penyelesaian alur oleh tester** — tester benar-benar menginstal build `1.0.2+3` di perangkatnya dan menyelesaikan alur utama, dengan catatan versi/build, perangkat, OS, langkah, hasil diharapkan vs aktual.
   
   d. **Sinyal Analytics** — event `beta_feedback_sent` dan `announcement_opened` masuk dengan versi aplikasi yang benar, artinya build beta terpasang dan dipakai; rating beta rata-rata ≥ 3 sebagai indikasi UX tidak menurun.
   
   e. **Perbandingan dengan versi sebelumnya** — apakah crash rate/issue baru meningkat dibanding `1.0.1+2`? Jika ya, tahan dan investigasi.
   
   f. **Kelengkapan rilis** — release notes, signing, dan versioning (`1.0.2+3`) sudah benar dan dapat ditelusuri ke commit.
   
   Tanpa bukti-bukti ini (terutama data dashboard dan instalasi perangkat nyata), ekspansi distribusi **tidak boleh** dilakukan — dan itulah kondisi saat ini.

2. **Bagaimana Anda memutuskan untuk menahan atau melanjutkan rilis?**

   **Jawaban:** Saya memakai ambang dan aturan yang ditulis di `docs/release-report.md` Bagian 7-8:
   
   - **Tahan (hold) / rollback** jika: ada crash fatal di alur utama; crash-free users < 99%; ada bug data/keamanan; atau tester melaporkan blocker yang terverifikasi. Tindakan: hentikan rollout di Play Console (**Halt rollout**) atau tarik build dari App Distribution, dokumentasikan alasan + bukti + penanggung jawab, perbaiki, lalu unggah build dengan build number lebih tinggi (`1.0.3+4`) karena versionCode tidak dapat dipakai ulang.
   - **Lanjutkan** jika: semua pemeriksaan lulus (format, analyze, 45 test, build AAB), sinyal Crashlytics stabil di bawah ambang, tidak ada issue baru di alur utama, dan tester menyelesaikan alur utama tanpa masalah.
   - **Keputusan saat ini:** kandidat `1.0.2+3` **lulus pemeriksaan lokal** tetapi distribusi dan monitoring belum bisa diverifikasi (tidak ada akses Play Console/Firebase dan tidak ada perangkat Android). Maka keputusan yang jujur adalah: **layak lanjut ke internal testing begitu akses tersedia, tetapi ekspansi lebih luas ditahan** sampai bukti dashboard dan perangkat nyata terkumpul.
   
   Prinsipnya: keputusan berdasarkan bukti (stack trace, metrik agregat, laporan tester), bukan berdasarkan asumsi "di lokal saya berhasil".

3. **Data apa yang tidak perlu dikirim ke layanan monitoring?**

   **Jawaban:** Prinsipnya: kirim hanya sinyal teknis/agregat yang diperlukan untuk diagnosis dan evaluasi, **bukan** data yang bisa mengidentifikasi atau merugikan pengguna:
   
   a. **Identitas pribadi:** nama, email, NIM, nomor HP, alamat — tidak perlu untuk Analytics/Crashlytics.
   
   b. **Kredensial:** API key Gemini, token FCM/sesi, password, isi secure storage — tidak boleh muncul di log, event, atau laporan crash.
   
   c. **Isi konten pengguna:** isi chat dengan AI, pertanyaan pengguna, judul/isi pengumuman yang dibuka, isi formulir masukan. Untuk beta feedback, cukup rating 1-5 dan nama layar (`screen_name`) — karena itu dialog beta sengaja dibuat **tanpa kolom teks bebas**.
   
   d. **Payload sensitif di log:** URL privat, header Authorization, body request/response, stack trace yang memuat nilai variabel sensitif — harus disaring sebelum dikirim ke Crashlytics maupun ke AI untuk dianalisis.
   
   e. **Pengenal perangkat yang tidak diperlukan:** advertising ID, IMEI, atau ID pengguna internal — tidak dipakai di event/analytics aplikasi ini.
   
   Yang tetap dikirim: nama event kategorikal (`beta_feedback_sent`, `announcement_opened`), parameter kategorikal/angka (`screen_name`, `rating`, `source`), versi aplikasi, stack trace teknis, dan agregat crash-free. Data yang dikirim ke AI untuk analisis log juga harus disamarkan dulu (path pengguna, token, email dihapus) seperti yang dilakukan saat mendiagnosis error Gradle di Week 14 ini.

## Referensi

- [Flutter: Build and release an Android app](https://docs.flutter.dev/deployment/android)
- [Google Play: Internal testing](https://support.google.com/googleplay/android-developer/answer/9845334)
- [Firebase Crashlytics for Flutter](https://firebase.google.com/docs/crashlytics/flutter/get-started)
- [Firebase Analytics for Flutter](https://firebase.google.com/docs/analytics/get-started?platform=flutter)
- [Firebase App Distribution](https://firebase.google.com/docs/app-distribution)
- [Google Services plugin & google-services.json](https://firebase.google.com/docs/android/google-services-plugin-and-file)
- [Semantic Versioning](https://semver.org/)
