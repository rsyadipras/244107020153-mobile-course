# Security Review — Campus Notify (Week 15)

**Project:** Campus Notify (`com.example.campus_notify`)  
**Author:** Risky Adi Prasetya (244107020153) — TI-3E  
**Tanggal:** 17 Desember 2026  
**Basis kode:** `15-week-15-secure-mobile-development` (turunan final Week 14, versi `1.0.2+3`)

## 1. Metode Review

| Tahap | Yang dilakukan | Alat / bukti |
| --- | --- | --- |
| Inventaris | Daftar aset, endpoint, data yang disimpan, permission, komponen Android | `docs/threat-model.md`, `AndroidManifest.xml`, `pubspec.yaml` |
| Review statis | Baca kode storage/log/network, manifest, Gradle, dependency | `flutter analyze --fatal-infos`, grep pola sensitif |
| Uji otomatis | Unit + widget test termasuk uji negatif | `flutter test` → **63 test lulus** |
| Review konfigurasi rilis | Manifest, network security config, backup rules, signing | `test/android_hardening_test.dart` |
| Build release | AAB ter-obfuscate + symbol terpisah | `flutter build appbundle --release --obfuscate --split-debug-info=build/symbols` |
| Review AI | Prompt review dengan kode disamarkan, lalu verifikasi manual | Bagian 6 |

Perintah audit yang dijalankan:

```bash
flutter analyze --fatal-infos          # No issues found (61,0 dtk)
flutter test                           # 63 test lulus
flutter pub outdated                   # 6 dependency langsung punya versi mayor baru
grep -RIn --exclude-dir=build --exclude-dir=.dart_tool \
  -E "(api[_-]?key|secret|password|token)" lib   # 88 baris, seluruhnya nama variabel/dokumentasi
grep -RIn "http://" lib                # 0 hasil (tidak ada cleartext)
```

## 2. Ringkasan Temuan

| ID | Temuan | OWASP | Severity | Status |
| --- | --- | --- | --- | --- |
| SEC-001 | Token FCM (prefix 12 karakter) dicetak ke log debug | M1, M6 | Sedang | ✅ Diperbaiki |
| SEC-002 | `TokenStore.clear()` memakai `deleteAll()` → logout menghapus seluruh secure storage | M9 | Sedang | ✅ Diperbaiki |
| SEC-003 | `google-services.json` (API key klien) sempat ter-commit | M1, M8 | Sedang | ✅ Diperbaiki |
| SEC-004 | `allowBackup` default aktif, cleartext tidak dilarang, tidak ada network security config | M5, M8 | Tinggi | ✅ Diperbaiki |
| SEC-005 | Tidak ada logger terpusat/redaksi; risiko data sensitif masuk log & Crashlytics | M1, M6 | Sedang | ✅ Diperbaiki |
| SEC-006 | Secure storage dibuat dengan opsi default tersebar di 2 tempat, tanpa opsi iOS eksplisit | M9, M10 | Rendah | ✅ Diperbaiki |
| SEC-007 | Tidak ada guard otomatis terhadap hardcoded secret | M1, M2 | Sedang | ✅ Diperbaiki |
| SEC-008 | `.gitignore` belum mencakup keystore/`key.properties` | M1, M8 | Sedang | ✅ Diperbaiki |
| SEC-009 | Release ditandatangani debug keystore | M7, M8 | Tinggi | ⚠️ Diterima (R-05) |
| SEC-010 | Tidak ada certificate pinning untuk `generativelanguage.googleapis.com` | M5 | Sedang | ⚠️ Diterima (R-01) |
| SEC-011 | Otorisasi hanya di klien karena autentikasi masih mock | M3 | Tinggi | ⚠️ Diterima (R-02) |
| SEC-012 | Build rilis sebelumnya tanpa obfuscation | M7 | Sedang | ✅ Diperbaiki |

## 3. Detail Temuan yang Diperbaiki

### SEC-001 — Token FCM tercetak ke log debug

- **Bukti sebelum** (`lib/features/auth/presentation/providers/auth_providers.dart`):
  ```dart
  final preview = token.length > 12
      ? '${token.substring(0, 12)}...'
      : 'token tersedia';
  debugPrint('FCM token preview: $preview');
  ```
