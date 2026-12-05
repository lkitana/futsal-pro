import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../core/jam.dart';
import '../../core/theme.dart';
import '../../data/app_store.dart';
import '../../data/models/laporan.dart';
import '../../services/laporan_pdf.dart';
import '../../widgets/data_loader.dart';

class PdfPreviewPage extends StatefulWidget {
  const PdfPreviewPage({super.key, this.dari, this.sampai});

  final DateTime? dari;
  final DateTime? sampai;

  @override
  State<PdfPreviewPage> createState() => _PdfPreviewPageState();
}

class _PdfPreviewPageState extends State<PdfPreviewPage> {
  late DateTime _dari;
  late DateTime _sampai;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dari = widget.dari ?? DateTime(now.year, now.month, 1);
    _sampai = widget.sampai ?? hanyaTanggal(now);
  }

  Future<LaporanData> _muat(AppStore store) => store.laporan.ambil(keyTanggal(_dari), keyTanggal(_sampai));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceContainer,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: AppBar(
          backgroundColor: AppColors.surfaceCard,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'laporan-${keyTanggal(_dari)}-${keyTanggal(_sampai)}.pdf',
            style: AppText.monoSm.warna(AppColors.onSurface),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppColors.outline),
          ),
        ),
      ),
      body: DataLoader<LaporanData>(
        kunci: '${keyTanggal(_dari)}|${keyTanggal(_sampai)}',
        muat: _muat,
        builder: (context, d) {
          return PdfPreview(
            build: (format) => LaporanPdf.buat(d),
            pdfFileName: LaporanPdf.namaFile(d),
            allowPrinting: true,
            allowSharing: true,
            canChangeOrientation: false,
            canChangePageFormat: false,
            canDebug: false,
            loadingWidget: const Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}
