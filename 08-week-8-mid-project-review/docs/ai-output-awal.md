# Output Awal AI — Review PR `feat/login-validation`

Berikut output awal review AI sebelum diverifikasi dan diputuskan.

## Temuan 1 — Validasi terduplikasi di use case dan repository

- **Level:** blocker (kebenaran/arsitektur)
- **Alasan:** Setelah validasi dipindah ke `Login` use case, `AuthRepositoryImpl.login`
  masih memiliki pengecekan `!email.contains('@') || password.length < 6`.
  Dua tempat dengan aturan yang sama berisiko berbeda suatu saat (misalnya
  batas panjang password berubah di satu tempat saja).
- **Usulan:** Jadikan `Login` use case satu-satunya tempat aturan bisnis.
  Repository fokus membuat/mengembalikan sesi data.

```dart
// auth_repository_impl.dart — hapus validasi bisnis
@override
Future<({AuthSession? session, Failure? failure})> login({
  required String email,
  required String password,
}) async {
  try {
    await Future.delayed(const Duration(milliseconds: 500));
    final session = AuthSession(
      access: 'mock-access-for-$email',
      refresh: 'mock-refresh-for-$email',
    );
    return (session: session, failure: null);
  } catch (e) {
    return (session: null, failure: AuthFailure('Gagal melakukan autentikasi: $e'));
  }
}
```

## Temuan 2 — Widget test bergantung pada secure storage asli

- **Level:** saran (test)
- **Alasan:** `authStateProvider.build()` membaca `TokenStore` yang memakai
  `FlutterSecureStorage`. Di widget test, plugin tersebut tidak tersedia
  sehingga state dapat tertahan di loading dan `pumpAndSettle()` timeout.
- **Usulan:** Override `tokenStoreProvider` dengan fake `TokenStore` di test.

```dart
class _FakeTokenStore extends TokenStore {
  @override
  Future<String?> readAccess() async => null;
}

final container = ProviderContainer(
  overrides: [tokenStoreProvider.overrideWithValue(_FakeTokenStore())],
);
```

## Temuan 3 — Test belum mencakup normalisasi email

- **Level:** saran (test)
- **Alasan:** Use case melakukan `email.trim()`, tetapi belum ada test yang
  membuktikan spasi di awal/akhir dibuang dan password pendek ditolak tanpa
  memanggil repository.
- **Usulan:** Tambah test sukses (email dengan spasi) dan test gagal
  (email tanpa `@`, password < 6 karakter), lalu pastikan fake repository
  tidak terpanggil pada kasus gagal.

```dart
test('menolak email tanpa @ tanpa memanggil repository', () async {
  final repository = FakeAuthRepository();
  final result = await Login(repository).call(
    email: 'bukan-email',
    password: 'rahasia',
  );
  expect(result.failure, isA<AuthFailure>());
  expect(repository.loginCalls, 0);
});
```

## Temuan 4 — Detail pengumuman memanggil repository langsung

- **Level:** saran (arsitektur)
- **Alasan:** `announcementDetailProvider` memanggil
  `repository.fetchAnnouncementById(id)` langsung, sedangkan daftar pengumuman
  melalui `GetAnnouncements` use case. Terlihat tidak konsisten.
- **Usulan:** Buat `GetAnnouncementById` use case sebagai wrapper.

```dart
final announcementDetailProvider =
    FutureProvider.family<Announcement?, String>((ref, id) async {
  final result = await ref
      .watch(getAnnouncementByIdProvider)
      .call(id);
  if (result.failure != null) throw Exception(result.failure!.message);
  return result.item;
});
```

## Temuan 5 — Pesan error menampilkan objek exception mentah

- **Level:** saran (keterbacaan/UX)
- **Alasan:** Provider melempar `Exception(result.failure!.message)`, lalu UI
  menampilkan `Text('Gagal memuat: $err')`. Hasilnya pengguna dapat melihat
  teks ganda seperti `Gagal memuat: Exception: ...` dan detail internal.
- **Usulan:** Teruskan pesan `Failure` yang ramah atau ekstrak helper pesan
  error sebelum ditampilkan di UI.

```dart
error: (err, _) => Center(
  child: Text('Gagal memuat: ${err.toString().replaceFirst('Exception: ', '')}'),
),
```
