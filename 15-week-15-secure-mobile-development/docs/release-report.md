# Laporan Rilis Beta & Monitoring (Week 14)

**Project:** Campus Notify  
**Author:** Risky Adi Prasetya (244107020153)  
**Kelas:** TI-3E  
**Tanggal:** 17 Desember 2026

## 1. Ringkasan

Minggu 14 menyiapkan kandidat rilis beta `1.0.2+3` yang membawa dua kemampuan baru di atas build Week 13:

1. **Observability**: Firebase Crashlytics (pelaporan error fatal & non-fatal) dan Firebase Analytics (event non-sensitif).
2. **Beta feedback**: tombol "Masukan beta" di beranda yang mengirim rating 1-5 tanpa data pribadi.

| Komponen | Detail |
| --- | --- |
| **Version** | `1.0.2+3` (versionName `1.0.2`, versionCode `3`) |
| **Versi sebelumnya** | `1.0.1+2` (Week 13) |
| **Branch kandidat** | `feat/deployment-monitoring` |
| **Commit kandidat** | `ff647cd` |
| **AAB** | `build/app/outputs/bundle/release/app-release.aab` (`51,1 MB` / `53.607.940` byte) |
| **SHA-256 AAB** | `d9bb330a2c2984c05d2a1407853c3e13025c787eed8e55140803b32b9aceb4a6` |
| **Paket baru** | `firebase_crashlytics 5.4.1`, `firebase_analytics 12.6.1` |
| **Plugin Gradle** | `com.google.gms.google-services 4.6.0`, `com.google.firebase.crashlytics 3.0.8` |
| **Status distribusi** | **Belum didistribusikan** (lihat Bagian 2 — keterbatasan akses) |

## 2. Kandidat Rilis Beta

### Perubahan dari `1.0.1+2`

| Area | Perubahan |
| --- | --- |
| Dependensi | Tambah `firebase_analytics`, `firebase_crashlytics` (`flutter pub add`) |
| Android Gradle | Tambah Crashlytics Gradle plugin; pindahkan deklarasi plugin google-services ke `settings.gradle.kts` (lihat Bagian 6) |
| `lib/main.dart` | Inisialisasi monitoring: `FirebaseAnalytics.setAnalyticsCollectionEnabled(true)`, `FirebaseCrashlytics.setCrashlyticsCollectionEnabled(true)`, `FlutterError.onError` → `recordFlutterFatalError`, `PlatformDispatcher.instance.onError` → `recordError(fatal: true)` |
| `lib/core/telemetry/` | Abstraksi `Telemetry` (pure Dart), `FirebaseTelemetry` (impl), `TelemetryEvents` (konstanta nama event), `telemetryProvider` (Riverpod) |
| `lib/features/beta/` | Widget `BetaFeedbackButton`: dialog rating 1-5 → event `beta_feedback_sent` |
| `lib/features/announcements/.../home_page.dart` | Tombol masukan beta di AppBar; tap kartu pengumuman → event `announcement_opened` |
| `pubspec.yaml` | `version: 1.0.2+3` |
| Test | `test/beta_feedback_test.dart` (1 widget test baru, total 45 test) |

### Arsitektur singkat

```
UI (BetaFeedbackButton / HomePage)
        │  ref.read(telemetryProvider)
        ▼
Telemetry (abstract, pure Dart)  ──► NoopTelemetry (test)
        │
        ▼
FirebaseTelemetry ──► FirebaseAnalytics.logEvent(...)
                  └──► FirebaseCrashlytics.recordError(..., fatal: false)
```

Presentation tidak mengakses Firebase secara langsung; semua lewat abstraksi `Telemetry` sehingga bisa di-override di widget test (`NoopTelemetry` / fake perekam event).

### Hasil Pemeriksaan Lokal

Dijalankan di folder `14-week-14-deployment-monitoring` pada commit kandidat:

