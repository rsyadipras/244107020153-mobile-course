import '../../../../core/failures.dart';
import '../../../announcements/domain/entities/announcement.dart';
import '../../../announcements/domain/repositories/announcement_repository.dart';
import '../entities/chat_message.dart';
import '../repositories/ai_chat_repository.dart';

const campusAssistantSystemPrompt =
    'Kamu adalah asisten kampus Campus Notify. Jawab dalam Bahasa Indonesia, '
    'singkat (maksimal 2 kalimat), dan hanya berdasarkan data pengumuman yang '
    'diberikan. Jangan meminta atau mengulang data pribadi pengguna. Jika '
    'informasi tidak tersedia, katakan bahwa datanya belum ada.';

class AskCampusAssistant {
  const AskCampusAssistant(this._aiRepository, this._announcementRepository);

  final AiChatRepository _aiRepository;
  final AnnouncementRepository _announcementRepository;

  Future<({String reply, bool usedFallback})> call({
    required String question,
    List<ChatMessage> history = const [],
  }) async {
    final trimmed = question.trim();
    if (trimmed.isEmpty) {
      return (
        reply: 'Tulis pertanyaanmu dulu ya, misalnya "jadwal kuliah".',
        usedFallback: true,
      );
    }

    final announcementsResult = await _announcementRepository
        .fetchAnnouncements();
    final announcements = announcementsResult.items;
    final systemPrompt = _buildSystemPrompt(announcements);

    ({String? reply, Failure? failure}) aiResult;
    try {
      aiResult = await _aiRepository.ask(
        systemPrompt: systemPrompt,
        history: history,
        question: trimmed,
      );
    } catch (_) {
      aiResult = (
        reply: null,
        failure: const NetworkFailure('Layanan AI tidak tersedia.'),
      );
    }

    final reply = aiResult.reply?.trim();
    if (aiResult.failure == null && reply != null && reply.isNotEmpty) {
      return (reply: reply, usedFallback: false);
    }

    return (reply: _buildFallback(trimmed, announcements), usedFallback: true);
  }

  String _buildSystemPrompt(List<Announcement> announcements) {
    final context = announcements.isEmpty
        ? '- Tidak ada pengumuman aktif.'
        : announcements
              .map((item) => '- ${item.title}: ${item.body}')
              .join('\n');
    return '$campusAssistantSystemPrompt\n\n'
        'Data pengumuman kampus saat ini:\n$context';
  }

  String _buildFallback(String question, List<Announcement> announcements) {
    if (announcements.isEmpty) {
      return 'Mode offline (AI belum aktif): belum ada data pengumuman.';
    }

    final normalized = question.toLowerCase();
    final words = normalized
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 3)
        .toList();
    final matches = announcements.where((item) {
      final title = item.title.toLowerCase();
      final body = item.body.toLowerCase();
      return title.contains(normalized) ||
          body.contains(normalized) ||
          words.any((word) => title.contains(word) || body.contains(word));
    }).toList();

    if (matches.isNotEmpty) {
      final lines = matches
          .take(2)
          .map((item) => '${item.title}: ${item.body}')
          .join('\n');
      return 'Mode offline (AI belum aktif):\n$lines';
    }

    final titles = announcements.map((item) => item.title).join(', ');
    return 'Mode offline (AI belum aktif): tidak ada pengumuman yang cocok. '
        'Pengumuman tersedia: $titles.';
  }
}
