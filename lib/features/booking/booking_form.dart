import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/jam.dart';
import '../../core/theme.dart';
import '../../core/validation.dart';
import '../../data/app_store.dart';
import '../../data/models/booking.dart';
import '../../data/models/enums.dart';
import '../../data/models/lapangan.dart';
import '../../data/models/pelanggan.dart';
import '../../widgets/common.dart';
import '../../widgets/form_sheet.dart';
import '../../widgets/picker_field.dart';

class _Rujukan {
  const _Rujukan(this.pelanggan, this.lapangan);

  final List<Pelanggan> pelanggan;
  final List<Lapangan> lapangan;
}

class BookingForm extends StatefulWidget {
  const BookingForm({
    super.key,
    required this.onSaved,
    this.existing,
    this.tanggalAwal,
    this.lapanganAwal,
    this.jamMulaiAwal,
    this.onCancel,
  });

  final void Function(Booking booking, bool baru) onSaved;
  final Booking? existing;
  final String? tanggalAwal;
  final int? lapanganAwal;
  final int? jamMulaiAwal;
  final VoidCallback? onCancel;

  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> {
  late Future<_Rujukan> _rujukan;
  final _catatan = TextEditingController();

  int? _pelangganId;
  int? _lapanganId;
  late String _tanggal;
  late int _jamMulai;
  late int _jamSelesai;
  BookingStatus _status = BookingStatus.confirmed;

  List<String> _galat = [];
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _pelangganId = e.pelangganId;
      _lapanganId = e.lapanganId;
      _tanggal = e.tanggal;
      _jamMulai = menitDariJam(e.jamMulai) ~/ 60;
      _jamSelesai = (menitDariJam(e.jamSelesai) + 59) ~/ 60;
      _status = e.status;
      _catatan.text = e.catatan;
    } else {
      _lapanganId = widget.lapanganAwal;
      _tanggal = widget.tanggalAwal ?? keyTanggal(DateTime.now());
      _jamMulai = widget.jamMulaiAwal ?? AppConfig.jamBuka;
      _jamSelesai = (_jamMulai + 2).clamp(AppConfig.jamBuka + 1, AppConfig.jamTutup).toInt();
    }