| Pemeriksaan | Perintah | Hasil |
| --- | --- | --- |
| Format | `dart format --output=none --set-exit-if-changed .` | ✅ 0 file berubah |
| Analisis statis | `flutter analyze --fatal-infos` | ✅ No issues found |
| Test | `flutter test` | ✅ 45 test lulus (44 lama + 1 baru) |
| Build AAB | `flutter build appbundle --release` | ✅ sukses (1133,3 dtk), `51,1 MB` |

Workflow CI Week 14 (`.github/workflows/flutter-ci-week14.yml`) menjalankan urutan yang sama di GitHub Actions (JDK 21 + Flutter stable) dan mengunggah artifact `week14-beta-candidate` berisi APK & AAB dengan retention 7 hari. Langkah build membutuhkan secret `GOOGLE_SERVICES_JSON` (base64 isi `google-services.json`); tanpa secret tersebut langkah build dilewati dan hanya format/analyze/test yang diverifikasi.

### Signing (batasan)

`android/app/build.gradle.kts` masih memakai `signingConfigs.getByName("debug")` untuk build `release`, sama seperti sejak awal project. Artinya AAB ini **hanya layak untuk pengujian internal/privat**, bukan upload ke Play Store produksi. Untuk distribusi nyata perlu production keystore yang disimpan di GitHub Secrets (lihat `13-week-13-ci-cd-automation/docs/ci-cd-report.md`).

## 3. Distribusi dan Keterbatasan

### Status: belum didistribusikan

Jobsheet meminta distribusi ke **Google Play Internal testing** atau **Firebase App Distribution**. Keduanya **belum dapat dilakukan** di lingkungan pengerjaan ini:

| Kebutuhan | Status | Bukti |
| --- | --- | --- |
| Akses Google Play Console | ❌ Tidak tersedia | Tidak ada akun Play Console yang terhubung ke project ini |
| Firebase App Distribution (project & tester) | ❌ Tidak tersedia | `google-services.json` dipakai untuk FCM/Analytics/Crashlytics; belum ada App Distribution app/tester yang dikonfigurasi |
| Perangkat Android untuk instalasi beta | ❌ Tidak tersedia | `flutter devices` hanya menampilkan Windows, Chrome, Edge (tidak ada emulator/HP) |
| AAB release lokal | ✅ Tersedia | `build/app/outputs/bundle/release/app-release.aab` (`51,1 MB`) |

Sesuai ketentuan jobsheet, **tidak ada bukti distribusi, dashboard, atau laporan crash yang dibuat-buat**. Yang ada hanyalah hasil nyata yang bisa diverifikasi di bawah ini.

### Demonstrasi alternatif yang benar-benar dilakukan

1. **Kandidat rilis terverifikasi lokal**: format, analyze, 45 test, dan build AAB release dijalankan pada commit yang sama.
2. **Kontrak telemetri teruji**: widget test `beta_feedback_test.dart` membuktikan event `beta_feedback_sent` dikirim dengan parameter `{screen_name: 'home', rating: 4}` dan tanpa data pribadi.
3. **Jalur distribusi privat siap dipakai** (langkah yang akan dijalankan begitu akses tersedia):

   **Opsi A — Play Console Internal testing**
   1. Buat aplikasi di Play Console → **Internal testing** → **Create new release**.
   2. Upload `app-release.aab` (build `1.0.2+3`), isi release notes, review peringatan.
   3. Tambahkan tester via daftar email/grup, mulai rollout internal, bagikan opt-in link.
   4. Minta tester memasang dan menguji alur utama (login → daftar pengumuman → detail → chat AI → masukan beta).

   **Opsi B — Firebase App Distribution** (jika Play Console tidak ada)
   1. Tambahkan `firebase_app_distribution` Gradle plugin + App Distribution di Firebase console.
   2. Undang tester via email/grup.
   3. Upload AAB/APK dengan release notes yang mencantumkan commit & version.

4. **Checklist bukti yang harus dikumpulkan saat distribusi benar-benar dilakukan** (belum terisi):
   - versi/build, commit, tanggal distribusi, daftar tester;
   - perangkat & versi Android tester;
   - langkah reproduksi, hasil diharapkan vs aktual, screenshot tersamarkan;
   - rekap crash-free users/sessions dari Crashlytics dashboard.

