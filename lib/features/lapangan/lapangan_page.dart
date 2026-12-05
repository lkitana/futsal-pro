import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/validation.dart';
import '../../data/app_store.dart';
import '../../data/models/lapangan.dart';
import '../../data/stats.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/kpi.dart';
import 'lapangan_form.dart';

class _LapanganData {
  const _LapanganData(this.daftar, this.stats);

  final List<Lapangan> daftar;
  final VenueStats stats;
}

class LapanganPage extends StatelessWidget {
  const LapanganPage({super.key});

  Future<_LapanganData> _muat(AppStore store) async {
    final daftar = await store.lapangan.listAll();
    final stats = await store.lapangan.stats(DateTime.now());
    return _LapanganData(daftar, stats);
  }

  Future<void> _hapus(BuildContext context, Lapangan l) async {
    final store = context.read<AppStore>();
    final ya = await konfirmasi(
      context,
      judul: 'Hapus ${l.namaLapangan}?',
      pesan: 'Data lapangan yang dihapus tidak dapat dikembalikan.',
    );
    if (!ya || !context.mounted) return;
    try {
      await store.lapangan.delete(l.id);
      store.notifyDataChanged();
      if (context.mounted) tampilkanPesan(context, 'Berhasil dihapus');
    } on ValidationException catch (e) {
      if (context.mounted) tampilkanPesan(context, e.message, galat: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      children: [
        DataLoader<_LapanganData>(
          muat: _muat,
          builder: (context, d) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 5 Stat Cards
              KpiGrid(
                kartu: [
                  KpiCard(label: 'Total', nilai: '${d.stats.totalLapangan}'),
                  KpiCard(
                    label: 'Tersedia',
                    nilai: '${d.stats.lapanganTersedia}',
                    warnaNilai: AppColors.statusConfirmedText,
                  ),
                  KpiCard(
                    label: 'Maintenance',
                    nilai: '${d.stats.lapanganMaintenance}',
                    warnaNilai: AppColors.onSurfaceVariant,
                  ),
                  KpiCard(
                    label: 'Harga rata-rata',
                    nilai: formatRupiah(d.stats.hargaRataRata),
                  ),
                  KpiCard(
                    label: 'Utilisasi bulan ini',
                    nilai: '${formatAngka(d.stats.utilisasi)}%',
                    warnaNilai: AppColors.primary,
                    fullWidth: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Court List
              if (d.daftar.isEmpty)
                const KosongBox('Belum ada data lapangan')
              else
                Column(
                  children: [
                    for (final l in d.daftar) ...[
                      _KartuLapangan(
                        lapangan: l,
                        onEdit: () => bukaFormLapangan(context, lapangan: l),
                        onHapus: () => _hapus(context, l),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KartuLapangan extends StatelessWidget {
  const _KartuLapangan({
    required this.lapangan,
    required this.onEdit,
    required this.onHapus,
  });

  final Lapangan lapangan;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final l = lapangan;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: onEdit,
            child: Row(
              children: [
                Icon(
                  l.tersedia ? Icons.check_circle : Icons.build,
                  size: 22,
                  color: l.tersedia ? AppColors.statusConfirmedText : AppColors.brandOrange,
                ),
                const SizedBox(width: 12),
              ],
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.namaLapangan, style: AppText.titleMd),
                  const SizedBox(height: 2),
                  Text(
                    '${l.jenis} | ${l.kapasitas} orang | ${formatRupiah(l.hargaPerJam)}/jam | ${l.totalBooking} booking',
                    style: AppText.bodyMd.warna(AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error, size: 20),
            tooltip: 'Hapus ${l.namaLapangan}',
            onPressed: onHapus,
          ),
        ],
      ),
    );
  }
}
