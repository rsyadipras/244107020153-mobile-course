import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Membuat [FlutterSecureStorage] dengan opsi platform yang eksplisit.
///
/// Semua data sensitif (token sesi, API key Gemini) wajib memakai instance
/// dari factory ini agar konfigurasi enkripsi tidak berbeda antar-fitur.
///
/// Catatan versi: pada `flutter_secure_storage` 11.x opsi
/// `encryptedSharedPreferences` sudah dihapus. Konstruktor default
/// [AndroidOptions] memakai RSA-OAEP (pembungkus kunci di Android Keystore)
/// + AES-GCM (enkripsi data), sehingga opsi tersebut tidak lagi diperlukan.
FlutterSecureStorage createSecureStorage() => const FlutterSecureStorage(
  aOptions: AndroidOptions(
    resetOnError: true,
    migrateOnAlgorithmChange: true,
    keyCipherAlgorithm:
        KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
    storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
  ),
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  ),
);
