import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/jam.dart';
import '../../core/theme.dart';
import '../../data/app_store.dart';
import '../../data/models/enums.dart';
import '../../data/models/laporan.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/kpi.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});

  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  late DateTime _dari;
  late DateTime _sampai;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dari = DateTime(now.year, now.month, 1);
    _sampai = hanyaTanggal(now);
  }

  Future<LaporanData> _muat(AppStore store) => store.laporan.ambil(keyTanggal(_dari), keyTanggal(_sampai));

  void _atur(DateTime dari, DateTime sampai) => setState(() {
        _dari = hanyaTanggal(dari);
        _sampai = hanyaTanggal(sampai);
      });

  Future<void> _pilihRentang() async {
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(start: _dari, end: _sampai),
      saveText: 'TAMPILKAN',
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
    if (r != null) _atur(r.start, r.end);
  }

  Color _dotColor(BookingStatus status) {
    return switch (status) {
      BookingStatus.confirmed => AppColors.statusConfirmedText,
      BookingStatus.pending => AppColors.statusPendingText,
      BookingStatus.completed => AppColors.statusCompletedText,
      BookingStatus.cancelled => AppColors.statusCancelledText,
    };
  }

  @override
  Widget build(BuildContext context) {
    final galatTanggal = _dari.isAfter(_sampai);

    return PageBody(
      children: [
        // Date Range Selector Row
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: _pilihRentang,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.calendar_today, size: 18, color: AppColors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Text(formatTanggalDate(_dari), style: AppText.monoMd),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('s/d', style: AppText.bodyMd.warna(AppColors.textMuted)),
            ),
            Expanded(
              child: InkWell(
                onTap: _pilihRentang,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.calendar_today, size: 18, color: AppColors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Text(formatTanggalDate(_sampai), style: AppText.monoMd),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (galatTanggal)
          const PesanBox(['Tanggal mulai tidak boleh melewati tanggal akhir.'])
        else
          DataLoader<LaporanData>(
            kunci: '${keyTanggal(_dari)}|${keyTanggal(_sampai)}',
            muat: _muat,
            builder: (context, d) => _isi(d),
          ),
      ],
    );
  }

  Widget _isi(LaporanData d) {
    final r = d.ringkasan;
    final kosongs = d.detail.isEmpty;

    if (kosongs) {
      return const KosongBox('Tidak ada booking pada periode ini', ikon: Icons.assessment);
    }

    final okupansi = d.okupansi.round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 7 Stat Cards
        KpiGrid(
          kartu: [
            KpiCard(label: 'Total booking', nilai: '${r.totalBooking}'),
            KpiCard(label: 'Pendapatan', nilai: formatRupiah(r.pendapatan)),
            KpiCard(
              label: 'Pending',
              nilai: '${r.pending}',
              warnaNilai: AppColors.statusPendingText,
            ),
            KpiCard(
              label: 'Confirmed',
              nilai: '${r.confirmed}',
              warnaNilai: AppColors.statusConfirmedText,
            ),
            KpiCard(
              label: 'Completed',
              nilai: '${r.completed}',
              warnaNilai: AppColors.statusCompletedText,
            ),
            KpiCard(
              label: 'Cancelled',
              nilai: '${r.cancelled}',
              warnaNilai: AppColors.statusCancelledText,
            ),
            KpiCard(
              label: 'Okupansi',
              nilai: '$okupansi%',
              warnaNilai: AppColors.primary,
              fullWidth: true,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Rekap Per Lapangan
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rekap per lapangan', style: AppText.headlineMd),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outline),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: d.rekapLapangan.length,
                separatorBuilder: (ctx, idx) => const Divider(height: 1, color: AppColors.outline),
                itemBuilder: (ctx, idx) {
                  final l = d.rekapLapangan[idx];
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.namaLapangan, style: AppText.titleMd),
                              const SizedBox(height: 2),
                              Text(
                                '${l.totalBooking} booking | ${l.jamTerpakai} jam',
                                style: AppText.bodyMd.warna(AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatRupiah(l.pendapatan),
                          style: AppText.monoMd.warna(AppColors.onSurface),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Detail Booking
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Detail booking', style: AppText.headlineMd),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.outline),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: d.detail.length,
                separatorBuilder: (ctx, idx) => const Divider(height: 1, color: AppColors.outline),
                itemBuilder: (ctx, idx) {
                  final b = d.detail[idx];
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsets.only(top: 4, right: 12),
                          decoration: BoxDecoration(
                            color: _dotColor(b.status),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${b.kodeBooking} - ${b.namaPelanggan}',
                                style: AppText.titleMd,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${b.namaLapangan} | ${formatTanggal(b.tanggal)} ${b.rentangJam}',
                                style: AppText.bodyMd.warna(AppColors.textMuted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatRupiah(b.totalHarga),
                          style: AppText.monoMd.warna(AppColors.onSurface),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
