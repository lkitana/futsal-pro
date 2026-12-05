import '../../core/validation.dart';

class Lapangan {
  const Lapangan({
    required this.id,
    required this.namaLapangan,
    required this.jenis,
    required this.kapasitas,
    required this.hargaPerJam,
    required this.tersedia,
    this.deskripsi = '',
    this.totalBooking = 0,
  });

  factory Lapangan.fromMap(Map<String, Object?> m) => Lapangan(
        id: m['id']! as int,
        namaLapangan: m['nama_lapangan']! as String,
        jenis: m['jenis']! as String,
        kapasitas: (m['kapasitas']! as num).toInt(),
        hargaPerJam: (m['harga_per_jam']! as num).toInt(),
        tersedia: m['status'] == 'tersedia',
        deskripsi: (m['deskripsi'] as String?) ?? '',
        totalBooking: (m['total_booking'] as num?)?.toInt() ?? 0,
      );

  final int id;
  final String namaLapangan;
  final String jenis;
  final int kapasitas;
  final int hargaPerJam;
  final bool tersedia;
  final String deskripsi;
  final int totalBooking;

  /// Kode tampilan, mis. `LP-01`, dari id (tetap walau ada lapangan dihapus).
  String get kode => 'LP-${id.toString().padLeft(2, '0')}';
}

class LapanganInput {
  const LapanganInput({
    required this.namaLapangan,
    required this.jenis,
    required this.kapasitas,
    required this.hargaPerJam,
    required this.tersedia,
    this.deskripsi = '',
  });

  final String namaLapangan;
  final String jenis;
  final int kapasitas;
  final int hargaPerJam;
  final bool tersedia;
  final String deskripsi;

  /// Kapasitas di bawah 1 dianggap 1 (sama seperti aplikasi PHP).
  int get kapasitasAman => kapasitas < 1 ? 1 : kapasitas;

  void periksa() {
    final errors = <String>[];
    if (namaLapangan.trim().isEmpty) errors.add('Nama lapangan wajib diisi');
    if (jenis.trim().isEmpty) errors.add('Jenis lapangan wajib diisi');
    if (hargaPerJam <= 0) errors.add('Harga per jam harus lebih dari 0');
    if (errors.isNotEmpty) throw ValidationException(errors);
  }
}
