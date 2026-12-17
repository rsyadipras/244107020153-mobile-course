import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();
  final networkConfig = File(
    'android/app/src/main/res/xml/network_security_config.xml',
  ).readAsStringSync();
  final dataExtractionRules = File(
    'android/app/src/main/res/xml/data_extraction_rules.xml',
  ).readAsStringSync();
  final gitignore = File('.gitignore').readAsStringSync();

  group('AndroidManifest hardening', () {
    test('backup dinonaktifkan', () {
      expect(manifest, contains('android:allowBackup="false"'));
      expect(manifest, contains('android:fullBackupContent="false"'));
      expect(
        manifest,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );
    });

    test('cleartext traffic ditolak dan network security config dipakai', () {
      expect(manifest, contains('android:usesCleartextTraffic="false"'));
      expect(
        manifest,
        contains(
          'android:networkSecurityConfig="@xml/network_security_config"',
        ),
      );
    });

    test('tidak ada flag debuggable pada manifest utama', () {
      expect(manifest, isNot(contains('android:debuggable="true"')));
    });

    test('hanya activity launcher yang exported', () {
      final exportedCount = RegExp(r'android:exported="true"')
          .allMatches(manifest)
          .length;
      expect(exportedCount, 1);
      expect(manifest, contains('android.intent.category.LAUNCHER'));
    });
  });

  group('Network security config', () {
    test('menolak cleartext dan hanya mempercayai CA sistem', () {
      expect(networkConfig, contains('cleartextTrafficPermitted="false"'));
      expect(networkConfig, contains('src="system"'));
      expect(networkConfig, isNot(contains('src="user"')));
    });
  });

  group('Data extraction rules', () {
    test('mengecualikan cloud backup dan device transfer', () {
      expect(dataExtractionRules, contains('<cloud-backup>'));
      expect(dataExtractionRules, contains('<device-transfer>'));
      expect(
        RegExp(r'<exclude\s+domain="sharedpref"')
            .allMatches(dataExtractionRules),
        isNotEmpty,
      );
    });
  });

  group('Repository hygiene', () {
    test('file konfigurasi lokal dan keystore diabaikan Git', () {
      expect(gitignore, contains('google-services.json'));
      expect(gitignore, contains('*.jks'));
      expect(gitignore, contains('*.keystore'));
      expect(gitignore, contains('android/key.properties'));
    });
  });
}
