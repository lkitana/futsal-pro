import 'jam.dart';

const _hari = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
const _bulan = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];

/// 1500000 -> "Rp 1.500.000"
String formatRupiah(num jumlah) {
  final n = jumlah.round();
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${n < 0 ? '-' : ''}Rp $buf';
}

/// "2026-12-02" -> "02 Des 2026"
String formatTanggal(String tanggal) {
  final p = tanggal.split('-');
  return '${p[2]} ${_bulan[int.parse(p[1])]} ${p[0]}';
}

String formatTanggalDate(DateTime d) => formatTanggal(keyTanggal(d));

/// "Rabu, 2 Des 2026"
String formatTanggalHari(DateTime d) => '${_hari[d.weekday % 7]}, ${d.day} ${_bulan[d.month]} ${d.year}';

/// "02/12/2026 14:30"
String formatTanggalJam(DateTime d) => '${dua(d.day)}/${dua(d.month)}/${d.year} ${dua(d.hour)}:${dua(d.minute)}';

/// Pembulatan satu desimal.
double bulatSatuDesimal(double v) => (v * 10).round() / 10;

/// 66.0 -> "66", 66.7 -> "66.7"
String formatAngka(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

/// 150000 -> "Rp 150K/JAM"
String formatRibuan(int harga) => 'Rp ${(harga / 1000).round()}K/JAM';