## 4. Konfigurasi Crashlytics & Analytics

### 4.1 Inisialisasi dan global error handler (`lib/main.dart`)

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

- Error Flutter (build/layout/paint) yang tidak tertangani → **fatal** di Crashlytics.
- Error async di luar framework Flutter → **fatal** lewat `PlatformDispatcher.instance.onError`.
- Error non-fatal dapat dilaporkan lewat `Telemetry.recordNonFatal(...)` (tersedia di abstraksi, belum dipakai di fitur mana pun).

### 4.2 Gradle

- `android/settings.gradle.kts` mendeklarasikan kedua plugin dengan `apply false`:
  `com.google.gms.google-services` `4.6.0` dan `com.google.firebase.crashlytics` `3.0.8`.
- `android/app/build.gradle.kts` menerapkan `com.google.gms.google-services` **sebelum** `com.google.firebase.crashlytics`.
- `android/app/google-services.json` **tidak di-commit** dan sudah masuk `.gitignore`. File memuat API key klien Firebase, jadi build lokal menyalinnya dari Firebase Console dan CI menyuntikkannya dari secret `GOOGLE_SERVICES_JSON` (base64). Jika secret belum diatur, langkah build release di CI dilewati dengan warning (format/analyze/test tetap jalan).

### 4.3 Dependency

| Package | Versi | Fungsi |
| --- | --- | --- |
| `firebase_analytics` | `12.6.1` | Event penggunaan & rating beta (agregat) |
| `firebase_crashlytics` | `5.4.1` | Laporan crash fatal & non-fatal |
| `firebase_core` | `4.15.2` | Inisialisasi Firebase |

## 5. Event Analytics (Kamus Event)

| Nama event | Kapan dikirim | Parameter | Data yang TIDAK dikirim |
| --- | --- | --- | --- |
| `beta_feedback_sent` | Pengguna menekan **Kirim** pada dialog "Masukan beta" di beranda (setelah memilih rating) | `screen_name`: `'home'`, `rating`: integer `1..5` | Nama, email, NIM, API key, isi chat, teks bebas apa pun |
| `announcement_opened` | Pengguna mengetuk kartu pengumuman di beranda | `source`: `'home'` | Judul/isi pengumuman, ID pengguna |

Implementasi: `lib/core/telemetry/telemetry_events.dart` (konstanta) dan `lib/features/beta/presentation/widgets/beta_feedback_button.dart`.

### Prinsip privasi

- Dialog beta **tidak memiliki kolom teks bebas** — hanya lima tombol bintang — sehingga kecil kemungkinan data pribadi ikut terkirim.
- `Telemetry` mendokumentasikan bahwa parameter hanya boleh kategorikal/angka; kontrak ini ditegakkan lewat review kode dan test.
- Tidak ada token/email/ID pengguna yang dicatat ke Crashlytics atau Analytics.
- Nilai `--dart-define` (jika dipakai) tidak dianggap rahasia; API key Gemini tetap disimpan di secure storage perangkat (Week 10), bukan dikirim ke layanan monitoring.

## 6. Temuan, Dampak, Keputusan, dan Langkah Berikutnya

### Temuan 1 — Build AAB gagal karena classloader plugin Gradle

- **Gejala:** `flutter build appbundle --release` gagal:
  ```
  Could not create task ':app:uploadCrashlyticsMappingFileRelease'.
    > Google-Services plugin not found.
  ```
- **Analisis:** stack trace menunjukkan `AppIdFetcher.getGoogleServicesAppId` melempar error setelah menangkap `NoClassDefFoundError` untuk `com.google.gms.googleservices.GoogleServicesTask`. Task `processReleaseGoogleServices` sebenarnya **ada**, tetapi class plugin google-services tidak terlihat oleh classloader plugin Crashlytics karena kedua plugin dideklarasikan di tempat berbeda: google-services di `android/build.gradle.kts`, Crashlytics di `android/settings.gradle.kts`.
- **Perbaikan:** deklarasikan **keduanya** di blok `plugins` `android/settings.gradle.kts` dengan `apply false`, hapus blok `plugins` dari `android/build.gradle.kts`, dan naikkan google-services ke `4.6.0`. Build AAB kemudian sukses.
- **Dampak:** build release terblokir sebelum perbaikan; setelah perbaikan, pipeline CI (APK/AAB) ikut aman.

