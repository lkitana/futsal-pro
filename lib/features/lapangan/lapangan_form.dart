import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/validation.dart';
import '../../data/app_store.dart';
import '../../data/models/lapangan.dart';
import '../../widgets/common.dart';
import '../../widgets/form_sheet.dart';
import '../../widgets/picker_field.dart';

Future<void> bukaFormLapangan(BuildContext context, {Lapangan? lapangan}) {
  return bukaFormSheet<void>(
    context,
    builder: (ctx) => SheetFrame(
      keterangan: 'Data lapangan',
      judul: lapangan == null ? 'Tambah lapangan' : 'Edit lapangan',
      child: _LapanganForm(lapangan: lapangan, tutup: () => Navigator.of(ctx).pop(), pesanRoot: context),
    ),
  );
}

class _LapanganForm extends StatefulWidget {
  const _LapanganForm({required this.lapangan, required this.tutup, required this.pesanRoot});

  final Lapangan? lapangan;
  final VoidCallback tutup;
  final BuildContext pesanRoot;

  @override
  State<_LapanganForm> createState() => _LapanganFormState();
}

class _LapanganFormState extends State<_LapanganForm> {
  late final _nama = TextEditingController(text: widget.lapangan?.namaLapangan ?? '');
  late final _kapasitas = TextEditingController(text: '${widget.lapangan?.kapasitas ?? 10}');
  late final _harga = TextEditingController(text: widget.lapangan == null ? '' : '${widget.lapangan!.hargaPerJam}');
  late final _deskripsi = TextEditingController(text: widget.lapangan?.deskripsi ?? '');
  late String? _jenis = widget.lapangan?.jenis ?? AppConfig.jenisLantai.first;
  late bool _tersedia = widget.lapangan?.tersedia ?? true;
  List<String> _galat = [];
  bool _menyimpan = false;

  @override
  void dispose() {
    _nama.dispose();
    _kapasitas.dispose();
    _harga.dispose();
    _deskripsi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final store = context.read<AppStore>();
    setState(() {
      _menyimpan = true;
      _galat = [];
    });
    try {
      final edit = widget.lapangan;
      await store.lapangan.save(
        LapanganInput(
          namaLapangan: _nama.text,
          jenis: _jenis ?? '',
          kapasitas: int.tryParse(_kapasitas.text) ?? 10,
          hargaPerJam: int.tryParse(_harga.text) ?? 0,
          tersedia: _tersedia,
          deskripsi: _deskripsi.text,
        ),
        id: edit?.id,
      );
      store.notifyDataChanged();
      if (!mounted) return;
      if (widget.pesanRoot.mounted) {
        tampilkanPesan(widget.pesanRoot, edit == null ? 'Lapangan berhasil ditambahkan' : 'Lapangan berhasil diperbarui');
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
    final jenisOpsi = [
      ...AppConfig.jenisLantai,
      if (_jenis != null && !AppConfig.jenisLantai.contains(_jenis)) _jenis!,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_galat.isNotEmpty) ...[
          PesanBox(_galat),
          const SizedBox(height: 16),
        ],
        Text('NAMA LAPANGAN', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        TextField(
          controller: _nama,
          style: AppText.bodyMd,
          textCapitalization: TextCapitalization.words,
          decoration: dekorasiField('Contoh: Lapangan A - Arena Pro'),
        ),
        const SizedBox(height: 16),
        Text('JENIS LANTAI', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        PickerField<String>(
          label: 'Pilih jenis lantai',
          value: _jenis,
          options: [for (final j in jenisOpsi) PickerOption(j, j)],
          onChanged: (v) => setState(() => _jenis = v),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('KAPASITAS', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _kapasitas,
                    style: AppText.bodyMd,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: dekorasiField('Kapasitas orang'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('HARGA / JAM (RP)', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _harga,
                    style: AppText.monoMd,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: dekorasiField('150000'),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('STATUS LAPANGAN', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _tersedia = true),
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _tersedia ? AppColors.statusConfirmedBg : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _tersedia ? AppColors.statusConfirmedText : AppColors.outline),
                  ),
                  child: Text(
                    'Tersedia',
                    style: AppText.bodyMd.copyWith(
                      color: _tersedia ? AppColors.statusConfirmedText : AppColors.onSurface,
                      fontWeight: _tersedia ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _tersedia = false),
                borderRadius: BorderRadius.circular(4),
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: !_tersedia ? AppColors.maintenanceBg : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: !_tersedia ? AppColors.maintenanceText : AppColors.outline),
                  ),
                  child: Text(
                    'Maintenance',
                    style: AppText.bodyMd.copyWith(
                      color: !_tersedia ? AppColors.maintenanceText : AppColors.onSurface,
                      fontWeight: !_tersedia ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('DESKRIPSI (OPSIONAL)', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        TextField(
          controller: _deskripsi,
          minLines: 2,
          maxLines: 4,
          style: AppText.bodyMd,
          decoration: dekorasiField('Fasilitas & catatan...'),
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
