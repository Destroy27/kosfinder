import 'package:flutter/foundation.dart';

/// Pintu autentikasi yang bisa diganti di test (tanpa Supabase).
abstract class AuthGateway {
  String? get currentUserId;
  String? get currentEmail;
  Future<String> signIn({required String email, required String password});
  Future<String> signUp({required String email, required String password});
  Future<void> signOut();
}

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._gateway) {
    refresh();
  }

  final AuthGateway _gateway;

  String? _userId;
  String? _email;
  String? _error;
  String? _notice;
  bool _busy = false;

  String? get userId => _userId;
  String? get email => _email;
  bool get isLoggedIn => _userId != null;
  bool get busy => _busy;
  String? get error => _error;
  String? get notice => _notice;

  void refresh() {
    _userId = _gateway.currentUserId;
    _email = _gateway.currentEmail;
    notifyListeners();
  }

  void clearMessages() {
    _error = null;
    _notice = null;
    notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) async {
    _start();
    try {
      _userId = await _gateway.signIn(email: email.trim(), password: password);
      _email = email.trim();
      _notice = null;
      return true;
    } catch (error) {
      _error = friendlyAuthError(error);
      return false;
    } finally {
      _finish();
    }
  }

  Future<bool> signUp({required String email, required String password}) async {
    _start();
    try {
      _userId = await _gateway.signUp(email: email.trim(), password: password);
      _email = email.trim();
      _notice = isLoggedIn
          ? 'Akun berhasil dibuat.'
          : 'Akun dibuat. Silakan login (cek email jika diminta verifikasi).';
      return true;
    } catch (error) {
      _error = friendlyAuthError(error);
      return false;
    } finally {
      _finish();
    }
  }

  Future<void> signOut() async {
    await _gateway.signOut();
    _userId = null;
    _email = null;
    _error = null;
    _notice = null;
    notifyListeners();
  }

  void _start() {
    _busy = true;
    _error = null;
    _notice = null;
    notifyListeners();
  }

  void _finish() {
    _busy = false;
    notifyListeners();
  }
}

String friendlyAuthError(Object error) {
  final String text = error.toString().toLowerCase();
  if (text.contains('invalid login credentials') ||
      text.contains('invalid_credentials')) {
    return 'Email atau password salah.';
  }
  if (text.contains('user already registered') ||
      text.contains('email already')) {
    return 'Email sudah terdaftar. Silakan login.';
  }
  if (text.contains('password should be at least')) {
    return 'Password minimal 6 karakter.';
  }
  if (text.contains('unable to validate email')) {
    return 'Format email tidak valid.';
  }
  return 'Autentikasi gagal. Periksa koneksi dan coba lagi.';
}