- **Dampak:** prefix token FCM terbaca di Logcat; pada perangkat yang di-root atau log yang dibagikan ke pihak lain, potongan token mempermudah penebakan/penyalahgunaan notifikasi (A4).
- **Kemungkinan:** Sedang (log debug hanya aktif saat development, tetapi sering ikut terkirim saat melaporkan bug).
- **Mitigasi:** hapus pencetakan token; ganti dengan `SafeLogger.debug('fcm_token_received')` tanpa nilai token.
- **Status:** ✅ Diperbaiki — verifikasi `test/no_hardcoded_secrets_test.dart` (tidak ada `debugPrint`/`print` di `lib/`).

### SEC-002 — `clear()` menghapus seluruh secure storage

- **Bukti sebelum** (`lib/features/auth/data/sources/token_store.dart`):
  ```dart
  Future<void> clear() => _storage.deleteAll();
  ```
- **Dampak:** logout menghapus **semua** data secure storage, termasuk `ai_api_key`. Cakupan data yang dihapus tidak terkontrol dan menyulitkan audit; ke depan dapat menghapus kunci lain secara tidak sengaja (A1–A3).
- **Mitigasi:** hapus hanya `access_token` dan `refresh_token`.
- **Status:** ✅ Diperbaiki — `test/token_store_test.dart` membuktikan `ai_api_key` tetap ada setelah `clear()`.

### SEC-003 — `google-services.json` (API key klien) ter-commit

- **Bukti:** file `android/app/google-services.json` masuk commit setup Week 14 (`7a2a6cc`) sebelum branch di-push; isinya memuat `api_key.current_key` (nilai disamarkan: `AIza…`).
- **Dampak:** API key klien Firebase tersedia publik. Key ini memang tertanam di APK, tetapi publikasi di Git mempermudah penyalahgunaan kuota/penyisipan event (A8).
- **Mitigasi:** riwayat branch ditulis ulang sebelum push (file dikeluarkan), `.gitignore` ditambah pola `/android/app/google-services.json`, CI menyuntikkan file dari secret `GOOGLE_SERVICES_JSON` (base64), dan build lokal menyalin file dari Firebase Console.
- **Status:** ✅ Diperbaiki. **Tindak lanjut konsol:** batasi API key ke package `com.example.campus_notify` + SHA-1 rilis (tidak dapat dibuktikan dari repo).

### SEC-004 — Konfigurasi Android permisif

- **Bukti sebelum** (`android/app/src/main/AndroidManifest.xml`):
  ```xml
  <application android:label="campus_notify" android:name="${applicationName}"
               android:icon="@mipmap/ic_launcher">
  ```
  Tidak ada `allowBackup`, `usesCleartextTraffic`, maupun `networkSecurityConfig`.
- **Dampak:** data aplikasi (termasuk preferensi terenkripsi) dapat ikut cloud backup/device transfer; cleartext HTTP tidak dilarang; CA yang dipasang pengguna otomatis dipercaya sehingga MITM lebih mudah (T-04, T-05).
- **Mitigasi:**
  ```xml
  android:allowBackup="false"
  android:fullBackupContent="false"
  android:dataExtractionRules="@xml/data_extraction_rules"
  android:usesCleartextTraffic="false"
  android:networkSecurityConfig="@xml/network_security_config"
  ```
  plus `res/xml/network_security_config.xml` (`cleartextTrafficPermitted="false"`, hanya `src="system"`) dan `res/xml/data_extraction_rules.xml` (mengecualikan seluruh domain dari cloud backup & device transfer).
- **Status:** ✅ Diperbaiki — `test/android_hardening_test.dart` (7 test) mengunci konfigurasi ini agar tidak regresi.

### SEC-005 — Tidak ada kebijakan logging/redaksi

- **Bukti sebelum:** `debugPrint` dipakai langsung di layer presentation; tidak ada utilitas redaksi; pesan error berpotensi memuat token/API key.
- **Dampak:** data sensitif dapat masuk Logcat, laporan bug, atau Crashlytics (A1–A5).
- **Mitigasi:** `lib/core/logging/safe_logger.dart`:
  - hanya menulis saat `kDebugMode` (release tidak menghasilkan log aplikasi),
  - meredaksi Google API key (`AIza…`), JWT, header `Bearer/Basic`, token panjang ≥ 32 karakter, dan pola `password/token/secret/api_key = …`,
  - `SafeLogger.format()` dapat diuji tanpa menangkap output logger.
