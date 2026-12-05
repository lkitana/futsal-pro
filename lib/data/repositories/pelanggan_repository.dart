import 'package:sqflite/sqflite.dart';

import '../../core/validation.dart';
import '../models/pelanggan.dart';

class PelangganRepository {
  PelangganRepository(this._db);

  final Database _db;

  /// Terbaru di atas, lengkap dengan jumlah booking tiap pelanggan.
  Future<List<Pelanggan>> listAll() async {
    final rows = await _db.rawQuery(
      'SELECT p.*, COUNT(b.id) AS total_booking '
      'FROM pelanggan p LEFT JOIN booking b ON b.pelanggan_id = p.id '
      'GROUP BY p.id ORDER BY p.created_at DESC, p.id DESC',
    );
    return rows.map(Pelanggan.fromMap).toList();
  }

  Future<void> save(PelangganInput input, {int? id}) async {
    input.periksa();
    final email = input.email.trim();
    final kembar = await _db.rawQuery(
      'SELECT id FROM pelanggan WHERE lower(email) = lower(?) AND id != ? LIMIT 1',
      [email, id ?? -1],
    );
    if (kembar.isNotEmpty) {
      throw ValidationException.single(id == null ? 'Email sudah terdaftar!' : 'Email sudah digunakan!');
    }

    final now = DateTime.now().toIso8601String();
    final nilai = <String, Object?>{
      'nama': input.nama.trim(),
      'email': email,
      'no_telepon': input.noTelepon.trim(),
      'alamat': input.alamat.trim(),
      'updated_at': now,
    };
    if (id == null) {
      await _db.insert('pelanggan', {...nilai, 'created_at': now});
    } else {
      final n = await _db.update('pelanggan', nilai, where: 'id = ?', whereArgs: [id]);
      if (n == 0) throw ValidationException.single('Pelanggan tidak ditemukan');
    }
  }

  /// Pelanggan yang sudah punya riwayat booking tidak boleh dihapus.
  Future<void> delete(int id) async {
    final jumlah = Sqflite.firstIntValue(
            await _db.rawQuery('SELECT COUNT(*) FROM booking WHERE pelanggan_id = ?', [id])) ??
        0;
    if (jumlah > 0) {
      throw ValidationException.single('Pelanggan tidak bisa dihapus karena masih memiliki booking!');
    }
    await _db.delete('pelanggan', where: 'id = ?', whereArgs: [id]);
  }
}
