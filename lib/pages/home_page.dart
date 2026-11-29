import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/env.dart';
import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/kos_card.dart';
import 'about_page.dart';
import 'detail_page.dart';
import 'form_page.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<KosProvider>().load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm() async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const FormPage()),
    );
    if (saved == true && mounted) {
      context.read<KosProvider>().load();
    }
  }

  Future<void> _openDetail(Kos kos) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => DetailPage(kos: kos)),
    );
    if (mounted) context.read<KosProvider>().load();
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Tentang',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(builder: (_) => const AboutPage()),
            ),
          ),
          if (auth.isLoggedIn)
            IconButton(
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout),
              onPressed: () async {
                final ScaffoldMessengerState messenger =
                    ScaffoldMessenger.of(context);
                await auth.signOut();
                messenger.showSnackBar(
                  const SnackBar(content: Text('Berhasil keluar.')),
                );
              },
            )
          else
            TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(builder: (_) => const LoginPage()),
              ),
              child: const Text(
                'Masuk',
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      floatingActionButton: auth.isLoggedIn
          ? FloatingActionButton.extended(
              onPressed: _openForm,
              backgroundColor: AppColors.ink,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_home_work_outlined),
              label: const Text('Tambah Kos'),
            )
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: context.read<KosProvider>().load,
          color: AppColors.forest,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: <Widget>[
              if (!Env.isConfigured) const _DemoBanner(),
              _BuildSearch(controller: _searchController),
              const SizedBox(height: 12),
              const _PriceFilter(),
              const SizedBox(height: 12),
              Consumer<KosProvider>(
                builder: (BuildContext context, KosProvider provider, _) {
                  if (provider.loading && provider.totalCount == 0) {
                    return const Padding(
                      padding: EdgeInsets.all(48),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (provider.error != null) {
                    return _MessageBox(
                      icon: Icons.cloud_off_outlined,
                      text: provider.error!,
                      onRetry: provider.load,
                    );
                  }
                  if (provider.items.isEmpty) {
                    return const _MessageBox(
                      icon: Icons.search_off,
                      text: 'Belum ada kos yang cocok.',
                    );
                  }
                  return Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          '${provider.items.length} kos ditemukan',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      ...provider.items.map(
                        (Kos kos) => KosCard(
                          kos: kos,
                          onTap: () => _openDetail(kos),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        'MODE CONTOH — tidak terhubung ke Supabase. Data tidak tersimpan. '
        'Jalankan dengan --dart-define untuk uji backend.',
        style: TextStyle(fontSize: 12, color: Color(0xFF7A5B12)),
      ),
    );
  }
}

class _BuildSearch extends StatelessWidget {
  const _BuildSearch({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: context.read<KosProvider>().setKeyword,
      decoration: InputDecoration(
        hintText: 'Cari nama atau area kos',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            controller.clear();
            context.read<KosProvider>().setKeyword('');
          },
        ),
      ),
    );
  }
}

class _PriceFilter extends StatelessWidget {
  const _PriceFilter();

  @override
  Widget build(BuildContext context) {
    return Consumer<KosProvider>(
      builder: (BuildContext context, KosProvider provider, _) {
        return Wrap(
          spacing: 8,
          children: <Widget>[
            FilterChip(
              label: const Text('Semua harga'),
              selected: provider.filter.maxPrice == null,
              onSelected: (_) => provider.setMaxPrice(null),
            ),
            FilterChip(
              label: const Text('≤ Rp1 jt'),
              selected: provider.filter.maxPrice == 1000000,
              onSelected: (_) => provider.setMaxPrice(1000000),
            ),
            FilterChip(
              label: const Text('≤ Rp2 jt'),
              selected: provider.filter.maxPrice == 2000000,
              onSelected: (_) => provider.setMaxPrice(2000000),
            ),
            FilterChip(
              label: const Text('≤ Rp3 jt'),
              selected: provider.filter.maxPrice == 3000000,
              onSelected: (_) => provider.setMaxPrice(3000000),
            ),
          ],
        );
      },
    );
  }
}

class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        child: Column(
          children: <Widget>[
            Icon(icon, size: 40, color: Colors.grey),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (onRetry != null) ...<Widget>[
              const SizedBox(height: 12),
              FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
            ],
          ],
        ),
      ),
    );
  }
}
