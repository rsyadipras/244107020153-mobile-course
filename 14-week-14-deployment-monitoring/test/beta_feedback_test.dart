import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/core/telemetry/telemetry.dart';
import 'package:campus_notify/core/telemetry/telemetry_events.dart';
import 'package:campus_notify/core/telemetry/telemetry_providers.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/domain/repositories/announcement_repository.dart';
import 'package:campus_notify/features/announcements/presentation/pages/home_page.dart';
import 'package:campus_notify/features/announcements/presentation/providers/announcement_providers.dart';

class _RecordingTelemetry implements Telemetry {
  final List<({String name, Map<String, Object>? parameters})> events = [];

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    events.add((name: name, parameters: parameters));
  }

  @override
  Future<void> recordNonFatal(
    Object error,
    StackTrace stackTrace, {
    String? reason,
  }) async {}
}

class _EmptyAnnouncementRepository implements AnnouncementRepository {
  @override
  Future<({List<Announcement> items, Failure? failure})>
  fetchAnnouncements() async {
    return (items: const <Announcement>[], failure: null);
  }

  @override
  Future<({Announcement? item, Failure? failure})> fetchAnnouncementById(
    String id,
  ) async {
    return (item: null, failure: null);
  }
}

void main() {
  testWidgets(
    'mengirim rating beta mencatat event beta_feedback_sent tanpa data pribadi',
    (tester) async {
      final telemetry = _RecordingTelemetry();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            telemetryProvider.overrideWithValue(telemetry),
            announcementRepositoryProvider.overrideWithValue(
              _EmptyAnnouncementRepository(),
            ),
          ],
          child: const MaterialApp(home: HomePage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('beta-feedback-button')));
      await tester.pumpAndSettle();
      expect(find.text('Masukan beta'), findsOneWidget);

      // Tombol kirim nonaktif sebelum rating dipilih.
      await tester.tap(find.byKey(const Key('beta-feedback-send')));
      await tester.pumpAndSettle();
      expect(telemetry.events, isEmpty);

      await tester.tap(find.byKey(const Key('beta-rating-4')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('beta-feedback-send')));
      await tester.pumpAndSettle();

      expect(telemetry.events, hasLength(1));
      final event = telemetry.events.single;
      expect(event.name, TelemetryEvents.betaFeedbackSent);
      expect(event.parameters, {'screen_name': 'home', 'rating': 4});
      expect(find.text('Terima kasih atas masukan beta Anda.'), findsOneWidget);
    },
  );
}
