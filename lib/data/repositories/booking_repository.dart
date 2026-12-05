import 'package:sqflite/sqflite.dart';

import '../../core/jam.dart';
import '../../core/validation.dart';
import '../models/booking.dart';
import '../models/enums.dart';
import '../stats.dart';

class BookingRepository {
  BookingRepository(this._db);

  final Database _db;

  static const _pilihDenganJoin = 'SELECT b.*, p.nama AS nama_pelanggan, p.no_telepon AS no_telepon, '
      'l.nama_lapangan AS nama_lapangan '
      'FROM booking b '
      'JOIN pelanggan p ON p.id = b.pelanggan_id '
      'JOIN lapangan l ON l.id = b.lapangan_id';

  /// Booking aktif (tidak dibatalkan) pada satu tanggal, urut jam mulai.
  Future<List<Booking>> listByDate(String tanggal) async {
    final rows = await _db.rawQuery(
      "$_pilihDenganJoin WHERE b.tanggal_booking = ? AND b.status != 'cancelled' "
      'ORDER BY b.jam_mulai ASC, l.nama_lapangan ASC',
      [tanggal],
    );
    return rows.map(Booking.fromMap).toList();
  }

  /// Daftar booking dengan pencarian (nama, kode, telepon, lapangan) dan filter status.
  Future<List<Booking>> search({String query = '', BookingStatus? status}) async {
    final where = <String>[];
    final args = <Object?>[];
    final q = query.trim();
    if (q.isNotEmpty) {
      where.add('(p.nama LIKE ? OR b.kode_booking LIKE ? OR l.nama_lapangan LIKE ? OR p.no_telepon LIKE ?)');
      args.addAll(List.filled(4, '%$q%'));
    }
    if (status != null) {
      where.add('b.status = ?');
      args.add(status.value);
    }
    final klausa = where.isEmpty ? '' : ' WHERE ${where.join(' AND ')}';
    final rows = await _db.rawQuery(
      '$_pilihDenganJoin$klausa ORDER BY b.tanggal_booking DESC, b.jam_mulai ASC',
      args,
    );
    return rows.map(Booking.fromMap).toList();
  }

  Future<BookingStats> stats() async {
    final r = (await _db.rawQuery('''
      SELECT COUNT(*) AS total,
        COALESCE(SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END), 0) AS pending,
        COALESCE(SUM(CASE WHEN status = 'confirmed' THEN 1 ELSE 0 END), 0) AS confirmed,
        COALESCE(SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END), 0) AS completed,
        COALESCE(SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END), 0) AS cancelled,
        COALESCE(SUM(CASE WHEN status IN ('confirmed', 'completed') THEN total_harga ELSE 0 END), 0) AS pendapatan
      FROM booking
    ''')).first;
    int n(String k) => (r[k]! as num).toInt();
    return BookingStats(
      total: n('total'),
      pending: n('pending'),
      confirmed: n('confirmed'),
      completed: n('completed'),
      cancelled: n('cancelled'),
      pendapatanMasuk: n('pendapatan'),
    );
  }

  /// Pendapatan (confirmed + completed) pada bulan dan tahun dari [tanggal].
  Future<int> pendapatanBulan(String tanggal) async {
    return Sqflite.firstIntValue(await _db.rawQuery(
          'SELECT COALESCE(SUM(total_harga), 0) FROM booking '
          "WHERE status IN ('confirmed', 'completed') AND substr(tanggal_booking, 1, 7) = ?",
          [tanggal.substring(0, 7)],
        )) ??
        0;
  }

  Future<double> okupansiBulanIni(DateTime sekarang) => okupansiBulan(_db, sekarang);

  Future<Booking?> byId(int id) => _byId(_db, id);

  Future<Booking?> _byId(DatabaseExecutor ex, int id) async {
    final rows = await ex.rawQuery('$_pilihDenganJoin WHERE b.id = ?', [id]);
    return rows.isEmpty ? null : Booking.fromMap(rows.first);
  }

