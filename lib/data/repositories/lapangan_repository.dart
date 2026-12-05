import 'package:sqflite/sqflite.dart';

import '../../core/validation.dart';
import '../models/lapangan.dart';
import '../stats.dart';

class LapanganRepository {
  LapanganRepository(this._db);

  final Database _db;

  static const _pilihDenganTotal = 'SELECT l.*, '
      '(SELECT COUNT(*) FROM booking b WHERE b.lapangan_id = l.id) AS total_booking '
      'FROM lapangan l';

  Future<List<Lapangan>> listAll() async {
    final rows = await _db.rawQuery('$_pilihDenganTotal ORDER BY l.id ASC');
    return rows.map(Lapangan.fromMap).toList();
  }

  /// Lapangan yang boleh dipilih di form booking: yang tersedia, ditambah
  /// [sertakanId] (lapangan milik booking lama yang kini sedang maintenance).
  Future<List<Lapangan>> listUntukBooking({int? sertakanId}) async {
    final rows = await _db.rawQuery(
      "$_pilihDenganTotal WHERE l.status = 'tersedia' OR l.id = ? ORDER BY l.nama_lapangan ASC",
      [sertakanId ?? 0],
    );
    return rows.map(Lapangan.fromMap).toList();
  }

  Future<void> save(LapanganInput input, {int? id}) async {
    input.periksa();
    final now = DateTime.now().toIso8601String();
    final nilai = <String, Object?>{
      'nama_lapangan': input.namaLapangan.trim(),
      'jenis': input.jenis.trim(),
      'kapasitas': input.kapasitasAman,
      'harga_per_jam': input.hargaPerJam,
      'status': input.tersedia ? 'tersedia' : 'tidak_tersedia',
      'deskripsi': input.deskripsi.trim(),
      'updated_at': now,
    };
    if (id == null) {
      await _db.insert('lapangan', {...nilai, 'created_at': now});
    } else {
      final n = await _db.update('lapangan', nilai, where: 'id = ?', whereArgs: [id]);
      if (n == 0) throw ValidationException.single('Lapangan tidak ditemukan');
    }
  }

  /// Lapangan yang sudah punya riwayat booking tidak boleh dihapus.
  Future<void> delete(int id) async {
    final jumlah = Sqflite.firstIntValue(
            await _db.rawQuery('SELECT COUNT(*) FROM booking WHERE lapangan_id = ?', [id])) ??
        0;
    if (jumlah > 0) {
      throw ValidationException.single('Lapangan tidak bisa dihapus karena masih memiliki booking!');
    }
    await _db.delete('lapangan', where: 'id = ?', whereArgs: [id]);
  }

  Future<VenueStats> stats(DateTime sekarang) => hitungVenueStats(_db, sekarang);
}