- **Status:** ✅ Diperbaiki — `test/safe_logger_test.dart` (5 test).

### SEC-006 — Konfigurasi secure storage tidak terpusat

- **Bukti sebelum:** `TokenStore` dan `SecureAiKeyRepository` masing-masing membuat `const FlutterSecureStorage()`; tidak ada opsi iOS (keychain accessibility).
- **Dampak:** konfigurasi enkripsi dapat berbeda antar-fitur; data token dapat tersinkron/migrasi ke perangkat lain sesuai default keychain (A1–A3).
- **Mitigasi:** factory tunggal `createSecureStorage()` dengan `AndroidOptions` eksplisit (RSA-OAEP + AES-GCM, `resetOnError`, `migrateOnAlgorithmChange`) dan `IOSOptions(accessibility: first_unlock_this_device)`.
- **Catatan verifikasi:** opsi `encryptedSharedPreferences` yang disarankan AI **tidak dipakai** karena sudah dihapus pada `flutter_secure_storage` 11.x (lihat Bagian 6).
- **Status:** ✅ Diperbaiki — `test/no_hardcoded_secrets_test.dart` memastikan tidak ada `const FlutterSecureStorage()` di luar factory.

### SEC-007 — Tidak ada guard hardcoded secret

- **Bukti sebelum:** tidak ada pemeriksaan otomatis; secret hanya dicek manual.
- **Mitigasi:** `test/no_hardcoded_secrets_test.dart` memindai `lib/` untuk pola `AIza…`, private key block, `ghp_…`, `AKIA…`, serta melarang `print`/`debugPrint` dan pembuatan secure storage di luar factory.
- **Status:** ✅ Diperbaiki — berjalan pada `flutter test` dan CI.

### SEC-008 — `.gitignore` belum mencakup keystore

- **Bukti sebelum:** hanya `google-services.json` yang diabaikan.
- **Mitigasi:** tambah `android/key.properties`, `*.jks`, `*.keystore`.
- **Status:** ✅ Diperbaiki — diuji pada `test/android_hardening_test.dart` grup *Repository hygiene*.

### SEC-012 — Build rilis tanpa obfuscation

- **Bukti sebelum:** Week 14 membangun AAB dengan `flutter build appbundle --release` tanpa `--obfuscate`.
- **Dampak:** nama kelas/fungsi Dart mudah dibaca setelah APK dibongkar (A7).
- **Mitigasi:** build rilis Week 15 memakai `--obfuscate --split-debug-info=build/symbols`; folder `symbols/` disimpan untuk simbolisasi stack trace Crashlytics. Workflow CI Week 15 memakai flag yang sama.
- **Status:** ✅ Diperbaiki — AAB turun dari 51,1 MB (Week 14, tanpa obfuscation) menjadi 48,2 MB (50.526.867 byte, SHA-256 `9bf52d46…dd7a5d`); symbol terpisah disimpan di `build/symbols/`. Library native pada AAB juga diverifikasi tidak memuat `.debug_info`/`.debug_line`.

## 4. Temuan yang Diterima (dengan justifikasi)

| ID | Risiko | Alasan diterima | Rujukan |
| --- | --- | --- | --- |
| SEC-009 | Release memakai debug keystore | Production keystore + Play Console belum tersedia; AAB hanya untuk internal testing. Menerbitkan keystore tanpa penyimpanan aman justru menambah risiko. | R-05 |
| SEC-010 | Tanpa certificate pinning Gemini | `generativelanguage.googleapis.com` adalah domain pihak ketiga yang CA-nya dapat berubah; jobsheet melarang pinning domain yang tidak dikendalikan, dan pinning tanpa rencana rotasi dapat memutus seluruh pengguna. Mitigasi berlapis: HTTPS wajib + hanya system CA. | R-01 |
| SEC-011 | Otorisasi hanya di klien | Backend kampus belum ada; token masih mock. Perbaikan nyata harus di server (validasi sesi, otorisasi objek, rate limit) — di luar kendali repo ini. | R-02 |

## 5. Uji Negatif dan Regresi

