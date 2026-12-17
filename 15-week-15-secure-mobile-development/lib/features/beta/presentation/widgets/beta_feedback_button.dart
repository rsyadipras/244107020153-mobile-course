import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/telemetry/telemetry_events.dart';
import '../../../../core/telemetry/telemetry_providers.dart';

/// Tombol masukan beta.
///
/// Hanya mengirim rating 1-5 dan nama layar ke Analytics.
/// Tidak ada teks bebas, email, atau identitas pengguna yang dikirim.
class BetaFeedbackButton extends ConsumerWidget {
  const BetaFeedbackButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      key: const Key('beta-feedback-button'),
      tooltip: 'Masukan beta',
      icon: const Icon(Icons.feedback_outlined),
      onPressed: () => _openDialog(context, ref),
    );
  }

  Future<void> _openDialog(BuildContext context, WidgetRef ref) async {
    var rating = 0;
    final selected = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Masukan beta'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Seberapa puas Anda dengan build beta ini? '
                    'Penilaian dikirim tanpa data pribadi.',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final value = index + 1;
                      return IconButton(
                        key: Key('beta-rating-$value'),
                        tooltip: '$value bintang',
                        onPressed: () => setState(() => rating = value),
                        icon: Icon(
                          value <= rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                        ),
                      );
                    }),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  key: const Key('beta-feedback-send'),
                  onPressed: rating == 0
                      ? null
                      : () => Navigator.of(dialogContext).pop(rating),
                  child: const Text('Kirim'),
                ),
              ],
            );
          },
        );
      },
    );

    if (selected == null) return;

    await ref
        .read(telemetryProvider)
        .logEvent(
          TelemetryEvents.betaFeedbackSent,
          parameters: {'screen_name': 'home', 'rating': selected},
        );

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Terima kasih atas masukan beta Anda.')),
    );
  }
}
