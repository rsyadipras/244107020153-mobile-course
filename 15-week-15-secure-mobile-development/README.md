# Week 15 — Secure Mobile Development (Campus Notify)

<p align="left">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/OWASP-Mobile%20Top%2010-000000?style=for-the-badge&logo=owasp&logoColor=white" alt="OWASP Mobile Top 10">
  <img src="https://img.shields.io/badge/Week-15-00D26A?style=for-the-badge" alt="Week 15">
</p>

> **Mata Kuliah:** Pemrograman Mobile  
> **Nama:** Risky Adi Prasetya  
> **NIM:** 244107020153  
> **Kelas:** TI-3E  
> **Tanggal:** 17 Desember 2026

## Tujuan Pembelajaran

Setelah menyelesaikan Week 15, saya mampu:

1. menjelaskan OWASP Mobile Top 10 (2024) dan memetakannya ke aplikasi `campus_notify`;
2. menyimpan token dan data sensitif memakai secure storage yang dikelola OS;
3. mengelola secret dan konfigurasi tanpa menanamkannya di kode atau riwayat Git;
4. menerapkan keamanan komunikasi, hardening konfigurasi Android, dan proteksi artefak rilis;
5. melakukan privacy review, data minimization, dan menyusun risk register;
6. memakai AI sebagai asisten review dengan verifikasi manual yang terdokumentasi.

## Ruang Lingkup

Aplikasi yang direview adalah hasil final Week 14 (`campus_notify` versi `1.0.2+3`): autentikasi mock, daftar & detail pengumuman, chat AI Gemini (API key di secure storage), notifikasi FCM, telemetri Firebase, dan beta feedback.

| Di dalam ruang lingkup | Di luar ruang lingkup |
| --- | --- |
| Kode `lib/`, test, konfigurasi Android, dependency, artefak build | Backend kampus (belum ada), infrastruktur Firebase/Google |
| Storage, log, jaringan, backup, manifest, signing | Uji dinamis di perangkat (tidak tersedia) |

## Ringkasan Hardening

| # | Perbaikan | Sebelum | Sesudah | OWASP |
| --- | --- | --- | --- | --- |
| 1 | Secure storage terpusat | `const FlutterSecureStorage()` tersebar, opsi default | Factory `createSecureStorage()` dengan opsi Android/iOS eksplisit | M9, M10 |
| 2 | Cakupan logout | `clear()` → `deleteAll()` (menghapus API key Gemini juga) | Hanya `access_token` & `refresh_token` | M9 |
| 3 | Redaksi log | `debugPrint('FCM token preview: …')` | `SafeLogger` (debug-only, redaksi API key/JWT/Bearer/token) + guard test | M1, M6 |
| 4 | Konfigurasi Android | Tanpa `allowBackup`, cleartext diizinkan, tanpa network security config | `allowBackup="false"`, `usesCleartextTraffic="false"`, `network_security_config.xml`, `dataExtractionRules` | M5, M8 |
| 5 | Higiene secret | `google-services.json` sempat ter-commit; keystore tidak diabaikan | File dikeluarkan dari Git + gitignored, secret CI, `*.jks`/`*.keystore`/`key.properties` diabaikan, guard test secret | M1, M2 |
| 6 | Proteksi binary | Build rilis tanpa obfuscation | `--obfuscate --split-debug-info=build/symbols` + symbol disimpan | M7 |

Selain itu, telemetri Week 14 (`beta_feedback_sent`, `announcement_opened`) diverifikasi ulang: hanya parameter kategorikal/angka, tanpa teks bebas dan tanpa identitas pengguna.

## Struktur Folder

```text
15-week-15-secure-mobile-development/
├── README.md
├── docs/
│   ├── threat-model.md        # aset, aktor, jalur serangan, ancaman T-01..T-12
│   ├── security-review.md     # temuan SEC-001..SEC-012 + bukti + verifikasi
│   ├── risk-register.md       # risiko R-01..R-10 + keputusan menerima risiko
│   ├── ai-integration-log.md  # (warisan Week 10)
│   ├── ci-cd-report.md        # (warisan Week 13)
│   ├── performance-report.md  # (warisan Week 11)
│   ├── release-report.md      # (warisan Week 14)
│   └── testing-report.md      # (warisan Week 12)
├── screenshots/README.md      # kebijakan bukti; screenshot baru tidak tersedia
├── lib/
│   ├── core/
│   │   ├── logging/safe_logger.dart      # BARU
│   │   └── security/secure_storage.dart  # BARU
│   └── features/auth/
│       ├── domain/repositories/token_store.dart  # BARU (kontrak)
│       └── data/sources/token_store.dart         # SecureTokenStore
├── android/app/src/main/
│   ├── AndroidManifest.xml
│   └── res/xml/{network_security_config,data_extraction_rules}.xml  # BARU
└── test/
    ├── android_hardening_test.dart   # BARU
    ├── no_hardcoded_secrets_test.dart# BARU
    ├── safe_logger_test.dart         # BARU
    └── token_store_test.dart         # BARU
```