| Skenario | Jenis | Hasil |
| --- | --- | --- |
| Logout hanya menghapus token sesi, `ai_api_key` tetap | Unit (negatif) | ✅ `test/token_store_test.dart` |
| `clear()` aman saat belum ada token | Unit | ✅ `test/token_store_test.dart` |
| API key/JWT/Bearer/password tidak muncul di log | Unit (negatif) | ✅ `test/safe_logger_test.dart` |
| `lib/` bebas hardcoded secret, `print`, dan secure storage default | Unit (negatif) | ✅ `test/no_hardcoded_secrets_test.dart` |
| Manifest menolak backup/cleartext, hanya launcher yang exported | Konfigurasi (negatif) | ✅ `test/android_hardening_test.dart` |
| Alur utama tidak rusak setelah refactor token store | Regresi | ✅ 63 test lulus (termasuk login, home, chat, search, beta feedback) |
| Build release ter-obfuscate tetap dapat dibangun | Regresi build | ✅ AAB release (lihat README) |

## 6. Penggunaan AI dan Verifikasi

Prompt yang dipakai (kode sudah disamarkan, tanpa token/data pribadi):

```text
Peran: reviewer keamanan aplikasi mobile.
Konteks: Flutter, autentikasi mock JWT, flutter_secure_storage, http, Firebase.
Tugas: petakan potongan kode ke OWASP Mobile Top 10 (2024); untuk setiap temuan
beri kategori, alasan, dampak, bukti yang perlu diperiksa, langkah verifikasi,
dan tandai ketidakpastian. Jangan mengarang API/perilaku paket.
```

| Hipotesis AI | Verifikasi manual | Keputusan |
| --- | --- | --- |
| Gunakan `AndroidOptions(encryptedSharedPreferences: true)` | Cek `android_options.dart` pada `flutter_secure_storage` 11.2.0 → opsi dihapus sejak v10; default sudah RSA-OAEP + AES-GCM | ❌ Ditolak, diganti `AndroidOptions` eksplisit + dokumentasi alasan |
| Pin sertifikat Gemini agar aman dari MITM | Cek dokumentasi jobsheet & praktik pinning: pinning domain pihak ketiga rawan memutus aplikasi saat rotasi CA | ❌ Ditolak, dicatat sebagai risiko diterima (R-01) |
| Tambahkan `badCertificateCallback` untuk menangani error sertifikat | Callback yang mengembalikan `true` membatalkan TLS; tidak ada kode yang membutuhkannya | ❌ Ditolak |
| Aktifkan `FLAG_SECURE` pada seluruh layar | Tidak ada layar yang menampilkan token/API key penuh (API key di-mask); `FLAG_SECURE` mengganggu screenshot pengguna | ⏸ Ditunda (dicatat di risk register R-06) |
| Simpan API key Gemini di `--dart-define` | Nilai `--dart-define` terkompilasi ke binary dan dapat diekstrak | ❌ Ditolak; tetap secure storage |
| Tambahkan aturan R8/ProGuard kustom | Build release Flutter + Firebase sudah membawa aturan default; aturan kustom tanpa kebutuhan konkret berisiko merusak Crashlytics | ❌ Tidak ditambahkan, diverifikasi lewat build release sukses |
| Tambahkan `--strip` untuk menghilangkan DWARF (dari peringatan `gen_snapshot`) | `flutter build appbundle` menolak opsi `--strip`; ekstraksi `base/lib/arm64-v8a/libapp.so` dari AAB menunjukkan **tidak ada** `.debug_info`/`.debug_line` — AGP sudah men-strip library native | ❌ Ditolak; peringatan dicatat sebagai false positive upstream (flutter/flutter#190267) |

False negative yang saya tambahkan setelah review manual (tidak disebut AI): `TokenStore.clear()` memakai `deleteAll()`, `google-services.json` ter-commit, dan `.gitignore` belum mencakup keystore.

## 7. Status Akhir

- 9 temuan diperbaiki dan dikunci dengan test/konfigurasi.
- 3 risiko diterima secara terdokumentasi (`docs/risk-register.md`).
- 1 item ditunda (FLAG_SECURE) dengan alasan kegunaan.
- Seluruh pemeriksaan lokal lulus: format bersih, `flutter analyze --fatal-infos` tanpa isu, **63 test**, build AAB ter-obfuscate sukses.
