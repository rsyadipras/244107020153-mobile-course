# Threat Model — Campus Notify (Week 15)

**Project:** Campus Notify (`com.example.campus_notify`)  
**Author:** Risky Adi Prasetya (244107020153) — TI-3E  
**Tanggal:** 17 Desember 2026  
**Versi yang dianalisis:** `1.0.2+3` (kode Week 14 + hardening Week 15)

## 1. Ruang Lingkup

Threat model ini mencakup aplikasi Flutter `campus_notify` beserta konfigurasi Android dan artefak rilisnya. Di luar ruang lingkup:

- backend autentikasi & API kampus (belum ada; autentikasi masih *mock*),
- infrastruktur Firebase/Google (dikelola pihak ketiga),
- perangkat pengguna di luar asumsi di Bagian 6.

Metode: empat pertanyaan jobsheet — **apa yang dilindungi**, **siapa penyerangnya**, **bagaimana jalur serangannya**, **kontrol apa yang tersedia** — lalu dipetakan ke OWASP Mobile Top 10 (2024) dan dinilai dengan likelihood × impact.

## 2. Aset yang Dilindungi

| ID | Aset | Lokasi | Klasifikasi | Dampak jika bocor/dirusak |
| --- | --- | --- | --- | --- |
| A1 | Access token sesi | Secure storage (`access_token`) | Terbatas | Pengambilalihan sesi, akses data akademik |
| A2 | Refresh token sesi | Secure storage (`refresh_token`) | Terbatas | Sesi diperpanjang tanpa login ulang |
| A3 | API key Gemini milik pengguna | Secure storage (`ai_api_key`) | Terbatas | Penyalahgunaan kuota/biaya API atas nama pengguna |
| A4 | Token FCM perangkat | Memori + backend `/devices` | Konfidensial | Pengiriman notifikasi palsu ke perangkat |
| A5 | Isi percakapan AI (pertanyaan + konteks pengumuman) | Memori, transit HTTPS | Konfidensial | Kebocoran kebiasaan/pertanyaan pengguna |
| A6 | Data pengumuman kampus | Repository (mock/cache memori) | Publik/Internal | Reputasi institusi jika dimodifikasi |
| A7 | Artefak rilis (AAB/APK, mapping, symbols) | Lokal + CI artifact | Internal | Reverse engineering, pemalsuan build |
| A8 | Konfigurasi Firebase (`google-services.json`) | Lokal (gitignored) + CI secret | Internal | Penyalahgunaan project Firebase (kuota, event palsu) |
| A9 | Kunci penandatanganan rilis | Belum ada (debug keystore) | Terbatas | Build palsu yang dipercaya Play Store |

## 3. Aktor dan Kemampuan Penyerang

| Aktor | Kemampuan | Contoh jalur |
| --- | --- | --- |
| Pencuri perangkat | Akses fisik, membuka kunci sederhana | Storage, backup, clipboard, notifikasi |
| Malware dengan akses root | Membaca seluruh data aplikasi | SharedPreferences, file cache, log |
| Penyerang jaringan (MITM) | Menguasai Wi-Fi publik/proxy | HTTP cleartext, sertifikat palsu |
| Reverse engineer | Membongkar APK/AAB | String di binary, simbol, debug info |
| Pihak ketiga supply chain | Paket/dependensi berbahaya atau usang | `pub` dependency, Gradle plugin |
| Insider / kesalahan developer | Commit rahasia, log verbose | Riwayat Git, log debug, CI |

## 4. Jalur Serangan (Attack Surface)

```
[Firebase/Google] --HTTPS--> [Aplikasi Flutter] --Keystore--> [Secure storage A1-A3]
                                   |                              |
                                   |--HTTPS--> [Gemini API A3,A5]  |--backup--> [Cloud/PC]
                                   |                              |
                                   |--log--> [Logcat / Crashlytics] |
                                   |                              |
                                   |--build--> [AAB/APK A7, symbols]
                                   |
                              [Backend /devices A4]  (belum ada, masih mock)
```

Permukaan serangan yang diperiksa: **storage**, **jaringan**, **log**, **backup**, **clipboard/notifikasi**, **artefak build**, **dependency**, dan **riwayat Git**.

## 5. Tabel Ancaman

Skala: likelihood (L) dan impact (I) = Rendah (1) / Sedang (2) / Tinggi (3). Skor = L × I → 1–2 Rendah, 3–4 Sedang, 6–9 Tinggi.