    final store = context.read<AppStore>();
    _rujukan = _muat(store);
  }

  Future<_Rujukan> _muat(AppStore store) async {
    final pelanggan = await store.pelanggan.listAll();
    final lapangan = await store.lapangan.listUntukBooking(sertakanId: widget.existing?.lapanganId);
    if (_lapanganId == null && lapangan.isNotEmpty) _lapanganId = lapangan.first.id;
    if (_pelangganId == null && pelanggan.isNotEmpty) _pelangganId = pelanggan.first.id;
    return _Rujukan(
      pelanggan..sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase())),
      lapangan,
    );
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  String _jam(int h) => '${dua(h)}:00:00';

  Future<void> _pilihTanggal() async {
    final d = await showDatePicker(
      context: context,
      initialDate: parseTanggal(_tanggal),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.onPrimary,
              surface: AppColors.surfaceCard,
              onSurface: AppColors.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (d != null) setState(() => _tanggal = keyTanggal(d));
  }

  void _gantiMulai(int h) {
    setState(() {
      _jamMulai = h;
      if (_jamSelesai <= _jamMulai) _jamSelesai = _jamMulai + 1;
    });
  }

  Future<void> _simpan() async {
    final store = context.read<AppStore>();
    setState(() {
      _menyimpan = true;
      _galat = [];
    });
    try {
      final hasil = await store.booking.save(
        BookingInput(
          pelangganId: _pelangganId ?? 0,
          lapanganId: _lapanganId ?? 0,
          tanggal: _tanggal,
          jamMulai: _jam(_jamMulai),
          jamSelesai: _jam(_jamSelesai),
          status: _status,
          catatan: _catatan.text,
        ),
        id: widget.existing?.id,
      );
      store.notifyDataChanged();
      if (!mounted) return;
      widget.onSaved(hasil, widget.existing == null);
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
    return FutureBuilder<_Rujukan>(
      future: _rujukan,
      builder: (context, snap) {
        if (snap.hasError) {
          return Text('Gagal memuat data: ${snap.error}', style: AppText.bodyMd.warna(AppColors.error));
        }
        if (!snap.hasData) {
          return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
        }
        return _isi(snap.data!);
      },
    );
  }

  Widget _isi(_Rujukan r) {
    Lapangan? lapanganTerpilih;
    for (final l in r.lapangan) {
      if (l.id == _lapanganId) lapanganTerpilih = l;
    }
    final durasi = _jamSelesai - _jamMulai;
    int? total;
    if (lapanganTerpilih != null && durasi > 0) {
      total = durasi * lapanganTerpilih.hargaPerJam;
      final e = widget.existing;
      if (e != null && e.lapanganId == _lapanganId && e.durasiJam == durasi) total = e.totalHarga;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_galat.isNotEmpty) ...[
          PesanBox(_galat),
          const SizedBox(height: 16),
        ],

        // Pelanggan
        Text('PELANGGAN', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        if (r.pelanggan.isEmpty)
          Text('Belum ada pelanggan. Tambahkan dulu di menu Pelanggan.', style: AppText.bodyMd.warna(AppColors.error))
        else
          PickerField<int>(
            label: 'Pilih pelanggan',
            value: _pelangganId,
            options: [for (final p in r.pelanggan) PickerOption(p.id, '${p.nama} (${p.noTelepon})')],
            onChanged: (v) => setState(() => _pelangganId = v),
          ),
        const SizedBox(height: 16),

        // Lapangan
        Text('LAPANGAN', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        if (r.lapangan.isEmpty)
          Text('Tidak ada lapangan yang tersedia.', style: AppText.bodyMd.warna(AppColors.error))
        else
          PickerField<int>(
            label: 'Pilih lapangan',
            value: _lapanganId,
            options: [
              for (final l in r.lapangan)
                PickerOption(l.id, '${l.namaLapangan} (${formatRupiah(l.hargaPerJam)}/jam)'),
            ],
            onChanged: (v) => setState(() => _lapanganId = v),
          ),
        const SizedBox(height: 16),

        // Tanggal
        Text('TANGGAL', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        InkWell(
          onTap: _pilihTanggal,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(formatTanggal(_tanggal), style: AppText.bodyMd),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Jam Mulai & Selesai
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('JAM MULAI', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  PickerField<int>(
                    label: 'Mulai',
                    value: _jamMulai,
                    options: [
                      for (var h = AppConfig.jamBuka; h < AppConfig.jamTutup; h++)
                        PickerOption(h, '${dua(h)}:00'),
                    ],
                    onChanged: _gantiMulai,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('JAM SELESAI', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  PickerField<int>(
                    label: 'Selesai',
                    value: _jamSelesai,
                    options: [
                      for (var h = AppConfig.jamBuka + 1; h <= AppConfig.jamTutup; h++)
                        PickerOption(h, '${dua(h)}:00'),
                    ],
                    onChanged: (v) => setState(() => _jamSelesai = v),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Status
        Text('STATUS', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        PickerField<BookingStatus>(
          label: 'Pilih status',
          value: _status,
          options: [for (final s in BookingStatus.values) PickerOption(s, s.value)],
          onChanged: (v) => setState(() => _status = v),
        ),
        const SizedBox(height: 16),

        // Catatan
        Text('CATATAN', style: AppText.labelSm.warna(AppColors.onSurfaceVariant)),
        const SizedBox(height: 6),
        TextField(
          controller: _catatan,
          minLines: 2,
          maxLines: 4,
          style: AppText.bodyMd,
          decoration: dekorasiField('Catatan tambahan (opsional)...'),
        ),
        const SizedBox(height: 16),

        // Ringkasan Biaya Box
        if (total != null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Durasi', style: AppText.bodyMd.warna(AppColors.textMuted)),
                    Text('$durasi jam', style: AppText.monoMd),
                  ],
                ),
                const SizedBox(height: 4),
                if (lapanganTerpilih != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Harga per jam', style: AppText.bodyMd.warna(AppColors.textMuted)),
                      Text(formatRupiah(lapanganTerpilih.hargaPerJam), style: AppText.monoMd),
                    ],
                  ),
                const Divider(height: 16, color: AppColors.outline),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('TOTAL BIAYA', style: AppText.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                    Text(formatRupiah(total), style: AppText.monoLg.tebal.warna(AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),

        // Buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: tombolNetral(tinggi: 48),
                onPressed: widget.onCancel ?? () => Navigator.of(context).pop(),
                child: const Text('Batal'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: tombolUtama(tinggi: 48),
                onPressed: _menyimpan || r.pelanggan.isEmpty || r.lapangan.isEmpty ? null : _simpan,
                child: _menyimpan
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Simpan Booking'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Task Flow Page for Form Booking
class BookingFormPage extends StatelessWidget {
  const BookingFormPage({super.key, this.existing});

  final Booking? existing;

  @override
  Widget build(BuildContext context) {
    final isEdit = existing != null;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBar(
          backgroundColor: AppColors.brandOrange,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.onPrimary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            isEdit ? 'Edit booking' : 'Booking baru',
            style: AppText.headlineLg.warna(AppColors.onPrimary),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Kasir: ${AppConfig.kasirNama}',
                  style: AppText.labelSm.warna(AppColors.onPrimary),
                ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outline),
              ),
              child: BookingForm(
                existing: existing,
                onSaved: (b, baru) {
                  tampilkanPesan(context, baru ? 'Booking ${b.kodeBooking} berhasil dibuat!' : 'Booking berhasil diperbarui!');
                  Navigator.of(context).pop();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Booking cepat dari sel kosong grid Jadwal
Future<void> bukaBookingCepat(
  BuildContext context, {
  required String tanggal,
  required int lapanganId,
  required int jam,
}) {
  return bukaFormSheet<void>(
    context,
    builder: (ctx) => SheetFrame(
      judul: 'Booking baru',
      keterangan: 'Lokasi: ${AppConfig.namaGor}',
      child: BookingForm(
        tanggalAwal: tanggal,
        lapanganAwal: lapanganId,
        jamMulaiAwal: jam,
        onSaved: (b, baru) {
          tampilkanPesan(context, 'Booking ${b.kodeBooking} berhasil dibuat!');
          Navigator.of(ctx).pop();
        },
        onCancel: () => Navigator.of(ctx).pop(),
      ),
    ),
  );
}
