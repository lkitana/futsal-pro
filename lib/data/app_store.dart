import 'package:flutter/foundation.dart';

import 'app_database.dart';
import 'repositories/booking_repository.dart';
import 'repositories/lapangan_repository.dart';
import 'repositories/laporan_repository.dart';
import 'repositories/pelanggan_repository.dart';

/// Pintu masuk data untuk UI. Menyimpan semua repository dan sebuah nomor
/// revisi: setiap kali data berubah, [notifyDataChanged] menaikkan revisi
/// sehingga halaman yang sedang tampil memuat ulang datanya.
class AppStore extends ChangeNotifier {
  AppStore(AppDatabase database)
      : lapangan = LapanganRepository(database.db),
        pelanggan = PelangganRepository(database.db),
        booking = BookingRepository(database.db),
        laporan = LaporanRepository(database.db);

  final LapanganRepository lapangan;
  final PelangganRepository pelanggan;
  final BookingRepository booking;
  final LaporanRepository laporan;

  int _revisi = 0;
  int get revisi => _revisi;

  void notifyDataChanged() {
    _revisi++;
    notifyListeners();
  }
}