### Temuan 2 — Lint AGP 9 gagal di JDK 17

- **Gejala:** setelah plugin Gradle beres, build gagal di `:firebase_core:lintVitalAnalyzeRelease`:
  ```
  Unexpected failure during lint analysis of FlutterFirebaseCorePlugin.kt
  Message: 'java.lang.Object java.util.List.removeLast()'
  ```
- **Analisis:** `List.removeLast()` adalah API JDK 21 (SequencedCollection). AGP 9.3.1 menjalankan lint dengan API tersebut, sedangkan build lokal memakai JDK 17 (`JAVA_HOME=C:\Program Files\Java\jdk-17`). Ini bug/kompatibilitas toolchain, bukan bug kode aplikasi.
- **Perbaikan:** instal Microsoft OpenJDK 21 dan jalankan build dengan `JAVA_HOME` ke JDK 21; workflow CI Week 14 menambahkan `actions/setup-java@v4` (Temurin 21).
- **Dampak:** build release lokal terblokir sebelum perbaikan; setelah JDK 21 dipakai, AAB berhasil dibangun.

### Temuan 3 — Peringatan Kotlin Gradle Plugin (KGP)

- Flutter mengeluarkan peringatan bahwa `firebase_analytics`, `firebase_core`, dan `firebase_crashlytics` masih menerapkan KGP dan **versi Flutter berikutnya dapat gagal build** jika plugin belum migrasi ke Built-in Kotlin.
- **Dampak:** risiko teknis jangka menengah, bukan blocker saat ini (build sukses dengan Flutter 3.50.0).
- **Tindak lanjut:** pantau rilis plugin Firebase dan upgrade saat tersedia; pin versi Flutter di CI (saat ini `channel: stable` di workflow).

### Temuan 4 — Release masih memakai debug signing

- **Dampak:** AAB valid untuk testing internal, tetapi tidak layak Play Store produksi.
- **Tindak lanjut:** siapkan production keystore + GitHub Secrets sebelum rilis publik.

### Temuan 5 — `google-services.json` (berisi API key klien) sempat ikut ter-commit

- **Gejala:** saat menyiapkan build release, `android/app/google-services.json` ikut masuk ke commit setup karena tidak ada aturan `.gitignore`.
- **Dampak:** API key klien Firebase (`AIza…`, sudah tersamarkan) tersimpan di riwayat Git. File ini memang ikut tertanam di APK/AAB, tetapi tidak perlu dipublikasikan di repository.
- **Perbaikan:** file dikeluarkan dari riwayat commit (branch belum di-push), ditambahkan ke `.gitignore`, dan CI menyuntikkan file dari secret `GOOGLE_SERVICES_JSON`.
- **Tindak lanjut (keamanan):** batasi API key di Google Cloud Console (Android app restriction untuk package `com.example.campus_notify` + SHA-1) — dibahas lebih lanjut di Week 15.

### Keputusan

| Pertanyaan | Keputusan | Alasan |
| --- | --- | --- |
| Lanjut ke internal testing? | **Ya, setelah akses & perangkat tersedia** | Kandidat `1.0.2+3` lulus format, analyze, 45 test, dan build AAB |
| Perluas ke beta publik? | **Tahan (hold)** | Belum ada bukti instalasi perangkat, belum ada data Crashlytics/Analytics nyata |
| Perlu perbaikan sebelum distribusi? | **Tidak ada blocker kode**; yang kurang hanya akses layanan & perangkat | — |

### Langkah berikutnya

