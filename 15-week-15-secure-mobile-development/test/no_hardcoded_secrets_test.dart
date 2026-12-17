import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final libFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();

  final secretPatterns = <String, RegExp>{
    'Google API key': RegExp(r'AIza[0-9A-Za-z\-_]{20,}'),
    'private key block': RegExp(r'-----BEGIN [A-Z ]*PRIVATE KEY-----'),
    'GitHub token': RegExp(r'ghp_[A-Za-z0-9]{20,}'),
    'AWS access key': RegExp(r'AKIA[0-9A-Z]{16}'),
  };

  test('tidak ada hardcoded secret di folder lib', () {
    final findings = <String>[];
    for (final file in libFiles) {
      final content = file.readAsStringSync();
      secretPatterns.forEach((name, pattern) {
        if (pattern.hasMatch(content)) {
          findings.add('${file.path}: $name');
        }
      });
    }
    expect(findings, isEmpty, reason: findings.join('\n'));
  });

  test('lib tidak memakai print/debugPrint untuk logging', () {
    final findings = <String>[];
    final printCall = RegExp(r'\b(debugPrint|print)\s*\(');
    for (final file in libFiles) {
      if (printCall.hasMatch(file.readAsStringSync())) {
        findings.add(file.path);
      }
    }
    expect(findings, isEmpty, reason: findings.join('\n'));
  });

  test(
    'kode produksi memakai secure storage factory, bukan default langsung',
    () {
      final rawDefaultUsage = RegExp(r'const FlutterSecureStorage\(\)');
      for (final file in libFiles) {
        // Hanya file factory yang boleh membuat FlutterSecureStorage langsung.
        if (file.path.endsWith('secure_storage.dart')) continue;
        expect(
          rawDefaultUsage.hasMatch(file.readAsStringSync()),
          isFalse,
          reason: file.path,
        );
      }
    },
  );
}