## Alur Kerja Review

1. **Inventaris** aset, endpoint, data tersimpan, permission, komponen Android.
2. **Review statis** kode, manifest, Gradle, dan dependency.
3. **Uji otomatis** (unit/widget + uji negatif) — menggantikan uji dinamis karena tidak ada perangkat.
4. **Catat temuan** dengan bukti, dampak, dan severity (`docs/security-review.md`).
5. **Hardening** temuan berprioritas tinggi lebih dulu.
6. **Uji ulang** (regresi 63 test) dan build release.
7. **Perbarui risk register** (`docs/risk-register.md`).

## Pemetaan OWASP Mobile Top 10 (2024)

| Kode | Risiko | Kondisi aplikasi | Status |
| --- | --- | --- | --- |
| M1 | Improper Credential Usage | Token di secure storage; API key Gemini tidak di kode; log token dihapus | ✅ |
| M2 | Inadequate Supply Chain | Dependency dipin; `pub outdated` dipantau; belum ada audit otomatis berkala | ⚠️ Sebagian (R-04) |
| M3 | Insecure Authentication/Authorization | Auth mock, otorisasi hanya di klien | ⚠️ Diterima (R-02) |
| M4 | Insufficient Input/Output Validation | Validasi klien terbatas; respons AI di-parse defensif | ⚠️ Sebagian (R-03) |
| M5 | Insecure Communication | HTTPS wajib, cleartext dilarang, system CA saja; tanpa pinning domain pihak ketiga | ✅ / ⚠️ (R-01) |
| M6 | Inadequate Privacy Controls | Event Analytics kategorikal, tanpa teks bebas; logger debug-only | ✅ |
| M7 | Insufficient Binary Protections | Build release ter-obfuscate + symbol terpisah; signing masih debug | ✅ / ⚠️ (R-05) |
| M8 | Security Misconfiguration | Backup & cleartext dimatikan, hanya launcher exported, secret gitignored | ✅ |
| M9 | Insecure Data Storage | Secure storage untuk token & API key; penghapusan per-key | ✅ |
| M10 | Insufficient Cryptography | Tidak ada kriptografi buatan sendiri; memakai Keystore/Keychain | ✅ |

## Detail Perubahan

### 1. Secure storage terpusat (`lib/core/security/secure_storage.dart`)

```dart
FlutterSecureStorage createSecureStorage() => const FlutterSecureStorage(
  aOptions: AndroidOptions(
    resetOnError: true,
    migrateOnAlgorithmChange: true,
    keyCipherAlgorithm: KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
    storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
  ),
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  ),
);
```

> Catatan versi: `encryptedSharedPreferences` yang sering disarankan tutorial **sudah dihapus** di `flutter_secure_storage` 11.x. Default `AndroidOptions` sudah RSA-OAEP + AES-GCM, jadi opsi tersebut tidak dipakai.

### 2. Logout hanya menghapus token (`lib/features/auth/data/sources/token_store.dart`)

```dart
// sebelum
Future<void> clear() => _storage.deleteAll();

// sesudah
Future<void> clear() async {
  await _storage.delete(key: _accessKey);
  await _storage.delete(key: _refreshKey);
}
```

Kontrak `TokenStore` dipindah ke layer domain (`abstract interface class`) sehingga presentation tidak bergantung pada plugin platform dan mudah diganti fake pada test.

### 3. Logger aman (`lib/core/logging/safe_logger.dart`)

- Hanya menulis saat `kDebugMode` → build release tidak menghasilkan log aplikasi.
- Meredaksi: Google API key (`AIza…`), JWT, header `Bearer/Basic`, token panjang ≥ 32 karakter, dan pola `password/token/secret/api_key = …`.
- Pemanggilan token FCM tidak lagi mencetak nilai token:

```dart
await initFcmToken(
  onToken: (token) async {
    SafeLogger.debug('fcm_token_received'); // tanpa nilai token
  },
);
```