1. Dapatkan akses Play Console (atau siapkan Firebase App Distribution) dan minimal satu perangkat Android tester.
2. Distribusikan `app-release.aab` (`1.0.2+3`) ke track internal, catat bukti di Bagian 3.
3. Verifikasi telemetry di dashboard:
   - picu event `beta_feedback_sent` (rating 5) → muncul di Firebase Analytics DebugView/Realtime;
   - kirim error non-fatal buatan → muncul di Crashlytics dengan versi `1.0.2 (3)`;
   - untuk uji fatal, gunakan build debug/perangkat uji saja.
4. Pantau crash-free users/sessions minimal 24-48 jam sebelum memperluas distribusi.
5. Siapkan production keystore via GitHub Secrets sebelum rilis publik.

## 7. Rencana Monitoring & Triage

### Sinyal yang dipantau

| Sinyal | Sumber | Ambang perhatian |
| --- | --- | --- |
| Crash-free users | Crashlytics dashboard | < 99% → tahan ekspansi |
| Crash-free sessions | Crashlytics dashboard | < 99,5% → investigasi |
| Issue baru (fatal) | Crashlytics | Ada issue yang menyentuh alur utama (login, daftar pengumuman, chat) → tahan |
| Pengguna terdampak per versi | Crashlytics | Bandingkan `1.0.2+3` vs versi sebelumnya |
| Rating beta (`beta_feedback_sent`) | Analytics | Rata-rata < 3 atau ada keluhan berulang → evaluasi UX |
| Penggunaan fitur (`announcement_opened`) | Analytics | Drop drastis setelah rilis → cek regresi |

### Alur triage

1. Ambil stack trace + versi + perangkat dari Crashlytics (jangan pernah menyalin data pribadi ke tiket/AI).
2. Reproduksi di lokal pada commit kandidat (`git checkout`), tulis test regresi bila memungkinkan.
3. Cocokkan dengan laporan tester (langkah reproduksi, hasil diharapkan vs aktual).
4. Klasifikasikan: blocker alur utama → **hold rollout + hotfix build number berikutnya (`1.0.3+4`)**; minor → catat backlog.
5. Catat keputusan, bukti, penanggung jawab, dan versi perbaikan di laporan ini.

### Rollback / penghentian

- Play Console: **Halt rollout** pada track internal, atau unggah build perbaikan dengan versionCode lebih tinggi (versionCode tidak bisa dipakai ulang).
- Firebase App Distribution: tarik build lama dari daftar tester, distribusikan build baru.

## 8. Penggunaan AI dan Keamanan Log

| Tahap | Penggunaan AI | Verifikasi |
| --- | --- | --- |
| Wiring Crashlytics/Analytics | Asisten AI membantu menyusun struktur `Telemetry` + handler di `main.dart` | `flutter analyze --fatal-infos` bersih, 45 test lulus, kode direview sesuai Clean Architecture |
| Diagnosis build gagal | Stack trace Gradle **disamarkan** (path pengguna diganti `<project>`) dianalisis untuk menemukan `AppIdFetcher` → `NoClassDefFoundError` | Diverifikasi dengan `javap` pada `AppIdFetcher.class` di cache Gradle, lalu dibuktikan dengan build ulang AAB yang sukses |

**Penyamaran log:** sebelum dianalisis, log dipangkas dari path yang memuat nama pengguna, token, email, dan ID. Tidak ada payload sensitif yang dikirim ke layanan AI.

## 9. Refleksi Singkat

1. **Bukti sebelum memperluas beta:** build AAB lulus pemeriksaan, minimal beberapa tester menyelesaikan alur utama di perangkat nyata, crash-free users ≥ 99%, tidak ada issue baru di alur utama, rating beta rata-rata ≥ 3.
2. **Menahan vs melanjutkan:** tahan jika ada crash di alur utama, crash-free < 99%, atau bug data; lanjut jika sinyal stabil dan feedback tester positif.
3. **Data yang tidak perlu dikirim ke monitoring:** email, nama, NIM, token/API key, isi chat, isi formulir, judul pengumuman, dan pengenal perangkat yang tidak diperlukan.
