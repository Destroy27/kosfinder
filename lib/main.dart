import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/env.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'providers/auth_provider.dart';
import 'providers/demo_auth_gateway.dart';
import 'providers/kos_provider.dart';
import 'providers/supabase_auth_gateway.dart';
import 'repositories/in_memory_kos_repository.dart';
import 'repositories/kos_repository.dart';
import 'repositories/supabase_kos_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Env.isConfigured) {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseKey,
    );
  }

  final AuthGateway authGateway = Env.isConfigured
      ? SupabaseAuthGateway()
      : DemoAuthGateway();
  final KosRepository kosRepository = Env.isConfigured
      ? SupabaseKosRepository()
      : InMemoryKosRepository();

  runApp(
    KosFinderApp(authGateway: authGateway, kosRepository: kosRepository),
  );
}

class KosFinderApp extends StatelessWidget {
  const KosFinderApp({
    super.key,
    required this.authGateway,
    required this.kosRepository,
  });

  final AuthGateway authGateway;
  final KosRepository kosRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authGateway),
        ),
        ChangeNotifierProvider<KosProvider>(
          create: (_) => KosProvider(kosRepository),
        ),
      ],
      child: const _AppView(),
    );
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final bool loggedIn = context.select<AuthProvider, bool>(
      (AuthProvider provider) => provider.isLoggedIn,
    );
    return MaterialApp(
      title: 'KosFinder',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: loggedIn ? const HomePage() : const LoginPage(),
    );
  }
}
