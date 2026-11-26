import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../theme/app_theme.dart';
import 'form_page.dart';
import 'login_page.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.kos});

  final Kos kos;

  Future<void> _edit(BuildContext context) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => FormPage(kos: kos)),
    );
    if (saved == true && context.mounted) Navigator.of(context).pop(true);
  }

  Future<void> _delete(BuildContext context, String ownerId) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Hapus kos?'),
        content: Text('${kos.name} akan dihapus permanen.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final bool ok = await context.read<KosProvider>().delete(
      kos.id,
      ownerId: ownerId,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Kos berhasil dihapus.' : 'Penghapusan ditolak (bukan milikmu).',
        ),
      ),
    );
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();
    final bool owned = kos.isOwnedBy(auth.userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kos'),
        actions: <Widget>[
          if (owned)
            IconButton(
              tooltip: 'Ubah',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(context),
            ),
          if (owned)
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, auth.userId!),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    kos.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(icon: Icons.place_outlined, text: kos.area),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    text: kos.address.isEmpty ? 'Alamat belum diisi' : kos.address,
                  ),
                  _InfoRow(icon: Icons.attach_money, text: kos.priceLabel),
                  _InfoRow(icon: Icons.meeting_room_outlined, text: kos.roomsLabel),
                ],
              ),
            ),
          ),
          if (kos.isFull) ...<Widget>[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFDECEA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: <Widget>[
                  Icon(Icons.event_busy, color: AppColors.danger),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Penuh — kamar sedang tidak tersedia.',
                      style: TextStyle(color: AppColors.danger),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Deskripsi',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            kos.description.isEmpty ? 'Belum ada deskripsi.' : kos.description,
            style: const TextStyle(height: 1.5),
          ),
          const SizedBox(height: 24),
          if (!owned && !auth.isLoggedIn)
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const LoginPage(),
                ),
              ),
              icon: const Icon(Icons.login),
              label: const Text('Masuk untuk mengelola kos'),
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.forest),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
