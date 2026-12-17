/// Kontrak telemetri rilis.
///
/// Hanya boleh membawa data non-sensitif:
/// - nama event yang sudah didokumentasikan di `TelemetryEvents`;
/// - parameter kategorikal/angka (mis. `screen_name`, `rating`);
/// - pesan error teknis tanpa token, email, ID pengguna, atau isi formulir.
abstract class Telemetry {
  /// Mencatat event Analytics non-sensitif.
  Future<void> logEvent(String name, {Map<String, Object>? parameters});

  /// Mencatat error non-fatal ke Crashlytics.
  Future<void> recordNonFatal(
    Object error,
    StackTrace stackTrace, {
    String? reason,
  });
}

/// Implementasi kosong untuk test atau lingkungan tanpa Firebase.
class NoopTelemetry implements Telemetry {
  const NoopTelemetry();

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {}

  @override
  Future<void> recordNonFatal(
    Object error,
    StackTrace stackTrace, {
    String? reason,
  }) async {}
}
