/// Fungsi bantu jam & tanggal. Tanggal disimpan sebagai `yyyy-MM-dd`,
/// jam sebagai `HH:mm:ss` (24:00:00 dipakai untuk akhir hari).
String dua(int n) => n.toString().padLeft(2, '0');

/// Menit sejak 00:00 dari teks `HH:MM[:SS]`.
int menitDariJam(String jam) {
  final bagian = jam.split(':');
  final h = int.tryParse(bagian[0]) ?? 0;
  final m = bagian.length > 1 ? (int.tryParse(bagian[1]) ?? 0) : 0;
  return h * 60 + m;
}

/// Durasi dalam jam, dibulatkan ke atas. 0 jika jam selesai <= jam mulai.
int hitungDurasi(String mulai, String selesai) {
  final menit = menitDariJam(selesai) - menitDariJam(mulai);
  if (menit <= 0) return 0;
  return (menit + 59) ~/ 60;
}

final _polaJam = RegExp(r'^(?:(?:[01]?\d|2[0-3]):[0-5]\d|24:00)(?::[0-5]\d)?$');
final _polaJam24 = RegExp(r'^24:00(?::00)?$');

/// Valid: 00:00-23:59 dan tepat 24:00 (detik opsional).
bool validJam(String jam) {
  if (!_polaJam.hasMatch(jam)) return false;
  if (jam.startsWith('24:')) return _polaJam24.hasMatch(jam);
  return true;
}

final _polaTanggal = RegExp(r'^\d{4}-\d{2}-\d{2}$');

bool validTanggal(String tanggal) {
  if (!_polaTanggal.hasMatch(tanggal)) return false;
  final y = int.parse(tanggal.substring(0, 4));
  final m = int.parse(tanggal.substring(5, 7));
  final d = int.parse(tanggal.substring(8, 10));
  final dt = DateTime(y, m, d);
  return dt.year == y && dt.month == m && dt.day == d;
}

/// Rapikan jadwal ke bentuk `HH:MM:00` supaya perbandingan teks di SQL konsisten.
String normalisasiJam(String jam) {
  final menit = menitDariJam(jam);
  return '${dua(menit ~/ 60)}:${dua(menit % 60)}:00';
}

/// `HH:MM` dari jam apa pun.
String jamHHMM(String jam) => normalisasiJam(jam).substring(0, 5);

String keyTanggal(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${dua(d.month)}-${dua(d.day)}';

DateTime parseTanggal(String tanggal) {
  final p = tanggal.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

DateTime hanyaTanggal(DateTime d) => DateTime(d.year, d.month, d.day);

/// True jika waktu mulai sudah lewat (<= sekarang).
bool jadwalMulaiSudahLewat(String tanggal, String jamMulai, {DateTime? sekarang}) {
  final t = parseTanggal(tanggal);
  final menit = menitDariJam(jamMulai);
  final mulai = DateTime(t.year, t.month, t.day, menit ~/ 60, menit % 60);
  return !mulai.isAfter(sekarang ?? DateTime.now());
}
