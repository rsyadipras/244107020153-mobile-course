# Risk Register — Campus Notify (Week 15)

**Project:** Campus Notify (`com.example.campus_notify`)  
**Author:** Risky Adi Prasetya (244107020153) — TI-3E  
**Tanggal:** 17 Desember 2026  
**Rujukan:** `docs/threat-model.md`, `docs/security-review.md`

## 1. Skala Penilaian

| Faktor | 1 — Rendah | 2 — Sedang | 3 — Tinggi |
| --- | --- | --- | --- |
| Likelihood | Butuh akses/kondisi langka | Mungkin terjadi pada perangkat/jaringan umum | Mudah terjadi, sudah lazim |
| Impact | Gangguan kecil, data publik | Kebocoran terbatas / sesi satu pengguna | Kebocoran kredensial, pengambilalihan akun, reputasi |

Skor = L × I → **1–2 Rendah**, **3–4 Sedang**, **6–9 Tinggi**. Prioritas perbaikan: skor tertinggi yang masih dapat dikendalikan di repo.

## 2. Register Risiko

| ID | Risiko | Sumber | L | I | Skor awal | Mitigasi yang dilakukan | Skor sisa | Keputusan | Pemilik | Review berikutnya |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| R-01 | MITM pada koneksi Gemini (tanpa certificate pinning) | T-04, SEC-010 | 2 | 3 | 6 (Tinggi) | Wajib HTTPS + `usesCleartextTraffic="false"` + hanya system CA; pinning domain pihak ketiga sengaja tidak dipakai | 3 (Sedang) | **Diterima** | Mahasiswa | Saat domain sendiri/backend tersedia |
| R-02 | Otorisasi hanya di klien (auth mock) | T-10, SEC-011 | 3 | 3 | 9 (Tinggi) | UI memblokir alur tanpa token; token disimpan aman; risiko nyata harus diselesaikan di server | 6 (Tinggi) | **Diterima sementara** | Mahasiswa + dosen pembimbing | Sebelum final project dinilai / saat backend tersedia |
| R-03 | Validasi input AI hanya di klien (prompt injection, input aneh) | T-11 | 2 | 2 | 4 (Sedang) | Trim + batas panjang minimum key; riwayat chat dibatasi di memori; tidak ada eksekusi perintah dari output AI | 3 (Sedang) | **Diterima** | Mahasiswa | Saat backend/proxy AI dibuat |
| R-04 | Dependency usang (6 paket langsung punya versi mayor baru) | T-12 | 2 | 2 | 4 (Sedang) | Versi dipin di `pubspec.yaml`; `flutter pub outdated` dipantau; upgrade mayor menunggu verifikasi build (risiko regresi Firebase) | 3 (Sedang) | **Diterima** | Mahasiswa | Awal semester berikutnya |
| R-05 | Release ditandatangani debug keystore | T-09, SEC-009 | 2 | 3 | 6 (Tinggi) | AAB hanya untuk internal testing; tidak diunggah ke Play Store; production keystore belum dibuat | 3 (Sedang) | **Diterima** | Mahasiswa | Sebelum rilis publik |
| R-06 | Layar sensitif dapat di-screenshot (tanpa `FLAG_SECURE`) | T-06 | 1 | 2 | 2 (Rendah) | API key ditampilkan ter-mask (`••••1234`); tidak ada layar yang menampilkan token penuh | 2 (Rendah) | **Diterima** | Mahasiswa | Jika menampilkan data akademik sensitif |
| R-07 | Cloud backup / device transfer membawa data terenkripsi | T-05, SEC-004 | 2 | 2 | 4 (Sedang) | `allowBackup="false"`, `fullBackupContent="false"`, `dataExtractionRules` mengecualikan semua domain | 1 (Rendah) | **Dimigrasi** | Mahasiswa | Setelah perubahan konfigurasi Android |
| R-08 | API key Firebase klien dapat disalahgunakan | T-08, SEC-003 | 2 | 2 | 4 (Sedang) | File dikeluarkan dari Git, gitignored, CI memakai secret; pembatasan key di Google Cloud Console (tindakan konsol, belum diverifikasi) | 2 (Rendah) | **Dimigrasi** (sisa: pembatasan konsol) | Mahasiswa | Setelah API key dibatasi |
| R-09 | Token/API key bocor lewat log | T-03, SEC-001, SEC-005 | 2 | 2 | 4 (Sedang) | `SafeLogger` (debug-only + redaksi), `debugPrint` token dihapus, guard test melarang `print` | 1 (Rendah) | **Dimigrasi** | Mahasiswa | Setiap penambahan fitur baru |
| R-10 | Artefak rilis mudah dibongkar | T-07, SEC-012 | 3 | 2 | 6 (Tinggi) | `--obfuscate --split-debug-info=build/symbols`; symbol disimpan untuk Crashlytics | 3 (Sedang) | **Dimigrasi** | Mahasiswa | Setiap rilis |

