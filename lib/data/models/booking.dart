import '../../core/jam.dart';
import 'enums.dart';

/// Satu reservasi. Kolom hasil join (nama pelanggan, dst.) terisi bila
/// diambil lewat query yang menyertakan join.
class Booking {
  const Booking({
    required this.id,
    required this.kodeBooking,
    required this.pelangganId,
    required this.lapanganId,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.durasiJam,
    required this.totalHarga,
    required this.status,
    this.catatan = '',
    this.namaPelanggan = '',
    this.noTelepon = '',
    this.namaLapangan = '',
  });

  factory Booking.fromMap(Map<String, Object?> m) => Booking(
        id: m['id']! as int,
        kodeBooking: m['kode_booking']! as String,
        pelangganId: m['pelanggan_id']! as int,
        lapanganId: m['lapangan_id']! as int,
        tanggal: m['tanggal_booking']! as String,
        jamMulai: m['jam_mulai']! as String,
        jamSelesai: m['jam_selesai']! as String,
        durasiJam: (m['durasi_jam']! as num).toInt(),
        totalHarga: (m['total_harga']! as num).toInt(),
        status: BookingStatus.parse(m['status'] as String?),
        catatan: (m['catatan'] as String?) ?? '',
        namaPelanggan: (m['nama_pelanggan'] as String?) ?? '',
        noTelepon: (m['no_telepon'] as String?) ?? '',
        namaLapangan: (m['nama_lapangan'] as String?) ?? '',
      );

  final int id;
  final String kodeBooking;
  final int pelangganId;
  final int lapanganId;
  final String tanggal;
  final String jamMulai;
  final String jamSelesai;
  final int durasiJam;
  final int totalHarga;
  final BookingStatus status;
  final String catatan;
  final String namaPelanggan;
  final String noTelepon;
  final String namaLapangan;

  int get menitMulai => menitDariJam(jamMulai);
  int get menitSelesai => menitDariJam(jamSelesai);

  /// "08:00-10:00"
  String get rentangJam => '${jamHHMM(jamMulai)}–${jamHHMM(jamSelesai)}';
}

class BookingInput {
  const BookingInput({
    required this.pelangganId,
    required this.lapanganId,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    required this.status,
    this.catatan = '',
  });

  final int pelangganId;
  final int lapanganId;
  final String tanggal;
  final String jamMulai;
  final String jamSelesai;
  final BookingStatus status;
  final String catatan;
}

class BookingStats {
  const BookingStats({
    required this.total,
    required this.pending,
    required this.confirmed,
    required this.completed,
    required this.cancelled,
    required this.pendapatanMasuk,
  });

  final int total;
  final int pending;
  final int confirmed;
  final int completed;
  final int cancelled;

  /// Total tagihan booking confirmed + completed.
  final int pendapatanMasuk;
}