### 4. Hardening Android

```xml
<application
    android:allowBackup="false"
    android:fullBackupContent="false"
    android:dataExtractionRules="@xml/data_extraction_rules"
    android:usesCleartextTraffic="false"
    android:networkSecurityConfig="@xml/network_security_config">
```

`network_security_config.xml` menolak cleartext dan hanya mempercayai `system` CA; `data_extraction_rules.xml` mengecualikan seluruh domain dari cloud backup & device transfer (Android 12+). Hanya `MainActivity` yang `exported="true"` (wajib untuk launcher).

### 5. Guard test keamanan

| Test | Yang dijaga |
| --- | --- |
| `test/no_hardcoded_secrets_test.dart` | Tidak ada `AIza…`, private key, `ghp_…`, `AKIA…`, `print`/`debugPrint`, atau `FlutterSecureStorage()` di luar factory |
| `test/safe_logger_test.dart` | API key, JWT, Bearer, password/token tidak lolos ke log |
| `test/android_hardening_test.dart` | Backup, cleartext, network config, exported, `.gitignore` |
| `test/token_store_test.dart` | Cakupan penghapusan token (API key Gemini tidak ikut terhapus) |

### 6. Build release ter-obfuscate

```bash
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=build/symbols
```

Folder `build/symbols/` disimpan (tidak di-commit) untuk simbolisasi stack trace Crashlytics. Workflow CI Week 15 memakai flag yang sama.

## Bukti

### Pemeriksaan lokal

| Pemeriksaan | Perintah | Hasil |
| --- | --- | --- |
| Format | `dart format .` | ✅ 0 file berubah |
| Analisis | `flutter analyze --fatal-infos` | ✅ No issues found (61,0 dtk) |
| Test | `flutter test` | ✅ **63 test lulus** (45 lama + 18 baru) |
| Build AAB ter-obfuscate | `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols` | ✅ sukses (1047,9 dtk), `48,2 MB` |
| Verifikasi DWARF | Ekstrak `base/lib/arm64-v8a/libapp.so` dari AAB, cari `.debug_info`/`.debug_line` | ✅ tidak ada (AGP sudah strip; peringatan `--strip` adalah false positive) |
| Audit cleartext | `Select-String "http://"` pada `lib/**` (padanan `grep -RIn`) | ✅ 0 hasil |
| Audit kata sensitif | `Select-String -E "(api[_-]?key\|secret\|password\|token)"` pada `lib/**` | ✅ 88 kecocokan, semuanya nama variabel/dokumentasi (diverifikasi manual) |
| Dependency | `flutter pub outdated` | ⚠️ 6 dependency langsung punya versi mayor baru (dicatat R-04) |

AAB release: `build/app/outputs/bundle/release/app-release.aab` — `48,2 MB` (`50.526.867` byte), SHA-256 `9bf52d46e5bb05103bf40b8712668b36aff37607469b801fe537a4c401dd7a5d`. Symbol obfuscation tersimpan di `build/symbols/` (`app.android-arm.symbols` 2,4 MB, `app.android-arm64.symbols` 2,8 MB, `app.android-x64.symbols` 2,8 MB) dan tidak di-commit.

### Yang tidak dapat dilakukan (keterbatasan)

- ❌ Uji dinamis storage di perangkat (`adb shell run-as …`) — tidak ada perangkat/emulator.
- ❌ Pemindaian APK dengan MobSF — memerlukan perangkat/lingkungan tambahan.
- ❌ Verifikasi pembatasan API key Firebase di Google Cloud Console — akses konsol tidak tersedia.
- ❌ Screenshot baru — lihat `screenshots/README.md`.

Tidak ada bukti yang dibuat-buat; semua angka berasal dari output perintah nyata pada folder ini.

## CI Week 15

Workflow: `.github/workflows/flutter-ci-week15.yml`

| Item | Detail |
| --- | --- |
| Trigger | `push`/`pull_request` ke `develop` & `main` (path `15-week-15-secure-mobile-development/**`) + `workflow_dispatch` |
| Runner | `ubuntu-latest` + JDK 21 (Temurin) + Flutter stable |
| Langkah | `flutter pub get` → format → `flutter analyze --fatal-infos` → `flutter test` → siapkan `google-services.json` dari secret → build APK & AAB ter-obfuscate → upload artifact |
| Artifact | `week15-release-hardened` (APK + AAB) dan `week15-obfuscation-symbols`, retention 7 hari |
| Secret | `GOOGLE_SERVICES_JSON` (base64); tanpa secret, langkah build dilewati dengan warning |

