/// Konfigurasi publik dibaca dari --dart-define, bukan ditulis di kode.
///
/// Contoh (nilai palsu):
/// flutter run --dart-define=SUPABASE_URL=https://CONTOH.supabase.co \
///             --dart-define=SUPABASE_ANON_KEY=PUBLISHABLE_KEY_PALSU
class Env {
  const Env._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  );

  static bool get isConfigured =>
      supabaseUrl.startsWith('https://') && supabaseKey.isNotEmpty;
}