  /// Membuat booking baru, atau memperbarui booking [id] bila diisi.
  /// Seluruh pemeriksaan dan penyimpanan berjalan dalam satu transaksi.
  /// Melempar [ValidationException] bila ada aturan yang dilanggar.
  Future<Booking> save(BookingInput input, {int? id, DateTime? sekarang}) async {
    final waktu = sekarang ?? DateTime.now();

    final errors = <String>[];
    if (input.pelangganId <= 0) errors.add('Pelanggan wajib dipilih');
    if (input.lapanganId <= 0) errors.add('Lapangan wajib dipilih');
    if (!validTanggal(input.tanggal)) errors.add('Format tanggal tidak valid');
    if (!validJam(input.jamMulai) || !validJam(input.jamSelesai)) {
      errors.add('Format jam tidak valid');
    } else if (hitungDurasi(input.jamMulai, input.jamSelesai) <= 0) {
      errors.add('Jam selesai harus lebih besar dari jam mulai');
    }
    if (errors.isNotEmpty) throw ValidationException(errors);

    final mulai = normalisasiJam(input.jamMulai);
    final selesai = normalisasiJam(input.jamSelesai);
    final durasi = hitungDurasi(mulai, selesai);

    return _db.transaction((txn) async {
      Booking? lama;
      if (id != null) {
        lama = await _byId(txn, id);
        if (lama == null) throw ValidationException.single('Data booking tidak ditemukan');
      }

      // Jadwal yang sudah lewat hanya boleh dipertahankan, tidak boleh dibuat/dipindah ke sana.
      if (input.status.menempatiJadwal &&
          jadwalMulaiSudahLewat(input.tanggal, mulai, sekarang: waktu)) {
        final berubah =
            lama == null || lama.tanggal != input.tanggal || jamHHMM(lama.jamMulai) != jamHHMM(mulai);
        if (berubah) {
          throw ValidationException.single('Jadwal sudah lewat. Pilih tanggal dan jam yang masih akan datang.');
        }
      }

      final lapRows = await txn.query('lapangan', where: 'id = ?', whereArgs: [input.lapanganId]);
      if (lapRows.isEmpty) throw ValidationException.single('Lapangan tidak ditemukan');
      final lap = lapRows.first;
      final lapanganBerubah = lama == null || lama.lapanganId != input.lapanganId;
      if (lap['status'] != 'tersedia' && lapanganBerubah) {
        throw ValidationException.single('Lapangan sedang maintenance dan tidak bisa dibooking');
      }
      final pelRows = await txn.query('pelanggan', columns: ['id'], where: 'id = ?', whereArgs: [input.pelangganId]);
      if (pelRows.isEmpty) throw ValidationException.single('Pelanggan tidak ditemukan');

      // Tagihan = durasi x harga lapangan saat ini. Saat edit, bila lapangan dan
      // durasi tidak berubah, tagihan lama dipertahankan (harga naik tidak mengubah booking lama).
      final harga = (lap['harga_per_jam']! as num).toInt();
      var total = durasi * harga;
      if (lama != null && !lapanganBerubah && lama.durasiJam == durasi) {
        total = lama.totalHarga;
      }

      // Bentrok jika rentang jam beririsan (berurutan seperti 10-12 lalu 12-14 tetap boleh).
      // Booking yang dibatalkan tidak memakai slot.
      if (input.status != BookingStatus.cancelled) {
        final bentrok = await txn.rawQuery(
          "SELECT id FROM booking WHERE lapangan_id = ? AND tanggal_booking = ? "
          "AND status != 'cancelled' AND jam_mulai < ? AND jam_selesai > ? "
          "AND id != ? LIMIT 1",
          [input.lapanganId, input.tanggal, selesai, mulai, id ?? -1],
        );
        if (bentrok.isNotEmpty) {
          throw ValidationException.single('Lapangan sudah dibooking pada jadwal tersebut!');
        }
      }

      final now = waktu.toIso8601String();
      final nilai = <String, Object?>{
        'pelanggan_id': input.pelangganId,
        'lapangan_id': input.lapanganId,
        'tanggal_booking': input.tanggal,
        'jam_mulai': mulai,
        'jam_selesai': selesai,
        'durasi_jam': durasi,
        'total_harga': total,
        'status': input.status.value,
        'catatan': input.catatan.trim(),
        'updated_at': now,
      };

      final int idTersimpan;
      if (lama == null) {
        final kode = await _kodeBerikutnya(txn, waktu.year);
        idTersimpan = await txn.insert('booking', {...nilai, 'kode_booking': kode, 'created_at': now});
      } else {
        await txn.update('booking', nilai, where: 'id = ?', whereArgs: [lama.id]);
        idTersimpan = lama.id;
      }
      return (await _byId(txn, idTersimpan))!;
    });
  }

  Future<void> delete(int id) async {
    await _db.delete('booking', where: 'id = ?', whereArgs: [id]);
  }

  /// `BK-YYYY-NNNN`: nomor urut TERBESAR tahun ini + 1 (bukan COUNT), sehingga
  /// tetap unik walau ada booking yang pernah dihapus.
  Future<String> _kodeBerikutnya(DatabaseExecutor ex, int tahun) async {
    final awalan = 'BK-$tahun-';
    final rows = await ex.rawQuery('SELECT kode_booking FROM booking WHERE kode_booking LIKE ?', ['$awalan%']);
    var maks = 0;
    for (final r in rows) {
      final n = int.tryParse((r['kode_booking']! as String).substring(awalan.length)) ?? 0;
      if (n > maks) maks = n;
    }
    return '$awalan${(maks + 1).toString().padLeft(4, '0')}';
  }
}
