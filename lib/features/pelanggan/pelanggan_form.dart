import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/validation.dart';
import '../../data/app_store.dart';
import '../../data/models/pelanggan.dart';
import '../../widgets/common.dart';
import '../../widgets/form_sheet.dart';

Future<void> bukaFormPelanggan(BuildContext context, {Pelanggan? pelanggan}) {
  return bukaFormSheet<void>(
    context,
    builder: (ctx) => SheetFrame(
      keterangan: 'Data pelanggan',
      judul: pelanggan == null ? 'Tambah pelanggan' : 'Edit pelanggan',
      child: _PelangganForm(pelanggan: pelanggan, tutup: () => Navigator.of(ctx).pop(), pesanRoot: context),
    ),
  );
}

class _PelangganForm extends StatefulWidget {
  const _PelangganForm({required this.pelanggan, required this.tutup, required this.pesanRoot});

  final Pelanggan? pelanggan;
  final VoidCallback tutup;
  final BuildContext pesanRoot;

  @override
  State<_PelangganForm> createState() => _PelangganFormState();
}

class _PelangganFormState extends State<_PelangganForm> {
  late final _nama = TextEditingController(text: widget.pelanggan?.nama ?? '');
  late final _email = TextEditingController(text: widget.pelanggan?.email ?? '');
  late final _telepon = TextEditingController(text: widget.pelanggan?.noTelepon ?? '');
  late final _alamat = TextEditingController(text: widget.pelanggan?.alamat ?? '');
  List<String> _galat = [];
  bool _menyimpan = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _telepon.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final store = context.read<AppStore>();
    setState(() {
      _menyimpan = true;
      _galat = [];
    });
    try {
      final edit = widget.pelanggan;
      await store.pelanggan.save(
        PelangganInput(nama: _nama.text, email: _email.text, noTelepon: _telepon.text, alamat: _alamat.text),
        id: edit?.id,
      );
      store.notifyDataChanged();
      if (!mounted) return;
      if (widget.pesanRoot.mounted) {
        tampilkanPesan(widget.pesanRoot, edit == null ? 'Pelanggan berhasil ditambahkan' : 'Data pelanggan berhasil diperbarui');
      }
      widget.tutup();
    } on ValidationException catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = e.errors;
        _menyimpan = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_galat.isNotEmpty) ...[
          PesanBox(_galat),
          const SizedBox(height: 16),
        ],
        Text('NAMA LENGKAP', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        TextField(
          controller: _nama,
          style: AppText.bodyMd,
          textCapitalization: TextCapitalization.words,
          decoration: dekorasiField('Nama lengkap pelanggan'),
        ),
        const SizedBox(height: 16),
        Text('NO. TELEPON', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        TextField(
          controller: _telepon,
          style: AppText.monoMd,
          keyboardType: TextInputType.phone,
          decoration: dekorasiField('08xxxxxxxxxx'),
        ),
        const SizedBox(height: 16),
        Text('EMAIL', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        TextField(
          controller: _email,
          style: AppText.bodyMd,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: dekorasiField('email@contoh.com'),
        ),
        const SizedBox(height: 16),
        Text('ALAMAT (OPSIONAL)', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        TextField(
          controller: _alamat,
          minLines: 2,
          maxLines: 4,
          style: AppText.bodyMd,
          decoration: dekorasiField('Alamat lengkap pelanggan...'),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: tombolNetral(tinggi: 48),
                onPressed: widget.tutup,
                child: const Text('Batal'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: tombolUtama(tinggi: 48),
                onPressed: _menyimpan ? null : _simpan,
                child: _menyimpan
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Simpan'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
