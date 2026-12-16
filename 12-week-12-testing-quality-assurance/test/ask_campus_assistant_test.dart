import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/domain/repositories/announcement_repository.dart';
import 'package:campus_notify/features/chat/domain/entities/chat_message.dart';
import 'package:campus_notify/features/chat/domain/repositories/ai_chat_repository.dart';
import 'package:campus_notify/features/chat/domain/usecases/ask_campus_assistant.dart';

class FakeAiChatRepository implements AiChatRepository {
  FakeAiChatRepository({this.reply, this.failure, this.shouldThrow = false});

  final String? reply;
  final Failure? failure;
  final bool shouldThrow;
  int askCalls = 0;

  @override
  Future<({String? reply, Failure? failure})> ask({
    required String systemPrompt,
    required List<ChatMessage> history,
    required String question,
  }) async {
    askCalls++;
    if (shouldThrow) throw Exception('Network error');
    return (reply: reply, failure: failure);
  }
}

class FakeAnnouncementRepository implements AnnouncementRepository {
  FakeAnnouncementRepository({this.items = const []});

  final List<Announcement> items;

  @override
  Future<({List<Announcement> items, Failure? failure})>
  fetchAnnouncements() async {
    return (items: items, failure: null);
  }

  @override
  Future<({Announcement? item, Failure? failure})> fetchAnnouncementById(
    String id,
  ) async {
    return (item: null, failure: null);
  }
}

void main() {
  group('AskCampusAssistant', () {
    test('mengembalikan pesan dari AI jika berhasil', () async {
      final aiRepo = FakeAiChatRepository(reply: 'Jadwal kuliah pukul 13.00.');
      final announcementRepo = FakeAnnouncementRepository(
        items: [
          Announcement(
            title: 'Jadwal kuliah',
            body: 'Kelas Mobile pukul 13.00.',
            publishedAt: DateTime(2026, 12, 1),
          ),
        ],
      );
      final useCase = AskCampusAssistant(aiRepo, announcementRepo);

      final result = await useCase.call(question: 'jadwal kuliah hari ini');

      expect(result.reply, 'Jadwal kuliah pukul 13.00.');
      expect(result.usedFallback, isFalse);
      expect(aiRepo.askCalls, 1);
    });

    test('mengembalikan fallback offline jika AI error', () async {
      final aiRepo = FakeAiChatRepository(shouldThrow: true);
      final announcementRepo = FakeAnnouncementRepository(
        items: [
          Announcement(
            title: 'Jadwal kuliah',
            body: 'Kelas Mobile pukul 13.00.',
            publishedAt: DateTime(2026, 12, 1),
          ),
        ],
      );
      final useCase = AskCampusAssistant(aiRepo, announcementRepo);

      final result = await useCase.call(question: 'jadwal');

      expect(result.reply, contains('Mode offline'));
      expect(result.reply, contains('Jadwal kuliah'));
      expect(result.usedFallback, isTrue);
    });

    test('mengembalikan fallback jika AI reply kosong', () async {
      final aiRepo = FakeAiChatRepository(reply: '   ');
      final announcementRepo = FakeAnnouncementRepository(
        items: [
          Announcement(
            title: 'KRS',
            body: 'Pendaftaran KRS dibuka.',
            publishedAt: DateTime(2026, 12, 1),
          ),
        ],
      );
      final useCase = AskCampusAssistant(aiRepo, announcementRepo);

      final result = await useCase.call(question: 'krs');

      expect(result.reply, contains('Mode offline'));
      expect(result.reply, contains('KRS'));
      expect(result.usedFallback, isTrue);
    });

    test('mengembalikan pesan khusus untuk pertanyaan kosong', () async {
      final aiRepo = FakeAiChatRepository();
      final announcementRepo = FakeAnnouncementRepository();
      final useCase = AskCampusAssistant(aiRepo, announcementRepo);

      final result = await useCase.call(question: '   ');

      expect(result.reply, contains('Tulis pertanyaanmu dulu'));
      expect(result.usedFallback, isTrue);
      expect(aiRepo.askCalls, 0);
    });

    test('fallback mencocokkan kata kunci di judul atau body', () async {
      final aiRepo = FakeAiChatRepository(shouldThrow: true);
      final announcementRepo = FakeAnnouncementRepository(
        items: [
          Announcement(
            title: 'Libur semester',
            body: 'Libur dimulai 20 Desember 2026.',
            publishedAt: DateTime(2026, 12, 1),
          ),
          Announcement(
            title: 'Jadwal kuliah',
            body: 'Kelas Mobile pukul 13.00.',
            publishedAt: DateTime(2026, 12, 2),
          ),
        ],
      );
      final useCase = AskCampusAssistant(aiRepo, announcementRepo);

      final result = await useCase.call(question: 'libur');

      expect(result.reply, contains('Mode offline'));
      expect(result.reply, contains('Libur semester'));
      expect(result.usedFallback, isTrue);
    });

    test(
      'fallback mengembalikan daftar pengumuman jika query tidak cocok',
      () async {
        final aiRepo = FakeAiChatRepository(shouldThrow: true);
        final announcementRepo = FakeAnnouncementRepository(
          items: [
            Announcement(
              title: 'Jadwal kuliah',
              body: 'Kelas Mobile pukul 13.00.',
              publishedAt: DateTime(2026, 12, 1),
            ),
          ],
        );
        final useCase = AskCampusAssistant(aiRepo, announcementRepo);

        final result = await useCase.call(question: 'zzz-tidak-ada');

        expect(result.reply, contains('Mode offline'));
        expect(result.reply, contains('tidak ada pengumuman yang cocok'));
        expect(result.reply, contains('Jadwal kuliah'));
        expect(result.usedFallback, isTrue);
      },
    );
  });
}
