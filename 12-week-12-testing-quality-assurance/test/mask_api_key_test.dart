import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/features/chat/domain/api_key_mask.dart';

void main() {
  group('maskApiKey', () {
    test('mengembalikan "Belum diatur" untuk key null', () {
      expect(maskApiKey(null), 'Belum diatur');
    });

    test('mengembalikan "Belum diatur" untuk key kosong', () {
      expect(maskApiKey(''), 'Belum diatur');
      expect(maskApiKey('   '), 'Belum diatur');
    });

    test('mengembalikan "••••" untuk key <= 4 karakter', () {
      expect(maskApiKey('ABC'), '••••');
      expect(maskApiKey('ABCD'), '••••');
    });

    test('menampilkan 4 karakter terakhir untuk key > 4 karakter', () {
      expect(maskApiKey('AIzaSyAb8RN6IUHrfwYRMwPy6LO_4DY3VU9i'), '••••••VU9i');
      expect(maskApiKey('short12345'), '••••••2345');
    });

    test('melakukan trim sebelum masking', () {
      expect(
        maskApiKey('  AIzaSyAb8RN6IUHrfwYRMwPy6LO_4DY3VU9i  '),
        '••••••VU9i',
      );
    });
  });
}
