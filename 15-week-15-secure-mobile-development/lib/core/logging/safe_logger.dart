import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Logger debug yang tidak pernah mencetak nilai sensitif dan mati di release.
///
/// Aturan:
/// - hanya menulis saat [kDebugMode] (build release tidak menghasilkan log);
/// - semua pesan diredaksi lewat [redact] sebelum ditulis;
/// - jangan pernah mengirim token/API key sebagai field log.
class SafeLogger {
  const SafeLogger._();

  static final List<RegExp> _secretPatterns = [
    // Google API key (Gemini).
    RegExp(r'AIza[0-9A-Za-z\-_]{10,}'),
    // JWT (header.payload.signature).
    RegExp(r'eyJ[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]*'),
    // Bearer / Basic auth header.
    RegExp(r'(Bearer|Basic)\s+[A-Za-z0-9._\-+/=]+', caseSensitive: false),
    // Nilai FCM/API token panjang berbasis base64url/hex.
    RegExp(r'\b[A-Za-z0-9_\-]{32,}\b'),
  ];

  static final RegExp _assignmentPattern = RegExp(
    r'''(password|passwd|token|secret|api[_-]?key)\s*([=:])\s*("[^"]*"|'[^']*'|\S+)''',
    caseSensitive: false,
  );

  /// Menyamarkan pola rahasia yang umum muncul di pesan error/log.
  static String redact(String input) {
    var output = input;
    for (final pattern in _secretPatterns) {
      output = output.replaceAll(pattern, '[REDACTED]');
    }
    return output.replaceAllMapped(
      _assignmentPattern,
      (match) => '${match.group(1)}${match.group(2)}[REDACTED]',
    );
  }

  /// Menyusun baris log yang sudah diredaksi.
  static String format(String event, {Map<String, String>? fields}) {
    final buffer = StringBuffer(redact(event));
    fields?.forEach((key, value) {
      buffer.write(' $key=${redact(value)}');
    });
    return buffer.toString();
  }

  /// Menulis log debug yang sudah diredaksi. No-op pada build release.
  static void debug(String event, {Map<String, String>? fields}) {
    if (!kDebugMode) return;
    developer.log(format(event, fields: fields), name: 'campus_notify.debug');
  }
}
