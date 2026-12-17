/// Nama event Analytics yang dipakai pada fase beta.
///
/// Aturan: jangan menambahkan parameter yang memuat data pribadi
/// (email, NIM, token, isi chat, isi formulir).
class TelemetryEvents {
  const TelemetryEvents._();

  /// Pengguna membuka detail pengumuman dari beranda.
  ///
  /// Parameter: `source` (asal navigasi, mis. `home`).
  static const announcementOpened = 'announcement_opened';

  /// Pengguna mengirim penilaian beta.
  ///
  /// Parameter: `screen_name` (layar asal), `rating` (1-5).
  /// Catatan bebas TIDAK dikirim ke Analytics.
  static const betaFeedbackSent = 'beta_feedback_sent';
}
