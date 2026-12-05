import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/jam.dart';
import '../../core/theme.dart';
import '../../data/app_store.dart';
import '../../data/models/booking.dart';
import '../../data/models/enums.dart';
import '../../data/models/lapangan.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/kpi.dart';
import '../booking/booking_form.dart';

enum _JadwalFilter { semua, tersedia, maintenance }

class _JadwalData {
  const _JadwalData(this.lapangan, this.bookings, this.pendapatanBulan);

  final List<Lapangan> lapangan;
  final List<Booking> bookings;
  final int pendapatanBulan;
}

class JadwalPage extends StatefulWidget {
  const JadwalPage({super.key});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  DateTime _tanggal = hanyaTanggal(DateTime.now());
  _JadwalFilter _filter = _JadwalFilter.semua;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<_JadwalData> _muat(AppStore store) async {
    final key = keyTanggal(_tanggal);
    final lapangan = await store.lapangan.listAll();
    final bookings = await store.booking.listByDate(key);
    final pendapatan = await store.booking.pendapatanBulan(key);
    return _JadwalData(lapangan, bookings, pendapatan);
  }

  void _geser(int hari) => setState(() => _tanggal = DateTime(_tanggal.year, _tanggal.month, _tanggal.day + hari));

  Future<void> _pilihTanggal() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal,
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
    if (d != null) setState(() => _tanggal = hanyaTanggal(d));
  }

  void _bukaEdit(Booking b) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingFormPage(existing: b)));
  }

  void _bukaBaru(Lapangan l, int jam) {
    bukaBookingCepat(
      context,
      tanggal: keyTanggal(_tanggal),
      lapanganId: l.id,
      jam: jam,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      children: [
        DataLoader<_JadwalData>(
          kunci: keyTanggal(_tanggal),
          muat: _muat,
          builder: (context, data) => _isi(context, data),
        ),
      ],
    );
  }

  Widget _isi(BuildContext context, _JadwalData data) {
    final semua = data.lapangan;
    final jumlahTersedia = semua.where((l) => l.tersedia).length;

    final tampil = switch (_filter) {
      _JadwalFilter.semua => semua,
      _JadwalFilter.tersedia => semua.where((l) => l.tersedia).toList(),
      _JadwalFilter.maintenance => semua.where((l) => !l.tersedia).toList(),
    };

    final bookings = data.bookings;
    final pending = bookings.where((b) => b.status == BookingStatus.pending).length;
    final omset = bookings.fold<int>(0, (s, b) => s + b.totalHarga);
    final jamTerpakai = bookings.fold<int>(0, (s, b) => s + b.durasiJam);
    final kapasitasJam = jumlahTersedia * AppConfig.jamOperasionalPerHari;
    final okupansi = kapasitasJam > 0 ? (jamTerpakai / kapasitasJam * 100).round() : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Date Navigator
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.outline),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: AppColors.onSurface),
                onPressed: () => _geser(-1),
                tooltip: 'Hari sebelumnya',
              ),
              InkWell(
                onTap: _pilihTanggal,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Text(formatTanggalHari(_tanggal), style: AppText.titleMd),
                    ],
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right, color: AppColors.onSurface),
                onPressed: () => _geser(1),
                tooltip: 'Hari berikutnya',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 5 Stat Cards
        KpiGrid(
          kartu: [
            KpiCard(label: 'Booking hari ini', nilai: '${bookings.length}'),
            KpiCard(label: 'Pending', nilai: '$pending'),
            KpiCard(label: 'Estimasi omset', nilai: formatRupiah(omset)),
            KpiCard(label: 'Pendapatan bulan ini', nilai: formatRupiah(data.pendapatanBulan)),
            KpiCard(
              label: 'Okupansi',
              nilai: '$okupansi%',
              warnaNilai: AppColors.primary,
              fullWidth: true,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Filter Chips
        Row(
          children: [
            _filterChip(_JadwalFilter.semua, 'semua'),
            const SizedBox(width: 8),
            _filterChip(_JadwalFilter.tersedia, 'tersedia'),
            const SizedBox(width: 8),
            _filterChip(_JadwalFilter.maintenance, 'maintenance'),
          ],
        ),
        const SizedBox(height: 12),

        // Court Schedule Cards
        if (tampil.isEmpty)
          const KosongBox('Tidak ada lapangan pada filter ini.')
        else
          Column(
            children: [
              for (final court in tampil) ...[
                _kartuJadwalLapangan(court, bookings),
                const SizedBox(height: 12),
              ],
            ],
          ),
      ],
    );
  }

  Widget _filterChip(_JadwalFilter filter, String label) {
    final aktif = _filter == filter;
    return InkWell(
      onTap: () => setState(() => _filter = filter),
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: aktif ? AppColors.primary : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(4),
          border: aktif ? null : Border.all(color: AppColors.outline),
        ),
        child: Text(
          label,
          style: AppText.bodyMd.copyWith(
            fontWeight: aktif ? FontWeight.w600 : FontWeight.w400,
            color: aktif ? AppColors.onPrimary : AppColors.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _kartuJadwalLapangan(Lapangan court, List<Booking> bookings) {
    final jamList = [for (var h = AppConfig.jamBuka; h < AppConfig.jamTutup; h++) h];
    final meta = '${court.jenis} | ${court.kapasitas} orang | ${formatRupiah(court.hargaPerJam)}/jam';

    Booking? cariBooking(int jam) {
      final menitMulaiSel = jam * 60;
      final menitSelesaiSel = (jam + 1) * 60;
      for (final b in bookings) {
        if (b.lapanganId == court.id && b.menitMulai < menitSelesaiSel && b.menitSelesai > menitMulaiSel) {
          return b;
        }
      }
      return null;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(court.namaLapangan, style: AppText.headlineMd),
          const SizedBox(height: 2),
          Text(
            court.tersedia ? meta : '$meta (maintenance)',
            style: AppText.bodyMd.warna(AppColors.textMuted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final h in jamList) ...[
                if (!court.tersedia)
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.maintenanceBg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${dua(h)}:00',
                      style: AppText.monoSm.warna(AppColors.maintenanceText),
                    ),
                  )
                else if (cariBooking(h) case final b?)
                  InkWell(
                    onTap: () => _bukaEdit(b),
                    borderRadius: BorderRadius.circular(4),
                    child: _chipStatusBooking(h, b),
                  )
                else
                  InkWell(
                    onTap: () => _bukaBaru(court, h),
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.outline),
                      ),
                      child: Text(
                        '${dua(h)}:00',
                        style: AppText.monoSm.warna(AppColors.onSurface),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _chipStatusBooking(int jam, Booking b) {
    final (bg, fg) = switch (b.status) {
      BookingStatus.confirmed => (AppColors.statusConfirmedBg, AppColors.statusConfirmedText),
      BookingStatus.pending => (AppColors.statusPendingBg, AppColors.statusPendingText),
      BookingStatus.completed => (AppColors.statusCompletedBg, AppColors.statusCompletedText),
      BookingStatus.cancelled => (AppColors.statusCancelledBg, AppColors.statusCancelledText),
    };

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '${dua(jam)}:00 ${b.namaPelanggan}',
        style: AppText.monoSm.warna(fg),
      ),
    );
  }
}
