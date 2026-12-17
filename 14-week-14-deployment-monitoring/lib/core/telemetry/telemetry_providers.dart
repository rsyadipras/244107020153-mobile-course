import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_telemetry.dart';
import 'telemetry.dart';

/// Provider telemetri rilis.
///
/// Pada widget test, override dengan [NoopTelemetry] agar tidak
/// menyentuh Firebase.
final telemetryProvider = Provider<Telemetry>((ref) => FirebaseTelemetry());
