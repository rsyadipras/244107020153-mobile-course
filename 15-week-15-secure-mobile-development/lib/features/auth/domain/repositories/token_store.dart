/// Kontrak penyimpanan token sesi.
///
/// Berada di layer domain agar presentation tidak bergantung pada plugin
/// penyimpanan platform dan dapat diganti fake saat test.
abstract interface class TokenStore {
  Future<void> save({required String access, required String refresh});

  Future<String?> readAccess();

  Future<String?> readRefresh();

  Future<void> clear();
}
