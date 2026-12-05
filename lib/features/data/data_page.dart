import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../lapangan/lapangan_form.dart';
import '../lapangan/lapangan_page.dart';
import '../pelanggan/pelanggan_form.dart';
import '../pelanggan/pelanggan_page.dart';

enum DataSubTab { lapangan, pelanggan }

class DataPage extends StatefulWidget {
  const DataPage({super.key});

  @override
  State<DataPage> createState() => _DataPageState();
}

class _DataPageState extends State<DataPage> {
  DataSubTab _subTab = DataSubTab.lapangan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          // Sub-tabs bar
          Container(
            color: AppColors.surfaceCard,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.outline)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _subTab = DataSubTab.lapangan),
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _subTab == DataSubTab.lapangan ? AppColors.primary : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        'Lapangan',
                        style: AppText.bodyMd.copyWith(
                          fontWeight: _subTab == DataSubTab.lapangan ? FontWeight.w600 : FontWeight.w400,
                          color: _subTab == DataSubTab.lapangan ? AppColors.primary : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _subTab = DataSubTab.pelanggan),
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: _subTab == DataSubTab.pelanggan ? AppColors.primary : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        'Pelanggan',
                        style: AppText.bodyMd.copyWith(
                          fontWeight: _subTab == DataSubTab.pelanggan ? FontWeight.w600 : FontWeight.w400,
                          color: _subTab == DataSubTab.pelanggan ? AppColors.primary : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Tab content
          Expanded(
            child: IndexedStack(
              index: _subTab.index,
              children: const [
                LapanganPage(),
                PelangganPage(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_subTab == DataSubTab.lapangan) {
            bukaFormLapangan(context);
          } else {
            bukaFormPelanggan(context);
          }
        },
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 2,
        child: const Icon(Icons.add, size: 24),
      ),
    );
  }
}
