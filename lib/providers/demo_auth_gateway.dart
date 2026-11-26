import 'auth_provider.dart';

/// Hanya untuk MODE CONTOH (tanpa --dart-define). Bukan autentikasi nyata.
class DemoAuthGateway implements AuthGateway {
  String? _userId;
  String? _email;

  @override
  String? get currentUserId => _userId;

  @override
  String? get currentEmail => _email;

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    if (!email.contains('@') || password.length < 6) {
      throw Exception('Email atau password tidak valid.');
    }
    _userId = 'demo-$email';
    _email = email;
    return _userId!;
  }

  @override
  Future<String> signUp({
    required String email,
    required String password,
  }) => signIn(email: email, password: password);

  @override
  Future<void> signOut() async {
    _userId = null;
    _email = null;
  }
}
