import 'package:flutter_test/flutter_test.dart';
import 'package:futsal_pro/core/validation.dart';
import 'package:futsal_pro/data/app_database.dart';
import 'package:futsal_pro/data/models/booking.dart';
import 'package:futsal_pro/data/models/enums.dart';
import 'package:futsal_pro/data/models/lapangan.dart';
import 'package:futsal_pro/data/models/pelanggan.dart';
import 'package:futsal_pro/data/repositories/booking_repository.dart';
import 'package:futsal_pro/data/repositories/lapangan_repository.dart';
import 'package:futsal_pro/data/repositories/laporan_repository.dart';
import 'package:futsal_pro/data/repositories/pelanggan_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Butuh library SQLite di mesin dev (Linux: libsqlite3, macOS/Windows sudah ada).
void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  // "Sekarang" tetap supaya tes tidak bergantung jam komputer.
  final sekarang = DateTime(2026, 12, 3, 9, 0);

  late AppDatabase db;
  late BookingRepository booking;
  late LapanganRepository lapangan;
  late PelangganRepository pelanggan;
  late LaporanRepository laporan;
  late int lapId;
  late int pelId;

  BookingInput input({
    String tanggal = '2026-12-10',
    String mulai = '10:00:00',
    String selesai = '12:00:00',
    BookingStatus status = BookingStatus.confirmed,
    int? lap,
  }) =>
      BookingInput(
        pelangganId: pelId,
        lapanganId: lap ?? lapId,
        tanggal: tanggal,
        jamMulai: mulai,
        jamSelesai: selesai,
        status: status,
      );

  Future<Booking> simpan(BookingInput i, {int? id}) => booking.save(i, id: id, sekarang: sekarang);

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath, seed: false);
    booking = BookingRepository(db.db);
    lapangan = LapanganRepository(db.db);
    pelanggan = PelangganRepository(db.db);
    laporan = LaporanRepository(db.db);

    await lapangan.save(const LapanganInput(
      namaLapangan: 'Lapangan Uji',
      jenis: 'Vinyl',
      kapasitas: 10,
      hargaPerJam: 100000,
      tersedia: true,
    ));
    await pelanggan.save(const PelangganInput(nama: 'Uji Coba', email: 'uji@email.com', noTelepon: '0811'));
    lapId = (await lapangan.listAll()).first.id;
    pelId = (await pelanggan.listAll()).first.id;
  });

  tearDown(() => db.close());

  test('total = durasi x harga dan kode berformat BK-YYYY-NNNN', () async {
    final b = await simpan(input());
    expect(b.durasiJam, 2);
    expect(b.totalHarga, 200000);
    expect(b.kodeBooking, 'BK-2026-0001');
  });

  test('jadwal beririsan ditolak, tetapi berurutan (10-12 lalu 12-14) boleh', () async {
    await simpan(input());
    expect(
      () => simpan(input(mulai: '11:00:00', selesai: '13:00:00')),
      throwsA(isA<ValidationException>()),
    );
    final b2 = await simpan(input(mulai: '12:00:00', selesai: '14:00:00'));
    expect(b2.kodeBooking, 'BK-2026-0002');
  });

  test('booking yang dibatalkan tidak memblokir slot', () async {
    await simpan(input(status: BookingStatus.cancelled));
    final b = await simpan(input());
    expect(b.status, BookingStatus.confirmed);
  });

  test('kode booking tetap unik setelah ada yang dihapus', () async {
    final a = await simpan(input());
    await simpan(input(mulai: '12:00:00', selesai: '13:00:00'));
    await booking.delete(a.id);
    final c = await simpan(input(mulai: '14:00:00', selesai: '15:00:00'));
    expect(c.kodeBooking, 'BK-2026-0003');
  });

  test('jadwal yang sudah lewat ditolak untuk booking baru', () async {
    expect(
      () => simpan(input(tanggal: '2026-12-03', mulai: '08:00:00', selesai: '10:00:00')),
      throwsA(isA<ValidationException>()),
    );
  });

  test('edit catatan/status tidak mengubah total walau harga lapangan naik', () async {
    final b = await simpan(input());
    await lapangan.save(
      const LapanganInput(namaLapangan: 'Lapangan Uji', jenis: 'Vinyl', kapasitas: 10, hargaPerJam: 150000, tersedia: true),
      id: lapId,
    );
    final diubah = await simpan(input(status: BookingStatus.completed), id: b.id);
    expect(diubah.totalHarga, 200000);
    expect(diubah.status, BookingStatus.completed);

    // Durasi berubah -> tagihan dihitung ulang dengan harga terbaru.
    final lebihLama = await simpan(input(selesai: '13:00:00'), id: b.id);
    expect(lebihLama.totalHarga, 450000);
  });

  test('booking pada lapangan maintenance ditolak', () async {
    await lapangan.save(
      const LapanganInput(namaLapangan: 'Lapangan Uji', jenis: 'Vinyl', kapasitas: 10, hargaPerJam: 100000, tersedia: false),
      id: lapId,
    );
    expect(() => simpan(input()), throwsA(isA<ValidationException>()));
  });

  test('lapangan dan pelanggan yang punya booking tidak bisa dihapus', () async {
    await simpan(input());
    expect(() => lapangan.delete(lapId), throwsA(isA<ValidationException>()));
    expect(() => pelanggan.delete(pelId), throwsA(isA<ValidationException>()));
  });

  test('email pelanggan tidak boleh kembar', () async {
    expect(
      () => pelanggan.save(const PelangganInput(nama: 'Lain', email: 'UJI@email.com', noTelepon: '0822')),
      throwsA(isA<ValidationException>()),
    );
  });

  test('laporan menghitung pendapatan hanya dari confirmed/completed', () async {
    await simpan(input());
    await simpan(input(mulai: '13:00:00', selesai: '14:00:00', status: BookingStatus.pending));
    await simpan(input(mulai: '15:00:00', selesai: '16:00:00', status: BookingStatus.cancelled));

    final d = await laporan.ambil('2026-12-01', '2026-12-31');
    expect(d.ringkasan.totalBooking, 3);
    expect(d.ringkasan.pendapatan, 200000);
    expect(d.ringkasan.pending, 1);
    expect(d.ringkasan.cancelled, 1);
    expect(d.ringkasan.jamTerpakai, 3);
    expect(d.jumlahHari, 31);
    expect(d.jamTersedia, 16 * 31);
    expect(d.detail.length, 3);
  });

  test('laporan menolak rentang terbalik', () async {
    expect(() => laporan.ambil('2026-12-10', '2026-12-01'), throwsA(isA<ValidationException>()));
  });

  test('okupansi bulan tidak ikut menghitung bulan yang sama di tahun lain', () async {
    await simpan(input(tanggal: '2027-12-10'));
    expect(await booking.okupansiBulanIni(DateTime(2026, 12, 15)), 0);
  });
}
