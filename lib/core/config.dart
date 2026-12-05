/// Konfigurasi tetap aplikasi (sebelumnya ada di config.php).
class AppConfig {
  const AppConfig._();

  static const appName = 'FutsalPro Booking';
  static const namaGor = 'GOR GELORA FUTSAL CIPUTAT';
  static const kasirNama = 'Haikal Heidi';
  static const kodeCabang = 'JKT-04';

  /// Jam operasional 08:00 - 24:00.
  static const jamBuka = 8;
  static const jamTutup = 24;
  static const jamOperasionalPerHari = jamTutup - jamBuka;

  static const jenisLantai = ['Vinyl', 'Rumput Sintetis', 'Semen', 'Parket'];
}
