import 'package:flutter_test/flutter_test.dart';
import 'package:campus_notify/core/failures.dart';
import 'package:campus_notify/features/auth/domain/entities/auth_session.dart';
import 'package:campus_notify/features/auth/domain/repositories/auth_repository.dart';
import 'package:campus_notify/features/auth/domain/usecases/login.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.session, this.failure});

  final AuthSession? session;
  final Failure? failure;
  int loginCalls = 0;
  String? lastEmail;
  String? lastPassword;

  @override
  Future<({AuthSession? session, Failure? failure})> login({
    required String email,
    required String password,
  }) async {
    loginCalls++;
    lastEmail = email;
    lastPassword = password;
    return (session: session, failure: failure);
  }

  @override
  Future<({String? access, Failure? failure})> refresh(
    String refreshToken,
  ) async {
    return (access: null, failure: const AuthFailure('tidak digunakan'));
  }
}

void main() {
  group('Login use case', () {
    test('meneruskan email yang sudah di-trim ke repository', () async {
      final repository = FakeAuthRepository(
        session: const AuthSession(access: 'access', refresh: 'refresh'),
      );

      final result = await Login(repository)
          .call(email: '  risky@example.com  ', password: 'rahasia');

      expect(result.failure, isNull);
      expect(result.session, isNotNull);
      expect(repository.loginCalls, 1);
      expect(repository.lastEmail, 'risky@example.com');
      expect(repository.lastPassword, 'rahasia');
    });

    test('menolak email tanpa @ tanpa memanggil repository', () async {
      final repository = FakeAuthRepository();

      final result = await Login(repository)
          .call(email: 'bukan-email', password: 'rahasia');

      expect(result.failure, isA<AuthFailure>());
      expect(result.session, isNull);
      expect(repository.loginCalls, 0);
    });

    test('menolak password kurang dari 6 karakter', () async {
      final repository = FakeAuthRepository();

      final result = await Login(repository)
          .call(email: 'risky@example.com', password: '12345');

      expect(result.failure, isA<AuthFailure>());
      expect(result.session, isNull);
      expect(repository.loginCalls, 0);
    });
  });
}
