import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/announcements/domain/entities/announcement.dart';
import 'package:campus_notify/features/announcements/domain/repositories/announcement_repository.dart';
import 'package:campus_notify/features/chat/domain/entities/chat_message.dart';
import 'package:campus_notify/features/chat/domain/repositories/ai_chat_repository.dart';
import 'package:campus_notify/features/chat/domain/usecases/ask_campus_assistant.dart';
import 'package:campus_notify/features/chat/presentation/pages/chat_page.dart';
import 'package:campus_notify/features/chat/presentation/providers/chat_providers.dart';

class _FakeAiChatRepository implements AiChatRepository {
  _FakeAiChatRepository({this.reply, this.shouldThrow = false});

  final String? reply;
  final bool shouldThrow;

  @override
  Future<({String? reply, Failure? failure})> ask({
    required String systemPrompt,
    required List<ChatMessage> history,
    required String question,
  }) async {
    if (shouldThrow) throw Exception('network error');
    return (reply: reply, failure: null);
  }
}

class _FakeAnnouncementRepository implements AnnouncementRepository {
  @override
  Future<({List<Announcement> items, Failure? failure})>
  fetchAnnouncements() async {
    return (
      items: [
        Announcement(
          id: 1,
          title: 'Jadwal kuliah berubah',
          body: 'Kelas Mobile pindah ke Ruang A2 pukul 13.00.',
          publishedAt: DateTime(2026, 12, 1),
        ),
      ],
      failure: null,
    );
  }

  @override
  Future<({Announcement? item, Failure? failure})> fetchAnnouncementById(
    String id,
  ) async {
    return (item: null, failure: null);
  }
}

Widget _buildChatPage({
  String? reply,
  bool shouldThrow = false,
}) {
  final assistant = AskCampusAssistant(
    _FakeAiChatRepository(reply: reply, shouldThrow: shouldThrow),
    _FakeAnnouncementRepository(),
  );

  return ProviderScope(
    overrides: [askCampusAssistantProvider.overrideWithValue(assistant)],
    child: const MaterialApp(home: ChatPage()),
  );
}

void main() {
  testWidgets('menampilkan empty state awal chat', (tester) async {
    await tester.pumpWidget(_buildChatPage());

    expect(find.text('Chat Asisten Kampus'), findsOneWidget);
    expect(find.text('Tanya tentang pengumuman kampus'), findsOneWidget);
    expect(find.text('Contoh: "Jadwal kuliah hari ini?"'), findsOneWidget);
  });

  testWidgets('mengirim pertanyaan menampilkan jawaban AI', (tester) async {
    await tester.pumpWidget(
      _buildChatPage(reply: 'Jadwal kuliah pukul 13.00 di Ruang A2.'),
    );

    await tester.enterText(find.byType(TextField), 'jadwal kuliah hari ini');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('jadwal kuliah hari ini'), findsOneWidget);
    expect(
      find.text('Jadwal kuliah pukul 13.00 di Ruang A2.'),
      findsOneWidget,
    );
  });

  testWidgets('menampilkan jawaban fallback saat AI error', (tester) async {
    await tester.pumpWidget(_buildChatPage(shouldThrow: true));

    await tester.enterText(find.byType(TextField), 'jadwal');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.textContaining('Mode offline (AI belum aktif)'), findsOneWidget);
    expect(find.textContaining('Jadwal kuliah berubah'), findsOneWidget);
    expect(find.byIcon(Icons.offline_bolt), findsOneWidget);
  });

  testWidgets('tidak mengirim pertanyaan kosong', (tester) async {
    await tester.pumpWidget(_buildChatPage(reply: 'tidak dipakai'));

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('Tanya tentang pengumuman kampus'), findsOneWidget);
    expect(find.text('tidak dipakai'), findsNothing);
  });

  testWidgets('tombol hapus riwayat mengosongkan chat', (tester) async {
    await tester.pumpWidget(_buildChatPage(reply: 'Jawaban AI.'));

    await tester.enterText(find.byType(TextField), 'halo');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(find.text('Jawaban AI.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Tanya tentang pengumuman kampus'), findsOneWidget);
    expect(find.text('Jawaban AI.'), findsNothing);
  });
}
