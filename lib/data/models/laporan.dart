import '../../core/config.dart';
import '../../core/format.dart';
import 'booking.dart';

class RingkasanLaporan {
  const RingkasanLaporan({
    required this.totalBooking,
    required this.pendapatan,
    required this.pending,
    required this.confirmed,
    required this.completed,
    required this.cancelled,
    required this.jamTerpakai,
  });

  final int totalBooking;
  final int pendapatan;
  final int pending;
  final int confirmed;
  final int completed;
  final int cancelled;
  final int jamTerpakai;
}

class RekapLapangan {
  const RekapLapangan({
    required this.id,
    required this.namaLapangan,
    required this.totalBooking,
    required this.pendapatan,
    required this.jamTerpakai,
  });

  final int id;
  final String namaLapangan;
  final int totalBooking;
  final int pendapatan;
  final int jamTerpakai;
}

class LaporanData {
  const LaporanData({
    required this.dari,
    required this.sampai,
    required this.ringkasan,
    required this.rekapLapangan,
    required this.detail,
    required this.lapanganAktif,
    required this.jumlahHari,
  });

  /// Rentang tanggal `yyyy-MM-dd`, keduanya inklusif.
  final String dari;
  final String sampai;
  final RingkasanLaporan ringkasan;
  final List<RekapLapangan> rekapLapangan;
  final List<Booking> detail;
  final int lapanganAktif;
  final int jumlahHari;

  int get jamTersedia => lapanganAktif * AppConfig.jamOperasionalPerHari * jumlahHari;

  double get okupansi =>
      jamTersedia > 0 ? bulatSatuDesimal(ringkasan.jamTerpakai / jamTersedia * 100) : 0.0;
}
