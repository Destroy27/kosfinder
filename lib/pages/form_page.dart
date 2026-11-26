import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/kos.dart';
import '../providers/auth_provider.dart';
import '../providers/kos_provider.dart';
import '../theme/app_theme.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key, this.kos});

  final Kos? kos;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _area;
  late final TextEditingController _address;
  late final TextEditingController _price;
  late final TextEditingController _rooms;
  late final TextEditingController _description;

  @override
  void initState() {
    super.initState();
    final Kos? kos = widget.kos;
    _name = TextEditingController(text: kos?.name ?? '');
    _area = TextEditingController(text: kos?.area ?? '');
    _address = TextEditingController(text: kos?.address ?? '');
    _price = TextEditingController(text: kos == null ? '' : '${kos.price}');
    _rooms = TextEditingController(text: kos == null ? '1' : '${kos.rooms}');
    _description = TextEditingController(text: kos?.description ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _address.dispose();
    _price.dispose();
    _rooms.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final String? ownerId = context.read<AuthProvider>().userId;
    if (ownerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login sebagai pemilik kos.')),
      );
      return;
    }

    final int price = int.parse(_price.text.trim());
    final int rooms = int.parse(_rooms.text.trim());
    final KosProvider provider = context.read<KosProvider>();

    final bool ok = widget.kos == null
        ? await provider.create(
            ownerId: ownerId,
            name: _name.text,
            area: _area.text,
            address: _address.text,
            price: price,
            rooms: rooms,
            description: _description.text,
          )
        : await provider.update(
            widget.kos!.copyWith(
              name: _name.text,
              area: _area.text,
              address: _address.text,
              price: price,
              rooms: rooms,
              description: _description.text,
            ),
            ownerId: ownerId,
          );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.error ?? 'Gagal menyimpan kos.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool editing = widget.kos != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Ubah Kos' : 'Tambah Kos')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nama kos'),
              validator: (String? value) => (value ?? '').trim().isEmpty
                  ? 'Nama kos wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _area,
              decoration: const InputDecoration(labelText: 'Area (mis. Singaraja)'),
              validator: (String? value) => (value ?? '').trim().isEmpty
                  ? 'Area wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              decoration: const InputDecoration(labelText: 'Alamat'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                labelText: 'Harga per bulan (angka)',
                prefixText: 'Rp ',
              ),
              validator: (String? value) {
                final int? parsed = int.tryParse((value ?? '').trim());
                if (parsed == null || parsed <= 0) {
                  return 'Harga harus angka lebih dari 0.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _rooms,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: const InputDecoration(
                labelText: 'Jumlah kamar (0 = Penuh)',
              ),
              validator: (String? value) {
                final int? parsed = int.tryParse((value ?? '').trim());
                if (parsed == null || parsed < 0) {
                  return 'Jumlah kamar harus 0 atau lebih.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),
            const SizedBox(height: 24),
            Consumer<KosProvider>(
              builder: (BuildContext context, KosProvider provider, _) {
                return FilledButton.icon(
                  onPressed: provider.loading ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(
                    provider.loading ? 'Menyimpan...' : 'Simpan Kos',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.forest,
                    minimumSize: const Size.fromHeight(48),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