| ID | Aset | Ancaman | OWASP | L | I | Risiko awal |
| --- | --- | --- | --- | --- | --- | --- |
| T-01 | A1, A2 | Token sesi dibaca dari penyimpanan tidak aman atau ikut ter-backup | M1, M9 | 2 | 3 | **Tinggi** |
| T-02 | A3 | API key Gemini tertanam di kode/riwayat Git atau tercetak di log | M1 | 2 | 3 | **Tinggi** |
| T-03 | A4 | Token FCM (atau prefix-nya) tercetak ke log debug | M1, M6 | 2 | 2 | Sedang |
| T-04 | A1–A5 | Penyadapan lalu lintas (HTTP cleartext / sertifikat palsu) | M5 | 2 | 3 | **Tinggi** |
| T-05 | A1–A3 | Data secure storage ikut cloud backup/device transfer lalu dibaca di perangkat lain | M8, M9 | 2 | 2 | Sedang |
| T-06 | A5 | Isi chat/pertanyaan sensitif terkirim ke Analytics/Crashlytics | M6 | 1 | 3 | Sedang |
| T-07 | A7 | APK release mudah dibongkar karena tanpa obfuscation | M7 | 3 | 2 | **Tinggi** |
| T-08 | A8 | `google-services.json` (API key klien) dipublikasikan di repository | M1, M8 | 2 | 2 | Sedang |
| T-09 | A9 | Build rilis ditandatangani debug key sehingga dapat dipalsukan | M8, M7 | 2 | 3 | **Tinggi** |
| T-10 | A1–A6 | Logika otorisasi hanya di klien (auth mock) → pengguna bisa melewati UI | M3 | 3 | 3 | **Tinggi** |
| T-11 | A6 | Input pengguna (pertanyaan AI) tidak divalidasi → prompt injection/penyalahgunaan konteks | M4 | 2 | 2 | Sedang |
| T-12 | A7, A8 | Dependency/Gradle plugin usang atau tidak terverifikasi | M2 | 2 | 2 | Sedang |

## 6. Kontrol yang Ada dan Kontrol Baru (Week 15)

| ID | Kontrol saat ini | Status | Bukti |
| --- | --- | --- | --- |
| T-01 | `flutter_secure_storage` (Keystore/Keychain) sejak Week 6; Week 15 menambah factory opsi eksplisit + penghapusan per-key | ✅ Diperkuat | `lib/core/security/secure_storage.dart`, `lib/features/auth/data/sources/token_store.dart`, `test/token_store_test.dart` |
| T-02 | API key Gemini disimpan di secure storage, bukan kode; audit grep + guard test | ✅ | `test/no_hardcoded_secrets_test.dart` |
| T-03 | `debugPrint` token dihapus; `SafeLogger` hanya debug + redaksi | ✅ | `lib/core/logging/safe_logger.dart`, `test/safe_logger_test.dart` |
| T-04 | Semua endpoint HTTPS; `usesCleartextTraffic="false"` + `network_security_config.xml` (system CA saja) | ✅ | `android/app/src/main/AndroidManifest.xml`, `res/xml/network_security_config.xml` |
| T-05 | `allowBackup="false"`, `fullBackupContent="false"`, `dataExtractionRules` mengecualikan semua domain | ✅ | `res/xml/data_extraction_rules.xml`, `test/android_hardening_test.dart` |
| T-06 | Kamus event Week 14 hanya kategorikal (rating, screen_name, source) tanpa teks bebas | ✅ Diverifikasi | `lib/core/telemetry/telemetry_events.dart`, `test/beta_feedback_test.dart` |
| T-07 | Build rilis dengan `--obfuscate --split-debug-info` | ✅ | Bagian build di `README.md`, workflow CI Week 15 |
| T-08 | `google-services.json` gitignored + disuntik dari secret CI | ✅ | `.gitignore`, `.github/workflows/flutter-ci-week14.yml` |
| T-09 | Belum ada production keystore | ⚠️ Diterima | `docs/risk-register.md` R-05 |
| T-10 | Auth masih mock (tidak ada server) | ⚠️ Diterima | `docs/risk-register.md` R-02 |
| T-11 | Validasi input di klien terbatas (trim, panjang minimum); validasi otoritatif harus di server | ⚠️ Terbuka (butuh backend) | `docs/risk-register.md` R-03 |
| T-12 | Versi dependency dipin di `pubspec.yaml`; `flutter pub outdated` dipantau | ⚠️ Sebagian | `docs/risk-register.md` R-04 |

## 7. Asumsi dan Batasan

1. **Tidak ada backend nyata.** `AuthRepositoryImpl` mengembalikan token mock (`mock-access-for-<email>`), sehingga ancaman otorisasi server (T-10) tidak dapat diuji end-to-end; hanya dampaknya pada klien yang dianalisis.
2. **Tidak ada perangkat/emulator Android** pada lingkungan pengerjaan (`flutter devices` hanya Windows, Chrome, Edge). Uji dinamis storage (mis. `adb shell run-as ... cat shared_prefs/...`) dan pemindaian APK dengan MobSF **tidak dijalankan**; kontrol diverifikasi lewat review konfigurasi, unit/widget test, dan build release nyata.
3. **Domain pihak ketiga tidak dipin.** `generativelanguage.googleapis.com` dikelola Google dan CA-nya dapat berganti; jobsheet melarang mem-pin domain yang tidak dikendalikan. Mitigasi: TLS wajib + hanya system CA (lihat R-01).
4. **Firebase/Google Cloud** dikelola di luar repo; pembatasan API key (package + SHA-1) adalah tindakan konsol yang tidak dapat dibuktikan dari repository.
5. Data yang dipakai seluruh pengujian adalah data mock/dummy, bukan data pribadi nyata.

## 8. Kesimpulan Awal

Risiko tertinggi bukan kriptografi, melainkan **otorisasi di klien** (T-10) dan **penandatanganan rilis** (T-09) — keduanya bergantung pada layanan yang belum tersedia (backend & production keystore) dan secara sadar diterima pada risk register. Risiko yang dapat diperbaiki di dalam repo (T-02, T-03, T-04, T-05, T-07, T-08) sudah dimitigasi dan diuji pada Week 15.
