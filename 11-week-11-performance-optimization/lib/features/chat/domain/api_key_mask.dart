String maskApiKey(String? key) {
  if (key == null || key.trim().isEmpty) return 'Belum diatur';
  final trimmed = key.trim();
  if (trimmed.length <= 4) return '••••';
  return '••••••${trimmed.substring(trimmed.length - 4)}';
}