| Run CI terakhir | Hasil |
| --- | --- |
| Run `49984691127` — commit `0544b9c` (merge `feat/secure-mobile-development` ke `develop`) | ✅ success |

## Kendala dan Keputusan

1. **Tidak ada perangkat/emulator Android.** Uji dinamis (storage, pinning, `run-as`) tidak dapat dijalankan. Keputusan: verifikasi lewat review konfigurasi + uji negatif otomatis + build release nyata, dan keterbatasan dicatat eksplisit.
2. **Opsi secure storage berubah antarversi.** Rekomendasi umum `encryptedSharedPreferences: true` tidak valid di v11. Keputusan: baca source package (`android_options.dart`) dan pakai opsi yang benar-benar ada.
3. **Certificate pinning domain pihak ketiga.** Jobsheet melarang pinning domain yang tidak dikendalikan; pinning tanpa rencana rotasi berisiko memutus pengguna. Keputusan: terima risiko dengan mitigasi TLS + system CA (R-01).
4. **Auth masih mock.** Tidak ada sesi nyata/otorisasi server. Keputusan: catat sebagai risiko tinggi yang harus diselesaikan saat backend tersedia (R-02), bukan "diakali" di klien.
5. **Release memakai debug signing.** Production keystore belum ada. Keputusan: AAB hanya untuk internal testing (R-05).
6. **Build release lambat (±17–19 menit) karena lint AGP 9 di JDK 21.** Solusi: jalankan build di background dan dokumentasikan hasil akhirnya, bukan polling berulang.
7. **Peringatan `unobfuscated DWARF debugging information … use --strip`.** Opsi `--strip` tidak ada di `flutter build appbundle` (ditolak tool). Verifikasi manual pada AAB: `libapp.so` **tidak** memuat section `.debug_info` maupun `.debug_line`, artinya AGP sudah men-strip library native pada build release. Peringatan berasal dari `gen_snapshot` dan merupakan false positive yang sudah dilaporkan upstream (flutter/flutter#190267). Keputusan: tidak menambahkan flag yang tidak ada; bukti verifikasi dicatat.

## Checklist Verifikasi Mandiri

- [x] Threat model berisi ≥ 5 aset, aktor, jalur serangan, dan 12 ancaman dengan skor risiko.
- [x] Security review memuat 12 temuan dengan bukti, dampak, mitigasi, dan status.
- [x] Risk register memuat 10 risiko, keputusan mitigasi/terima, pemilik, dan jadwal review.
- [x] Secure storage terpusat dengan opsi eksplisit (Android + iOS).
- [x] Logout hanya menghapus token sesi (diuji).
- [x] Token FCM tidak lagi dicetak ke log; logger debug-only + redaksi (diuji).
- [x] Manifest menolak backup & cleartext, network security config + data extraction rules (diuji).
- [x] Secret & keystore diabaikan Git; `google-services.json` disuntik dari secret CI.
- [x] Build release ter-obfuscate dengan symbol terpisah.
- [x] 63 test lulus; `flutter analyze --fatal-infos` bersih; format bersih.
- [x] Workflow CI Week 15 ditambahkan.
- [ ] Screenshot baru (tidak tersedia — dijelaskan di `screenshots/README.md`).
- [ ] Pembatasan API key di Google Cloud Console (tindakan konsol, belum dilakukan).

## Refleksi

### 1. Risiko keamanan apa yang paling berdampak pada aplikasi ini dan mengapa?

**Jawaban:** Risiko paling berdampak adalah **otorisasi yang hanya ada di klien** (R-02) dan **penandatanganan rilis dengan debug key** (R-05).

- Aplikasi ini belum memiliki backend; `AuthRepositoryImpl` mengembalikan token mock. Artinya, siapa pun yang membongkar aplikasi dapat memahami bahwa tidak ada pengecekan sesi di server, dan seluruh "proteksi" hanya UI. Jika pola ini terbawa ke versi produksi, dampaknya adalah pengambilalihan akun dan akses data akademik — dampak tertinggi pada threat model (skor 9).
- Debug signing berarti build yang beredar tidak dapat dibedakan dari build palsu yang dibuat pihak lain. Untuk aplikasi kampus, ini menyangkut kepercayaan: notifikasi dan pengumuman palsu dapat merusak reputasi institusi.

Sebaliknya, kebocoran token/API key lewat storage atau log sudah ditangani dengan secure storage, redaksi log, dan uji negatif — dampaknya lebih terbatas karena bersifat per pengguna.

### 2. Kontrol mana yang gagal atau belum ada, dan bagaimana saya memprioritaskannya?

**Jawaban:** Kontrol yang belum ada: validasi sesi di server, certificate pinning (sengaja tidak dipakai untuk domain pihak ketiga), production keystore, dan `FLAG_SECURE`.

Prioritas saya susun dari **skor risiko × kendali yang saya miliki**:

1. **Bisa diperbaiki sekarang di repo** → dikerjakan lebih dulu: konfigurasi backup/cleartext, log token, cakupan logout, secret di Git, obfuscation. Semuanya punya bukti test dan tidak bergantung layanan eksternal.
2. **Butuh layanan/aset eksternal** → diterima dengan justifikasi: backend (R-02), production keystore (R-05), pembatasan API key di konsol (R-08).
3. **Trade-off kegunaan** → ditunda: `FLAG_SECURE` (R-06) karena tidak ada layar yang menampilkan token penuh dan screenshot dibutuhkan tester.

Pelajaran: kontrol yang tidak dapat diuji sebaiknya tidak diklaim. Lebih baik 6 perbaikan kecil yang terbukti lulus test daripada 12 rekomendasi yang tidak diverifikasi.

### 3. Bagian mana dari hasil AI yang saya tolak setelah verifikasi, dan mengapa?

**Jawaban:** Tiga rekomendasi utama saya tolak setelah membaca source package dan jobsheet:

- **`AndroidOptions(encryptedSharedPreferences: true)`** — opsi ini sudah dihapus di `flutter_secure_storage` 11.x (diverifikasi di `android_options.dart`). Menerapkannya akan gagal kompilasi; default v11 sudah kuat (RSA-OAEP + AES-GCM).
- **Certificate pinning untuk `generativelanguage.googleapis.com`** — domain pihak ketiga; pinning tanpa rencana rotasi berisiko memutus semua pengguna dan dilarang jobsheet. Saya pilih TLS wajib + system CA dan mencatat risiko.
- **`badCertificateCallback` untuk "menangani" error sertifikat** — callback yang mengembalikan `true` justru membatalkan TLS. Tidak ada kebutuhan nyata akan callback tersebut.

Sebaliknya, AI membantu menemukan pola yang perlu diperiksa (log token, `deleteAll`), tetapi **verifikasi manual tetap menemukan hal yang tidak disebut AI**: `google-services.json` ter-commit dan `.gitignore` belum mencakup keystore. Ini menegaskan bahwa AI adalah alat hipotesis, bukan sumber kebenaran.

### 4. Risiko sisa apa yang saya terima, dan dengan justifikasi apa?

**Jawaban:** Lima risiko diterima dan satu diterima sementara (lihat `docs/risk-register.md`):

- **R-01 (MITM Gemini):** domain pihak ketiga, pinning berisiko operasional; mitigasi TLS + system CA sudah diterapkan.
- **R-02 (otorisasi klien):** backend belum ada; perbaikan nyata harus di server.
- **R-03 (validasi input AI):** validasi otoritatif di server; di klien hanya UX.
- **R-04 (dependency usang):** upgrade mayor Firebase berisiko merusak build yang sudah terverifikasi; perlu jendela upgrade + regresi penuh.
- **R-05 (debug signing):** production keystore belum tersedia; AAB hanya untuk internal testing.
- **R-06 (tanpa FLAG_SECURE):** tidak ada data sangat sensitif di layar; trade-off dengan kebutuhan screenshot tester.

Setiap penerimaan punya pemilik, alasan teknis, dan waktu review ulang — bukan sekadar "nanti saja".

## Referensi

- [OWASP Mobile Top 10 (2024)](https://owasp.org/www-project-mobile-top-10/)
- [OWASP MASVS](https://mas.owasp.org/MASVS/)
- [Flutter Security](https://docs.flutter.dev/security)
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
- [Android Network Security Configuration](https://developer.android.com/privacy-and-security/security-config)
- [Android Auto Backup](https://developer.android.com/guide/topics/data/autobackup)
- [UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi](https://peraturan.bpk.go.id/Details/229798/uu-no-27-tahun-2022)
- [MobSF](https://github.com/MobSF/Mobile-Security-Framework-MobSF)
