import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/validation.dart';
import '../../data/app_store.dart';
import '../../data/models/pelanggan.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/kpi.dart';
import 'pelanggan_form.dart';

class _PelangganData {
  const _PelangganData(this.daftar);

  final List<Pelanggan> daftar;
}

class PelangganPage extends StatelessWidget {
  const PelangganPage({super.key});

  Future<_PelangganData> _muat(AppStore store) async {
    final daftar = await store.pelanggan.listAll();
    return _PelangganData(daftar);
  }

  Future<void> _hapus(BuildContext context, Pelanggan p) async {
    final store = context.read<AppStore>();
    final ya = await konfirmasi(
      context,
      judul: 'Hapus ${p.nama}?',
      pesan: 'Data pelanggan yang dihapus tidak dapat dikembalikan.',
    );
    if (!ya || !context.mounted) return;
    try {
      await store.pelanggan.delete(p.id);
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
        DataLoader<_PelangganData>(
          muat: _muat,
          builder: (context, d) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1 Stat Card
              KpiCard(
                label: 'Total pelanggan',
                nilai: '${d.daftar.length}',
                fullWidth: true,
              ),
              const SizedBox(height: 12),

              // Customer List
              if (d.daftar.isEmpty)
                const KosongBox('Belum ada data pelanggan')
              else
                Column(
                  children: [
                    for (final p in d.daftar) ...[
                      _KartuPelanggan(
                        pelanggan: p,
                        onEdit: () => bukaFormPelanggan(context, pelanggan: p),
                        onHapus: () => _hapus(context, p),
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

class _KartuPelanggan extends StatelessWidget {
  const _KartuPelanggan({
    required this.pelanggan,
    required this.onEdit,
    required this.onHapus,
  });

  final Pelanggan pelanggan;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final p = pelanggan;
    final infoList = <String>[
      if (p.email.isNotEmpty) p.email,
      p.noTelepon,
      '${p.totalBooking} booking',
    ];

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
            child: const Row(
              children: [
                Icon(Icons.person, size: 22, color: AppColors.onSurfaceVariant),
                SizedBox(width: 12),
              ],
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: onEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.nama, style: AppText.titleMd),
                  const SizedBox(height: 2),
                  Text(
                    infoList.join(' | '),
                    style: AppText.bodyMd.warna(AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppColors.error, size: 20),
            tooltip: 'Hapus ${p.nama}',
            onPressed: onHapus,
          ),
        ],
      ),
    );
  }
}
