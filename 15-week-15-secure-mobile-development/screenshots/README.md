# Screenshots — Week 15

Folder ini diwarisi dari minggu-minggu sebelumnya (mis. `chatbot-response.jpeg`, `flutter-anaylze-test.png`) dan **bukan** bukti pengerjaan Week 15.

Week 15 **tidak menambahkan screenshot baru** karena lingkungan pengerjaan tidak memiliki perangkat/emulator Android (`flutter devices` hanya menampilkan Windows, Chrome, dan Edge). Sesuai aturan jobsheet, tidak ada bukti pengujian yang dibuat-buat.

Bukti Week 15 yang benar-benar dijalankan:

- output `dart format`, `flutter analyze --fatal-infos`, dan `flutter test` (63 test) — lihat `README.md` Bagian *Bukti*;
- test keamanan yang dapat dibaca langsung: `test/no_hardcoded_secrets_test.dart`, `test/safe_logger_test.dart`, `test/android_hardening_test.dart`, `test/token_store_test.dart`;
- konfigurasi Android yang diuji: `android/app/src/main/AndroidManifest.xml`, `res/xml/network_security_config.xml`, `res/xml/data_extraction_rules.xml`;
- artefak build release ter-obfuscate (`build/app/outputs/bundle/release/app-release.aab`) beserta ukuran dan SHA-256.

Jika nanti perangkat/emulator tersedia, screenshot yang perlu diambil (nama file yang disarankan):

1. `01-manifest-hardened.png` — isi `AndroidManifest.xml` setelah hardening.
2. `02-secure-storage-demo.png` — perbandingan `shared_prefs` vs secure storage lewat `adb shell run-as` (nilai disamarkan).
3. `03-obfuscated-build.png` — output build `--obfuscate --split-debug-info`.
4. `04-test-security.png` — hasil `flutter test` untuk test keamanan.

Jangan menyertakan token, API key, email, atau data pribadi asli pada screenshot.
