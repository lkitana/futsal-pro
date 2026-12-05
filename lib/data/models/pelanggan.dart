import '../../core/validation.dart';

class Pelanggan {
  const Pelanggan({
    required this.id,
    required this.nama,
    required this.email,
    required this.noTelepon,
    this.alamat = '',
    this.totalBooking = 0,
  });

  factory Pelanggan.fromMap(Map<String, Object?> m) => Pelanggan(
        id: m['id']! as int,
        nama: m['nama']! as String,
        email: m['email']! as String,
        noTelepon: m['no_telepon']! as String,
        alamat: (m['alamat'] as String?) ?? '',
        totalBooking: (m['total_booking'] as num?)?.toInt() ?? 0,
      );

  final int id;
  final String nama;
  final String email;
  final String noTelepon;
  final String alamat;
  final int totalBooking;

  /// Kode tampilan, mis. `CUST-0001`.
  String get kode => 'CUST-${id.toString().padLeft(4, '0')}';

  String get inisial => nama.trim().isEmpty ? '?' : nama.trim().substring(0, 1).toUpperCase();
}

class PelangganInput {
  const PelangganInput({
    required this.nama,
    required this.email,
    required this.noTelepon,
    this.alamat = '',
  });

  final String nama;
  final String email;
  final String noTelepon;
  final String alamat;

  static final _polaEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  void periksa() {
    final errors = <String>[];
    if (nama.trim().isEmpty) errors.add('Nama pelanggan wajib diisi');
    if (!_polaEmail.hasMatch(email.trim())) errors.add('Email tidak valid');
    if (noTelepon.trim().isEmpty) errors.add('Nomor telepon wajib diisi');
    if (errors.isNotEmpty) throw ValidationException(errors);
  }
}
