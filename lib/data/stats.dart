import 'package:sqflite/sqflite.dart';

import '../core/config.dart';
import '../core/format.dart';
import '../core/jam.dart';

String _awalanBulan(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${dua(d.month)}';

/// Persentase jam terpakai (booking tidak batal) pada bulan [bulan] dibanding
/// kapasitas seluruh lapangan tersedia selama sebulan penuh. Satu desimal.
Future<double> okupansiBulan(DatabaseExecutor db, DateTime bulan) async {
  final jam = Sqflite.firstIntValue(await db.rawQuery(
        "SELECT COALESCE(SUM(durasi_jam), 0) FROM booking "
        "WHERE status != 'cancelled' AND substr(tanggal_booking, 1, 7) = ?",
        [_awalanBulan(bulan)],
      )) ??
      0;
  final aktif = Sqflite.firstIntValue(
          await db.rawQuery("SELECT COUNT(*) FROM lapangan WHERE status = 'tersedia'")) ??
      0;
  final hariDalamBulan = DateTime(bulan.year, bulan.month + 1, 0).day;
  final kapasitas = aktif * AppConfig.jamOperasionalPerHari * hariDalamBulan;
  return kapasitas > 0 ? bulatSatuDesimal(jam / kapasitas * 100) : 0.0;
}

/// Ringkasan venue untuk halaman Lapangan & Pelanggan.
class VenueStats {
  const VenueStats({
    required this.totalLapangan,
    required this.lapanganTersedia,
    required this.totalPelanggan,
    required this.totalBooking,
    required this.hargaRataRata,
    required this.utilisasi,
  });

  final int totalLapangan;
  final int lapanganTersedia;
  final int totalPelanggan;
  final int totalBooking;
  final double hargaRataRata;
  final double utilisasi;

  int get lapanganMaintenance => totalLapangan - lapanganTersedia;
}

Future<VenueStats> hitungVenueStats(DatabaseExecutor db, DateTime sekarang) async {
  Future<int> hitung(String sql) async => Sqflite.firstIntValue(await db.rawQuery(sql)) ?? 0;

  final totalLapangan = await hitung('SELECT COUNT(*) FROM lapangan');
  final tersedia = await hitung("SELECT COUNT(*) FROM lapangan WHERE status = 'tersedia'");
  final totalPelanggan = await hitung('SELECT COUNT(*) FROM pelanggan');
  final totalBooking = await hitung('SELECT COUNT(*) FROM booking');
  final rata = (await db.rawQuery('SELECT COALESCE(AVG(harga_per_jam), 0) AS a FROM lapangan')).first['a']! as num;

  return VenueStats(
    totalLapangan: totalLapangan,
    lapanganTersedia: tersedia,
    totalPelanggan: totalPelanggan,
    totalBooking: totalBooking,
    hargaRataRata: rata.toDouble(),
    utilisasi: await okupansiBulan(db, sekarang),
  );
}
