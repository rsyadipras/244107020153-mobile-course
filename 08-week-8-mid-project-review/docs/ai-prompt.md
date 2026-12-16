# Prompt Review AI — Minggu 8

Prompt yang digunakan untuk meminta review awal pada PR `feat/login-validation`
(mengacu pada AI Prompt Challenge jobsheet Minggu 8, dengan konteks project
`campus_notify`):

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, Firebase FCM + flutter_secure_storage + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.

Perubahan pada PR:
- Login use case (lib/features/auth/domain/usecases/login.dart) memvalidasi
  email (trim + harus mengandung @) dan password minimal 6 karakter.
- AuthRepositoryImpl.login tidak lagi melakukan validasi yang sama.
- Tambah test/login_test.dart dan widget test validasi email di
  test/widget_test.dart.

File konteks:
- lib/features/auth/domain/usecases/login.dart
- lib/features/auth/data/repositories/auth_repository_impl.dart
- lib/features/auth/presentation/pages/login_page.dart
- lib/features/announcements/presentation/providers/announcement_providers.dart
- lib/features/announcements/presentation/pages/home_page.dart
- test/login_test.dart
- test/widget_test.dart
```