## 3. Risiko yang Secara Sadar Diterima

### R-01 — Tanpa certificate pinning pada domain Gemini

**Justifikasi:** `generativelanguage.googleapis.com` adalah domain milik Google yang tidak kita kendalikan. Pinning pada CA/sertifikat pihak ketiga:
- dapat memutus seluruh pengguna saat Google merotasi sertifikat,
- memerlukan proses pembaruan pin yang belum ada,
- tidak menghilangkan kebutuhan TLS yang benar dan otorisasi server.

Jobsheet Week 15 secara eksplisit menyatakan **jangan mem-pin domain pihak ketiga**. Mitigasi yang tersedia sudah diterapkan: seluruh trafik wajib HTTPS, cleartext dilarang di level Android, dan hanya system CA yang dipercaya. Pinning akan dievaluasi ulang jika aplikasi memakai domain/backend sendiri.

### R-02 — Otorisasi hanya di klien (auth mock)

**Justifikasi:** tidak ada backend kampus pada lingkungan pengerjaan. `AuthRepositoryImpl` mengembalikan token mock, sehingga tidak ada sesi nyata yang dapat dicuri, tetapi juga tidak ada otorisasi server yang dapat diuji. Menambahkan "keamanan" di klien (mis. menyembunyikan tombol) bukan kontrol keamanan. Risiko ini **wajib** diselesaikan saat backend tersedia: validasi token di server, otorisasi per objek (IDOR), rate limiting, dan audit log.

### R-05 — Debug signing

**Justifikasi:** production keystore belum ada dan menyimpan keystore tanpa mekanisme penyimpanan aman (secret manager/Play App Signing) justru menambah risiko. AAB saat ini hanya untuk internal testing. Sebelum rilis publik: buat keystore, simpan di GitHub Secrets/Play App Signing, dan dokumentasikan prosedur rotasi.

### R-03, R-04, R-06

- **R-03:** validasi otoritatif harus di server; di klien hanya validasi UX. Belum ada eksekusi berbahaya dari output AI.
- **R-04:** upgrade mayor Firebase/plugin berisiko merusak build yang sudah terverifikasi (lihat kendala classloader Week 14). Diperlukan jendela waktu khusus untuk upgrade + regresi penuh.
- **R-06:** tidak ada layar yang menampilkan token/API key utuh; `FLAG_SECURE` akan menghalangi screenshot yang dibutuhkan untuk pelaporan bug oleh tester.

## 4. Risiko yang Dimigrasi (Ringkasan Sebelum → Sesudah)

| ID | Sebelum | Sesudah | Bukti |
| --- | --- | --- | --- |
| R-07 | 4 (Sedang) | 1 (Rendah) | `AndroidManifest.xml`, `data_extraction_rules.xml`, `test/android_hardening_test.dart` |
| R-08 | 4 (Sedang) | 2 (Rendah) | `.gitignore`, riwayat Git bersih, secret CI |
| R-09 | 4 (Sedang) | 1 (Rendah) | `safe_logger.dart`, `test/safe_logger_test.dart` |
| R-10 | 6 (Tinggi) | 3 (Sedang) | build `--obfuscate`, workflow CI Week 15 |

Risiko dengan skor **Tinggi** turun dari 4 menjadi 2 (R-01, R-02), dan keduanya bergantung pada layanan yang belum tersedia — bukan pada kode yang dapat diperbaiki di repo ini.

## 5. Rencana Verifikasi Satu Sprint

1. **Minggu 1:** batasi API key Firebase di Google Cloud Console (package + SHA-1) dan catat bukti di laporan; jalankan `flutter pub outdated` + rencana upgrade minor.
2. **Minggu 1:** siapkan production keystore + GitHub Secrets, build `--release` dengan signing produksi, verifikasi sidik jari sertifikat.
3. **Minggu 2:** jika backend tersedia, uji negatif otorisasi (akses objek pengguna lain, token kedaluwarsa, 401/403) dan rate limiting.
4. **Minggu 2:** uji dinamis di perangkat/emulator: `adb shell run-as` untuk membandingkan SharedPreferences vs secure storage, serta verifikasi build release tidak `debuggable`.
5. **Sepanjang sprint:** jalankan CI Week 15 (format, analyze, 63 test, secret scan, build ter-obfuscate) pada setiap push.

## 6. Kesimpulan

Dari 10 risiko pada register, **4 dimigrasi** dengan bukti kode/test, **5 diterima** dengan justifikasi eksplisit, dan **1 diterima sementara** menunggu backend (R-02). Tidak ada risiko yang "hilang" tanpa keputusan; setiap penerimaan memiliki alasan teknis, pemilik, dan waktu review ulang.
