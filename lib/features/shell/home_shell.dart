import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../booking/booking_form.dart';
import '../booking/booking_page.dart';
import '../data/data_page.dart';
import '../jadwal/jadwal_page.dart';
import '../laporan/laporan_page.dart';
import '../laporan/pdf_preview_page.dart';

enum MainTab {
  jadwal('Jadwal', Icons.calendar_month),
  booking('Booking', Icons.receipt_long),
  data('Data', Icons.groups),
  laporan('Laporan', Icons.assessment);

  const MainTab(this.label, this.icon);

  final String label;
  final IconData icon;
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  MainTab _tab = MainTab.jadwal;

  void _bookingBaru() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BookingFormPage()));
  }

  String _judulTab(MainTab tab) {
    return switch (tab) {
      MainTab.jadwal => 'Jadwal',
      MainTab.booking => 'Booking',
      MainTab.data => 'Lapangan & Pelanggan',
      MainTab.laporan => 'Laporan',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBar(
          backgroundColor: AppColors.brandOrange,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleSpacing: 16,
          automaticallyImplyLeading: false,
          title: Text(
            _judulTab(_tab),
            style: AppText.headlineLg.warna(AppColors.onPrimary),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  Container(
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
                  if (_tab == MainTab.laporan) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Simpan PDF',
                      icon: const Icon(Icons.picture_as_pdf, color: AppColors.onPrimary),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const PdfPreviewPage()),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tab.index,
        children: const [
          JadwalPage(),
          BookingPage(),
          DataPage(),
          LaporanPage(),
        ],
      ),
      floatingActionButton: (_tab == MainTab.jadwal || _tab == MainTab.booking)
          ? FloatingActionButton(
              onPressed: _bookingBaru,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 2,
              child: const Icon(Icons.add, size: 24),
            )
          : null,
      bottomNavigationBar: Container(
        height: 60,
        decoration: const BoxDecoration(
          color: AppColors.surfaceCard,
          border: Border(top: BorderSide(color: AppColors.outline)),
        ),
        child: Row(
          children: [
            for (final item in MainTab.values)
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _tab = item),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.icon,
                        size: 22,
                        color: _tab == item ? AppColors.primary : AppColors.textMuted,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: AppText.labelSm.copyWith(
                          color: _tab == item ? AppColors.primary : AppColors.textMuted,
                          fontWeight: _tab == item ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
