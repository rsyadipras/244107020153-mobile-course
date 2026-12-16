import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_providers.dart';

class AiSettingsPage extends ConsumerStatefulWidget {
  const AiSettingsPage({super.key});

  @override
  ConsumerState<AiSettingsPage> createState() => _AiSettingsPageState();
}

class _AiSettingsPageState extends ConsumerState<AiSettingsPage> {
  final _controller = TextEditingController();
  bool _obscureText = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _controller.text.trim();
    if (key.isEmpty) {
      _showSnackBar('API key tidak boleh kosong.');
      return;
    }

    final result = await ref.read(saveAiApiKeyProvider).call(key);
    if (!mounted) return;

    if (result.failure != null) {
      _showSnackBar(result.failure!.message);
      return;
    }

    _controller.clear();
    ref.invalidate(aiApiKeyStatusProvider);
    _showSnackBar('API key berhasil disimpan.');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final keyStatus = ref.watch(aiApiKeyStatusProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan AI')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Google Gemini API Key',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'API key dibutuhkan untuk menggunakan asisten AI. Dapatkan key '
            'gratis di https://ai.google.dev',
          ),
          const SizedBox(height: 16),
          keyStatus.when(
            loading: () => const LinearProgressIndicator(),
            error: (err, _) => Text('Error: $err'),
            data: (status) => Card(
              child: ListTile(
                leading: Icon(
                  status == 'Belum diatur' ? Icons.key_off : Icons.check_circle,
                  color: status == 'Belum diatur' ? Colors.grey : Colors.green,
                ),
                title: const Text('Status API Key'),
                subtitle: Text(status),
              ),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _controller,
            obscureText: _obscureText,
            decoration: InputDecoration(
              labelText: 'API Key',
              hintText: 'Paste API key dari Google AI Studio',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () => setState(() => _obscureText = !_obscureText),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Simpan API Key'),
          ),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            'Privasi & Keamanan',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            '• API key disimpan aman di perangkat kamu dengan enkripsi.\n'
            '• Tidak ada data pribadi (NIM, nama, alamat) yang dikirim ke AI.\n'
            '• Hanya data pengumuman kampus yang dikirim sebagai konteks.\n'
            '• Jika AI error, aplikasi akan pakai mode offline otomatis.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Text(
            'Risiko & Biaya',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            '• Google Gemini API gratis sampai batas tertentu per bulan.\n'
            '• Jika kuota habis, chat akan otomatis pakai mode offline.\n'
            '• Mode offline hanya cari kata kunci di data lokal (tanpa AI).',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
