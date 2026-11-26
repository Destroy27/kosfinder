import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_provider.dart';

class SupabaseAuthGateway implements AuthGateway {
  SupabaseAuthGateway({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  String? get currentEmail => _client.auth.currentUser?.email;

  @override
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    final AuthResponse response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    final User? user = response.user ?? _client.auth.currentUser;
    if (user == null) throw Exception('Login gagal.');
    return user.id;
  }

  @override
  Future<String> signUp({
    required String email,
    required String password,
  }) async {
    final AuthResponse response = await _client.auth.signUp(
      email: email,
      password: password,
    );
    final User? user = response.user;
    if (user == null) throw Exception('Pendaftaran gagal.');
    return user.id;
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}
