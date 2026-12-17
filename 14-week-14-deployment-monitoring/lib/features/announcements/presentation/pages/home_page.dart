import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/format.dart';
import '../../../../core/telemetry/telemetry_events.dart';
import '../../../../core/telemetry/telemetry_providers.dart';
import '../../../../routes.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../beta/presentation/widgets/beta_feedback_button.dart';
import '../../domain/entities/announcement.dart';
import '../providers/announcement_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(filteredAnnouncementsProvider);
    final query = ref.watch(announcementSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Notify'),
        actions: [
          const BetaFeedbackButton(),
          IconButton(
            tooltip: 'Chat Asisten',
            onPressed: () => context.push(AppRoutes.chat),
            icon: const Icon(Icons.chat_bubble_outline),
          ),
          IconButton(
            tooltip: 'Pengaturan AI',
            onPressed: () => context.push(AppRoutes.aiSettings),
            icon: const Icon(Icons.settings),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await ref.read(authStateProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(announcementsProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Pengumuman terbaru',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('search-announcement-field'),
              onChanged: (value) => ref
                  .read(announcementSearchQueryProvider.notifier)
                  .setQuery(value),
              decoration: const InputDecoration(
                labelText: 'Cari pengumuman',
                hintText: 'Ketik judul pengumuman',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            state.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Gagal memuat: $err')),
              data: (items) {
                if (items.isEmpty) {
                  final trimmedQuery = query.trim();
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        trimmedQuery.isEmpty
                            ? 'Belum ada pengumuman.'
                            : 'Tidak ada pengumuman yang cocok dengan '
                                  '"$trimmedQuery".',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return _AnnouncementCard(item: item);
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Praktikum Integrasi Fitur AI: chat asisten kampus dengan Gemini API + fallback offline.',
            ),
          ],
        ),
      ),
    );
  }
}

class _AnnouncementCard extends ConsumerWidget {
  const _AnnouncementCard({required this.item});

  final Announcement item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.notifications_active_outlined),
        title: Text(item.title),
        subtitle: Text('${item.body}\n${formatDate(item.publishedAt)}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ref
              .read(telemetryProvider)
              .logEvent(
                TelemetryEvents.announcementOpened,
                parameters: {'source': 'home'},
              );
          context.go(AppRoutes.announcement('${item.id ?? 1}'));
        },
      ),
    );
  }
}
