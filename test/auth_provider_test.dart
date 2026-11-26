import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/providers/auth_provider.dart';

class FakeAuthGateway implements AuthGateway {
  String? _userId;
  bool passwordSalah = false;

  @override
  String? get currentUserId => _userId;

  @override
  String? get currentEmail => _userId == null ? null : 'owner@contoh.com';

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    if (passwordSalah || password.length < 6) {
      throw Exception('Invalid login credentials');
    }
    _userId = 'user-$email';
    return _userId!;
  }

  @override
  Future<String> signUp({
    required String email,
    required String password,
  }) => signIn(email: email, password: password);

  @override
  Future<void> signOut() async => _userId = null;
}

void main() {
  test('US04-AC1: login berhasil menyimpan session', () async {
    final AuthProvider provider = AuthProvider(FakeAuthGateway());
    final bool ok = await provider.signIn(
      email: 'owner@contoh.com',
      password: 'rahasia123',
    );
    expect(ok, isTrue);
    expect(provider.isLoggedIn, isTrue);
    expect(provider.email, 'owner@contoh.com');
  });

  test('US04-AC2: password salah ditolak dengan pesan jelas', () async {
    final FakeAuthGateway gateway = FakeAuthGateway()..passwordSalah = true;
    final AuthProvider provider = AuthProvider(gateway);
    final bool ok = await provider.signIn(
      email: 'owner@contoh.com',
      password: 'salah123',
    );
    expect(ok, isFalse);
    expect(provider.error, 'Email atau password salah.');
    expect(provider.isLoggedIn, isFalse);
  });

  test('US04-AC4: logout menghapus session', () async {
    final AuthProvider provider = AuthProvider(FakeAuthGateway());
    await provider.signIn(email: 'owner@contoh.com', password: 'rahasia123');
    await provider.signOut();
    expect(provider.isLoggedIn, isFalse);
  });
}
