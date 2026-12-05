import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/jam.dart';

/// Membuka database SQLite lokal, membuat skema, dan mengisi data contoh
/// saat pertama kali dibuat (setara database.sql + migrasi.sql di versi PHP).
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const _namaFile = 'futsalpro.db';
  static const _versi = 1;

  /// [path] boleh diisi `inMemoryDatabasePath` untuk pengujian.
  static Future<AppDatabase> open({String? path, bool seed = true, DateTime? sekarang}) async {
    final lokasi = path ?? p.join(await getDatabasesPath(), _namaFile);
    final db = await openDatabase(
      lokasi,
      version: _versi,
      onConfigure: (d) async {
        await d.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (d, versi) async {
        await _buatSkema(d);
        if (seed) await _isiContoh(d, sekarang ?? DateTime.now());
      },
    );
    return AppDatabase._(db);
  }

  Future<void> close() => db.close();

  static Future<void> _buatSkema(Database d) async {
    final b = d.batch();
    b.execute('''
      CREATE TABLE lapangan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_lapangan TEXT NOT NULL,
        jenis TEXT NOT NULL,
        kapasitas INTEGER NOT NULL DEFAULT 10,
        harga_per_jam INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'tersedia' CHECK (status IN ('tersedia', 'tidak_tersedia')),
        deskripsi TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    b.execute('''
      CREATE TABLE pelanggan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE COLLATE NOCASE,
        no_telepon TEXT NOT NULL,
        alamat TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    b.execute('''
      CREATE TABLE booking (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode_booking TEXT NOT NULL UNIQUE,
        pelanggan_id INTEGER NOT NULL REFERENCES pelanggan(id) ON DELETE RESTRICT,
        lapangan_id INTEGER NOT NULL REFERENCES lapangan(id) ON DELETE RESTRICT,
        tanggal_booking TEXT NOT NULL,
        jam_mulai TEXT NOT NULL,
        jam_selesai TEXT NOT NULL,
        durasi_jam INTEGER NOT NULL,
        total_harga INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending'
          CHECK (status IN ('pending', 'confirmed', 'cancelled', 'completed')),
        catatan TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    b.execute('CREATE INDEX idx_booking_tanggal ON booking(tanggal_booking)');
    b.execute('CREATE INDEX idx_booking_lapangan_tanggal ON booking(lapangan_id, tanggal_booking)');
    b.execute('CREATE INDEX idx_booking_pelanggan ON booking(pelanggan_id)');
    await b.commit(noResult: true);
  }

  /// Data contoh. Tanggal booking dibuat relatif terhadap hari ini supaya
  /// halaman Jadwal langsung terisi (di versi PHP tanggalnya tetap Des 2024).
  static Future<void> _isiContoh(Database d, DateTime sekarang) async {
    final ts = sekarang.toIso8601String();
    final b = d.batch();

    const lapangan = [
      ['Lapangan A - Arena Pro', 'Vinyl', 10, 150000, 'tersedia', 'Lapangan premium dengan lantai vinyl berkualitas tinggi, dilengkapi pencahayaan LED dan AC'],
      ['Lapangan B - Green Field', 'Rumput Sintetis', 10, 120000, 'tersedia', 'Lapangan dengan rumput sintetis FIFA quality, cocok untuk latihan intensif'],
      ['Lapangan C - Classic Court', 'Semen', 12, 80000, 'tersedia', 'Lapangan semen standar dengan tribun penonton, ideal untuk turnamen lokal'],
      ['Lapangan D - VIP Zone', 'Vinyl', 10, 200000, 'tersedia', 'Lapangan VIP eksklusif dengan loker room pribadi dan area tunggu premium'],
      ['Lapangan E - Training Ground', 'Rumput Sintetis', 8, 100000, 'tidak_tersedia', 'Lapangan khusus latihan dengan ukuran setengah, cocok untuk drill dan teknik'],
    ];
    for (final l in lapangan) {
      b.insert('lapangan', {
        'nama_lapangan': l[0],
        'jenis': l[1],
        'kapasitas': l[2],
        'harga_per_jam': l[3],
        'status': l[4],
        'deskripsi': l[5],
        'created_at': ts,
        'updated_at': ts,
      });
    }

    const pelanggan = [
      ['Budi Santoso', 'budi.santoso@email.com', '081234567890', 'Jl. Merdeka No. 12, Jakarta'],
      ['Siti Rahayu', 'siti.rahayu@email.com', '082345678901', 'Jl. Sudirman No. 45, Bandung'],
      ['Ahmad Fauzi', 'ahmad.fauzi@email.com', '083456789012', 'Jl. Pahlawan No. 7, Surabaya'],
      ['Dewi Anggraini', 'dewi.anggraini@email.com', '084567890123', 'Jl. Diponegoro No. 22, Semarang'],
      ['Rizki Pratama', 'rizki.pratama@email.com', '085678901234', 'Jl. Gatot Subroto No. 89, Medan'],
    ];
    for (final c in pelanggan) {
      b.insert('pelanggan', {
        'nama': c[0],
        'email': c[1],
        'no_telepon': c[2],
        'alamat': c[3],
        'created_at': ts,
        'updated_at': ts,
      });
    }

    String tgl(int geser) => keyTanggal(DateTime(sekarang.year, sekarang.month, sekarang.day + geser));
    String kode(int n) => 'BK-${sekarang.year}-${n.toString().padLeft(4, '0')}';

    // [pelanggan, lapangan, hari, mulai, selesai, durasi, total, status, catatan]
    final booking = <List<Object?>>[
      [1, 1, 0, '19:00:00', '21:00:00', 2, 300000, 'confirmed', 'Latihan rutin tim futsal'],
      [2, 2, 0, '13:00:00', '15:00:00', 2, 240000, 'confirmed', 'Pertandingan persahabatan'],
      [3, 3, 1, '16:00:00', '18:00:00', 2, 160000, 'pending', null],
      [4, 4, -1, '09:00:00', '11:00:00', 2, 400000, 'completed', 'Acara ulang tahun tim'],
      [5, 1, 2, '20:00:00', '22:00:00', 2, 300000, 'cancelled', 'Dibatalkan karena hujan'],
    ];
    for (var i = 0; i < booking.length; i++) {
      final r = booking[i];
      b.insert('booking', {
        'kode_booking': kode(i + 1),
        'pelanggan_id': r[0],
        'lapangan_id': r[1],
        'tanggal_booking': tgl(r[2]! as int),
        'jam_mulai': r[3],
        'jam_selesai': r[4],
        'durasi_jam': r[5],
        'total_harga': r[6],
        'status': r[7],
        'catatan': r[8],
        'created_at': ts,
        'updated_at': ts,
      });
    }
    await b.commit(noResult: true);
  }
}
