import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/failures.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../../domain/repositories/ai_key_repository.dart';

class GeminiChatRepositoryImpl implements AiChatRepository {
  GeminiChatRepositoryImpl({
    required AiKeyRepository keyRepository,
    http.Client? client,
    String? endpoint,
  })  : _keyRepository = keyRepository,
        _client = client ?? http.Client(),
        _endpoint =
            endpoint ??
            'https://generativelanguage.googleapis.com/v1beta/models/'
                'gemini-2.5-flash:generateContent';

  final AiKeyRepository _keyRepository;
  final http.Client _client;
  final String _endpoint;

  @override
  Future<({String? reply, Failure? failure})> ask({
    required String systemPrompt,
    required List<ChatMessage> history,
    required String question,
  }) async {
    final apiKey = await _keyRepository.readApiKey();
    if (apiKey == null || apiKey.trim().isEmpty) {
      return (
        reply: null,
        failure: const LocalFailure(
          'API key belum diatur. Buka Pengaturan AI untuk mengaturnya.',
        ),
      );
    }

    try {
      final response = await _client
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': apiKey,
            },
            body: jsonEncode({
              'system_instruction': {
                'parts': [
                  {'text': systemPrompt},
                ],
              },
              'contents': [
                ...history.map(
                  (message) => {
                    'role': message.isUser ? 'user' : 'model',
                    'parts': [
                      {'text': message.text},
                    ],
                  },
                ),
                {
                  'role': 'user',
                  'parts': [
                    {'text': question},
                  ],
                },
              ],
              'generationConfig': {'temperature': 0.2, 'maxOutputTokens': 256},
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 401 || response.statusCode == 403) {
        return (
          reply: null,
          failure: const AuthFailure(
            'API key ditolak. Periksa kembali key Gemini kamu.',
          ),
        );
      }
      if (response.statusCode == 429) {
        return (
          reply: null,
          failure: const NetworkFailure(
            'Kuota AI sedang penuh. Coba lagi beberapa saat.',
          ),
        );
      }
      if (response.statusCode != 200) {
        return (
          reply: null,
          failure: NetworkFailure(
            'Gagal memanggil AI (kode ${response.statusCode}).',
          ),
        );
      }

      final text = _extractText(jsonDecode(response.body));
      if (text == null) {
        return (
          reply: null,
          failure: const NetworkFailure('Respons AI tidak valid.'),
        );
      }
      return (reply: text, failure: null);
    } on TimeoutException {
      return (
        reply: null,
        failure: const NetworkFailure('Layanan AI terlalu lama merespons.'),
      );
    } on FormatException {
      return (
        reply: null,
        failure: const NetworkFailure('Respons AI tidak valid.'),
      );
    } catch (_) {
      return (
        reply: null,
        failure: const NetworkFailure('Tidak dapat terhubung ke layanan AI.'),
      );
    }
  }

  String? _extractText(Object? data) {
    if (data is! Map) return null;
    final candidates = data['candidates'];
    if (candidates is! List || candidates.isEmpty) return null;

    final first = candidates.first;
    if (first is! Map) return null;
    final content = first['content'];
    if (content is! Map) return null;

    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return null;

    final firstPart = parts.first;
    if (firstPart is! Map) return null;
    final text = firstPart['text'];
    if (text is! String || text.trim().isEmpty) return null;
    return text.trim();
  }
}
