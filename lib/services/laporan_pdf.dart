import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/config.dart';
import '../core/format.dart';
import '../data/models/laporan.dart';

/// Membuat PDF laporan booking dan pendapatan (A4 landscape) untuk dikirim ke atasan.
/// Memakai font bawaan PDF, jadi teks sengaja dibuat ASCII agar aman dicetak.
class LaporanPdf {
  const LaporanPdf._();

  static String namaFile(LaporanData d) => 'laporan-booking-${d.dari}-${d.sampai}.pdf';

  static Future<Uint8List> buat(LaporanData data, {DateTime? dicetak}) async {
    final waktu = dicetak ?? DateTime.now();
    final doc = pw.Document(
      title: 'Laporan Booking ${data.dari} s/d ${data.sampai}',
      author: AppConfig.kasirNama,
      creator: AppConfig.appName,
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(34),
        footer: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(width: 0.8))),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Dicetak ${formatTanggalJam(waktu)} WIB oleh ${AppConfig.kasirNama}', style: const pw.TextStyle(fontSize: 8)),
              pw.Text('${AppConfig.appName}  -  Halaman ${ctx.pageNumber}/${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8)),
            ],
          ),
        ),
        build: (ctx) => [
          _judul(data),
          pw.SizedBox(height: 14),
          _ringkasan(data),
          pw.SizedBox(height: 14),
          _bagian('Rekap per Lapangan'),
          _rekap(data),
          pw.SizedBox(height: 14),
          _bagian('Detail Transaksi per Tanggal'),
          _detail(data),
        ],
      ),
    );
    return doc.save();
  }

  static pw.Widget _judul(LaporanData d) => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 8),
        decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(width: 1.6))),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(AppConfig.namaGor, style: const pw.TextStyle(fontSize: 9)),
            pw.SizedBox(height: 4),
            pw.Text('Laporan Booking dan Pendapatan', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text(
              'Periode: ${formatTanggal(d.dari)} - ${formatTanggal(d.sampai)} (${d.jumlahHari} hari)  |  Kasir: ${AppConfig.kasirNama}',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
      );

  static pw.Widget _kotak(String label, String nilai, {String? catatan}) => pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey500, width: 0.6)),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(label.toUpperCase(), style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
              pw.SizedBox(height: 3),
              pw.Text(nilai, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
              if (catatan != null) pw.Text(catatan, style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700)),
            ],
          ),
        ),
      );

  static pw.Widget _ringkasan(LaporanData d) {
    final r = d.ringkasan;
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _kotak('Total Booking', '${r.totalBooking}'),
            pw.SizedBox(width: 6),
            _kotak('Pendapatan Diterima', formatRupiah(r.pendapatan), catatan: 'Booking lunas dan selesai'),
            pw.SizedBox(width: 6),
            _kotak('Menunggu Konfirmasi', '${r.pending}'),
            pw.SizedBox(width: 6),
            _kotak('Okupansi', '${formatAngka(d.okupansi)}%', catatan: '${r.jamTerpakai} dari ${d.jamTersedia} jam tersedia'),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _kotak('Booking Lunas', '${r.confirmed}'),
            pw.SizedBox(width: 6),
            _kotak('Booking Selesai', '${r.completed}'),
            pw.SizedBox(width: 6),
            _kotak('Booking Dibatalkan', '${r.cancelled}'),
          ],
        ),
      ],
    );
  }

  static pw.Widget _bagian(String judul) => pw.Container(
        width: double.infinity,
        color: PdfColors.grey200,
        padding: const pw.EdgeInsets.all(6),
        margin: const pw.EdgeInsets.only(bottom: 4),
        child: pw.Text(judul.toUpperCase(), style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
      );

  static pw.Widget _sel(String teks, {bool tebal = false, bool kanan = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        child: pw.Text(
          teks,
          textAlign: kanan ? pw.TextAlign.right : pw.TextAlign.left,
          style: pw.TextStyle(fontSize: 8.5, fontWeight: tebal ? pw.FontWeight.bold : pw.FontWeight.normal),
        ),
      );

  static pw.Widget _tabel({
    required List<String> kepala,
    required List<List<String>> baris,
    required Map<int, pw.TableColumnWidth> lebar,
    Set<int> kanan = const {},
  }) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.5),
      columnWidths: lebar,
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: PdfColors.grey300),
          children: [for (var i = 0; i < kepala.length; i++) _sel(kepala[i], tebal: true, kanan: kanan.contains(i))],
        ),
        for (final r in baris)
          pw.TableRow(
            children: [for (var i = 0; i < r.length; i++) _sel(r[i], kanan: kanan.contains(i))],
          ),
      ],
    );
  }

  static pw.Widget _rekap(LaporanData d) {
    return _tabel(
      kepala: const ['Lapangan', 'Booking', 'Jam Terpakai', 'Pendapatan'],
      baris: [
        for (final l in d.rekapLapangan)
          [l.namaLapangan, '${l.totalBooking}', '${l.jamTerpakai} jam', formatRupiah(l.pendapatan)],
      ],
      lebar: const {
        0: pw.FlexColumnWidth(4),
        1: pw.FlexColumnWidth(1.2),
        2: pw.FlexColumnWidth(1.5),
        3: pw.FlexColumnWidth(2),
      },
      kanan: const {1, 2, 3},
    );
  }

  static pw.Widget _detail(LaporanData d) {
    if (d.detail.isEmpty) {
      return pw.Padding(
        padding: const pw.EdgeInsets.all(12),
        child: pw.Text('Tidak ada booking pada rentang tanggal ini.', style: const pw.TextStyle(fontSize: 9)),
      );
    }
    return _tabel(
      kepala: const ['Tanggal', 'Kode / Pelanggan', 'Lapangan', 'Waktu', 'Durasi', 'Tagihan', 'Status'],
      baris: [
        for (final b in d.detail)
          [
            formatTanggal(b.tanggal),
            '${b.kodeBooking}\n${b.namaPelanggan}',
            b.namaLapangan,
            b.rentangJam.replaceAll('\u2013', '-'),
            '${b.durasiJam} jam',
            formatRupiah(b.totalHarga),
            b.status.label,
          ],
      ],
      lebar: const {
        0: pw.FlexColumnWidth(1.5),
        1: pw.FlexColumnWidth(3),
        2: pw.FlexColumnWidth(2.6),
        3: pw.FlexColumnWidth(1.6),
        4: pw.FlexColumnWidth(1.1),
        5: pw.FlexColumnWidth(1.9),
        6: pw.FlexColumnWidth(1.3),
      },
      kanan: const {4, 5},
    );
  }
}
