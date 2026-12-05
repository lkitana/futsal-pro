import 'package:sqflite/sqflite.dart';

import '../../core/jam.dart';
import '../../core/validation.dart';
import '../models/booking.dart';
import '../models/laporan.dart';

class LaporanRepository {
  LaporanRepository(this._db);

  final Database _db;

  /// Laporan booking untuk rentang tanggal [dari]..[sampai] (inklusif, `yyyy-MM-dd`).
  Future<LaporanData> ambil(String dari, String sampai) async {
    if (!validTanggal(dari) || !validTanggal(sampai)) {
      throw ValidationException.single('Tanggal laporan tidak valid. Pilih tanggal yang benar.');
    }
    if (dari.compareTo(sampai) > 0) {
      throw ValidationException.single('Tanggal mulai tidak boleh melewati tanggal akhir.');
    }

    final r = (await _db.rawQuery('''
      SELECT COUNT(*) AS total_booking,
        COALESCE(SUM(CASE WHEN status IN ('confirmed', 'completed') THEN total_harga ELSE 0 END), 0) AS pendapatan,
        COALESCE(SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END), 0) AS pending,
        COALESCE(SUM(CASE WHEN status = 'confirmed' THEN 1 ELSE 0 END), 0) AS confirmed,
        COALESCE(SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END), 0) AS completed,
        COALESCE(SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END), 0) AS cancelled,
        COALESCE(SUM(CASE WHEN status != 'cancelled' THEN durasi_jam ELSE 0 END), 0) AS jam_terpakai
      FROM booking
      WHERE tanggal_booking BETWEEN ? AND ?
    ''', [dari, sampai])).first;
    int n(Map<String, Object?> m, String k) => (m[k]! as num).toInt();

    final rekapRows = await _db.rawQuery('''
      SELECT l.id, l.nama_lapangan,
        COUNT(b.id) AS total_booking,
        COALESCE(SUM(CASE WHEN b.status IN ('confirmed', 'completed') THEN b.total_harga ELSE 0 END), 0) AS pendapatan,
        COALESCE(SUM(CASE WHEN b.status != 'cancelled' THEN b.durasi_jam ELSE 0 END), 0) AS jam_terpakai
      FROM lapangan l
      LEFT JOIN booking b ON b.lapangan_id = l.id AND b.tanggal_booking BETWEEN ? AND ?
      GROUP BY l.id, l.nama_lapangan
      ORDER BY l.id
    ''', [dari, sampai]);

    final detailRows = await _db.rawQuery('''
      SELECT b.*, p.nama AS nama_pelanggan, p.no_telepon AS no_telepon, l.nama_lapangan AS nama_lapangan
      FROM booking b
      JOIN pelanggan p ON p.id = b.pelanggan_id
      JOIN lapangan l ON l.id = b.lapangan_id
      WHERE b.tanggal_booking BETWEEN ? AND ?
      ORDER BY b.tanggal_booking, b.jam_mulai, l.nama_lapangan
    ''', [dari, sampai]);

    final aktif = Sqflite.firstIntValue(
            await _db.rawQuery("SELECT COUNT(*) FROM lapangan WHERE status = 'tersedia'")) ??
        0;

    // UTC supaya selisih hari tidak terpengaruh perpindahan jam musim panas perangkat.
    final a = parseTanggal(dari);
    final b = parseTanggal(sampai);
    final jumlahHari = DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays + 1;

    return LaporanData(
      dari: dari,
      sampai: sampai,
      ringkasan: RingkasanLaporan(
        totalBooking: n(r, 'total_booking'),
        pendapatan: n(r, 'pendapatan'),
        pending: n(r, 'pending'),
        confirmed: n(r, 'confirmed'),
        completed: n(r, 'completed'),
        cancelled: n(r, 'cancelled'),
        jamTerpakai: n(r, 'jam_terpakai'),
      ),
      rekapLapangan: [
        for (final m in rekapRows)
          RekapLapangan(
            id: m['id']! as int,
            namaLapangan: m['nama_lapangan']! as String,
            totalBooking: n(m, 'total_booking'),
            pendapatan: n(m, 'pendapatan'),
            jamTerpakai: n(m, 'jam_terpakai'),
          ),
      ],
      detail: detailRows.map(Booking.fromMap).toList(),
      lapanganAktif: aktif,
      jumlahHari: jumlahHari,
    );
  }
}
