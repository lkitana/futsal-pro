import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../core/validation.dart';
import '../../data/app_store.dart';
import '../../data/models/booking.dart';
import '../../data/models/enums.dart';
import '../../widgets/common.dart';
import '../../widgets/data_loader.dart';
import '../../widgets/kpi.dart';
import 'booking_form.dart';

class _BookingData {
  const _BookingData(this.daftar, this.stats);

  final List<Booking> daftar;
  final BookingStats stats;
}

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _cari = TextEditingController();
  BookingStatus? _statusFilter;
  String _kata = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _cari.dispose();
    super.dispose();
  }

  Future<_BookingData> _muat(AppStore store) async {
    final daftar = await store.booking.search(query: _kata, status: _statusFilter);
    final stats = await store.booking.stats();
    return _BookingData(daftar, stats);
  }

  void _bukaForm([Booking? b]) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingFormPage(existing: b)));
  }

  Future<void> _hapus(Booking b) async {
    final store = context.read<AppStore>();
    final ya = await konfirmasi(
      context,
      judul: 'Hapus booking ${b.kodeBooking}?',
      pesan: 'Data booking yang dihapus tidak dapat dikembalikan.',
      tombol: 'Hapus',
    );
    if (!ya || !mounted) return;
    try {
      await store.booking.delete(b.id);
      store.notifyDataChanged();
      if (mounted) tampilkanPesan(context, 'Booking dihapus');
    } on ValidationException catch (e) {
      if (mounted) tampilkanPesan(context, e.message, galat: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      children: [
        DataLoader<_BookingData>(
          kunci: '$_kata|${_statusFilter?.value}',
          muat: _muat,
          builder: (context, d) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 6 Stat Cards
              KpiGrid(
                kartu: [
                  KpiCard(label: 'Total', nilai: '${d.stats.total}'),
                  KpiCard(
                    label: 'Pending',
                    nilai: '${d.stats.pending}',
                    warnaNilai: AppColors.statusPendingText,
                  ),
                  KpiCard(
                    label: 'Confirmed',
                    nilai: '${d.stats.confirmed}',
                    warnaNilai: AppColors.statusConfirmedText,
                  ),
                  KpiCard(
                    label: 'Completed',
                    nilai: '${d.stats.completed}',
                    warnaNilai: AppColors.statusCompletedText,
                  ),
                  KpiCard(
                    label: 'Cancelled',
                    nilai: '${d.stats.cancelled}',
                    warnaNilai: AppColors.statusCancelledText,
                  ),
                  KpiCard(
                    label: 'Pendapatan masuk',
                    nilai: formatRupiah(d.stats.pendapatanMasuk),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Search Field
              TextField(
                controller: _cari,
                style: AppText.bodyMd,
                textInputAction: TextInputAction.search,
                decoration: dekorasiField(
                  'Cari nama, kode, lapangan',
                  prefix: const Icon(Icons.search, color: AppColors.textMuted, size: 20),
                  suffix: _kata.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _cari.clear();
                            setState(() => _kata = '');
                          },
                        ),
                ),
                onChanged: (v) {
                  _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 300), () {
                    if (mounted) setState(() => _kata = v.trim());
                  });
                },
              ),
              const SizedBox(height: 12),

              // Status Filter Chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _statusChip('semua', null),
                  for (final s in BookingStatus.values) _statusChip(s.value, s),
                ],
              ),
              const SizedBox(height: 12),

              // Booking List
              if (d.daftar.isEmpty)
                const KosongBox('Belum ada booking', ikon: Icons.receipt_long)
              else
                Column(
                  children: [
                    for (final b in d.daftar) ...[
                      _KartuBooking(
                        booking: b,
                        onEdit: () => _bukaForm(b),
                        onHapus: () => _hapus(b),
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

  Widget _statusChip(String label, BookingStatus? status) {
    final aktif = _statusFilter == status;
    return InkWell(
      onTap: () => setState(() => _statusFilter = status),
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
}

class _KartuBooking extends StatelessWidget {
  const _KartuBooking({
    required this.booking,
    required this.onEdit,
    required this.onHapus,
  });

  final Booking booking;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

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
    final b = booking;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status indicator dot
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(top: 4, right: 12),
            decoration: BoxDecoration(
              color: _dotColor(b.status),
              shape: BoxShape.circle,
            ),
          ),
          // Booking info
          Expanded(
            child: InkWell(
              onTap: onEdit,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${b.kodeBooking} - ${b.namaPelanggan}',
                    style: AppText.titleMd,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    b.namaLapangan,
                    style: AppText.bodyMd.warna(AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${formatTanggal(b.tanggal)} ${b.rentangJam} | ${formatRupiah(b.totalHarga)} | ${b.status.value}',
                    style: AppText.monoSm.warna(AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
          // Options menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.onSurfaceVariant, size: 20),
            color: AppColors.surfaceCard,
            surfaceTintColor: Colors.transparent,
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: AppColors.outline),
            ),
            onSelected: (val) {
              if (val == 'edit') {
                onEdit();
              } else if (val == 'hapus') {
                onHapus();
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(Icons.edit, size: 18, color: AppColors.onSurface),
                    const SizedBox(width: 8),
                    Text('Edit', style: AppText.bodyMd),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'hapus',
                child: Row(
                  children: [
                    const Icon(Icons.delete, size: 18, color: AppColors.error),
                    const SizedBox(width: 8),
                    Text('Hapus', style: AppText.bodyMd.warna(AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
