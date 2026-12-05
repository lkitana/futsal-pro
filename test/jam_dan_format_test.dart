import 'package:flutter_test/flutter_test.dart';
import 'package:futsal_pro/core/format.dart';
import 'package:futsal_pro/core/jam.dart';

void main() {
  group('hitungDurasi', () {
    test('menghitung jam penuh dan membulatkan ke atas', () {
      expect(hitungDurasi('08:00:00', '10:00:00'), 2);
      expect(hitungDurasi('08:00', '09:30'), 2);
      expect(hitungDurasi('23:00:00', '24:00:00'), 1);
    });
    test('0 bila selesai tidak setelah mulai', () {
      expect(hitungDurasi('10:00', '10:00'), 0);
      expect(hitungDurasi('12:00', '10:00'), 0);
    });
  });

  group('validJam', () {
    test('menerima jam normal dan 24:00', () {
      expect(validJam('08:00'), isTrue);
      expect(validJam('23:59:59'), isTrue);
      expect(validJam('24:00'), isTrue);
      expect(validJam('24:00:00'), isTrue);
    });
    test('menolak jam tidak valid', () {
      expect(validJam('24:30'), isFalse);
      expect(validJam('24:00:30'), isFalse);
      expect(validJam('25:00'), isFalse);
      expect(validJam('abc'), isFalse);
    });
  });

  group('validTanggal', () {
    test('menolak tanggal yang tidak ada di kalender', () {
      expect(validTanggal('2026-12-03'), isTrue);
      expect(validTanggal('2026-02-30'), isFalse);
      expect(validTanggal('2026-13-01'), isFalse);
      expect(validTanggal('3-12-2026'), isFalse);
    });
  });

  group('jadwalMulaiSudahLewat', () {
    final sekarang = DateTime(2026, 12, 3, 10, 0);
    test('jam yang sama dengan sekarang dianggap sudah lewat', () {
      expect(jadwalMulaiSudahLewat('2026-12-03', '10:00:00', sekarang: sekarang), isTrue);
    });
    test('jam setelah sekarang belum lewat', () {
      expect(jadwalMulaiSudahLewat('2026-12-03', '11:00:00', sekarang: sekarang), isFalse);
      expect(jadwalMulaiSudahLewat('2026-12-04', '08:00:00', sekarang: sekarang), isFalse);
    });
    test('kemarin sudah lewat', () {
      expect(jadwalMulaiSudahLewat('2026-12-02', '23:00:00', sekarang: sekarang), isTrue);
    });
  });

  test('normalisasiJam & jamHHMM', () {
    expect(normalisasiJam('8:00'), '08:00:00');
    expect(normalisasiJam('24:00'), '24:00:00');
    expect(jamHHMM('09:30:00'), '09:30');
  });

  group('format', () {
    test('formatRupiah', () {
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(80000), 'Rp 80.000');
      expect(formatRupiah(1500000), 'Rp 1.500.000');
    });
    test('formatTanggal & formatTanggalHari', () {
      expect(formatTanggal('2026-12-03'), '03 Des 2026');
      expect(formatTanggalHari(DateTime(2026, 12, 3)), 'Kamis, 3 Des 2026');
      expect(formatTanggalHari(DateTime(2026, 12, 6)), 'Minggu, 6 Des 2026');
    });
    test('formatAngka & formatRibuan', () {
      expect(formatAngka(66), '66');
      expect(formatAngka(66.7), '66.7');
      expect(formatRibuan(150000), 'Rp 150K/JAM');
    });
  });
}
