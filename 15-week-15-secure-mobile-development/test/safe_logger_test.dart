import 'package:flutter_test/flutter_test.dart';

import 'package:campus_notify/core/logging/safe_logger.dart';

void main() {
  test('redact menyamarkan Google API key', () {
    const raw = 'permintaan gagal memakai AIzaSyDummyKey1234567890abcdef';

    final result = SafeLogger.redact(raw);

    expect(result, isNot(contains('AIzaSyDummyKey1234567890abcdef')));
    expect(result, contains('[REDACTED]'));
  });

  test('redact menyamarkan JWT dan header Authorization', () {
    const jwt =
        'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.signaturevalue123456';

    expect(SafeLogger.redact('token=$jwt'), isNot(contains(jwt)));
    expect(
      SafeLogger.redact('Authorization: Bearer rahasia123'),
      isNot(contains('rahasia123')),
    );
  });

  test('redact menyamarkan nilai pada assignment sensitif', () {
    expect(
      SafeLogger.redact('password=supersecret'),
      isNot(contains('supersecret')),
    );
    expect(
      SafeLogger.redact('api_key: abcdef123456'),
      isNot(contains('abcdef123456')),
    );
    expect(
      SafeLogger.redact('token=FCM-TOKEN-VALUE'),
      isNot(contains('FCM-TOKEN-VALUE')),
    );
  });

  test('redact tidak mengubah teks biasa', () {
    expect(SafeLogger.redact('fcm_token_received'), 'fcm_token_received');
    expect(SafeLogger.redact('login berhasil'), 'login berhasil');
  });

  test('format meredaksi nilai field sebelum ditulis ke log', () {
    const rawFcmToken =
        'fJ3K9sQ2LmN8pR4tV6wX1yZ0aB5cD7eF9gH2iJ4kL6mN8oP0qR2sT4uV6wX8y';

    final line = SafeLogger.format('fcm_token', fields: {'value': rawFcmToken});

    expect(line, isNot(contains(rawFcmToken)));
    expect(line, contains('value=[REDACTED]'));
  });
}
