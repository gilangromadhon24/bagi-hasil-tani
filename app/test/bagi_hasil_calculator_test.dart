import 'package:bagi_hasil_tani/models/biaya.dart';
import 'package:bagi_hasil_tani/models/enums.dart';
import 'package:bagi_hasil_tani/models/panen.dart';
import 'package:bagi_hasil_tani/services/bagi_hasil_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

/// Contoh uji dari soal UAS (halaman NIM 2401020088) + kasus tambahan.
void main() {
  final tgl = DateTime(2026, 4, 28);
  final panen = [Panen(musimId: 1, tanggal: tgl, beratKg: 5000, hargaPerKg: 6000)];
  final biaya = [
    Biaya(musimId: 1, kategori: KategoriBiaya.pupuk, jumlah: 6000000, tanggal: tgl),
  ];

  group('Contoh uji soal', () {
    test('Panen 5.000 kg x Rp6.000 = Rp30.000.000, biaya Rp6.000.000: bersih Rp24.000.000',
        () {
      expect(BagiHasilCalculator.hasilKotor(panen), 30000000);
      expect(BagiHasilCalculator.totalBiaya(biaya), 6000000);
      final r = BagiHasilCalculator.hitungMusim(
          sistem: SistemBagiHasil.nandu, panen: panen, biaya: biaya);
      expect(r.hasilBersih, 24000000);
    });

    test('Nandu: pemilik Rp12.000.000, penggarap Rp12.000.000', () {
      final r = BagiHasilCalculator.hitung(
          sistem: SistemBagiHasil.nandu, hasilKotor: 30000000, totalBiaya: 6000000);
      expect(r.bagianPemilik, 12000000);
      expect(r.bagianPenggarap, 12000000);
    });

    test('Nelon: pemilik Rp8.000.000, penggarap Rp16.000.000', () {
      final r = BagiHasilCalculator.hitung(
          sistem: SistemBagiHasil.nelon, hasilKotor: 30000000, totalBiaya: 6000000);
      expect(r.bagianPemilik, 8000000);
      expect(r.bagianPenggarap, 16000000);
    });

    test('Kotor Rp5.000.000, biaya Rp6.000.000, nandu: masing-masing rugi Rp500.000', () {
      final r = BagiHasilCalculator.hitung(
          sistem: SistemBagiHasil.nandu, hasilKotor: 5000000, totalBiaya: 6000000);
      expect(r.hasilBersih, -1000000);
      expect(r.rugi, isTrue);
      expect(r.bagianPemilik, -500000);
      expect(r.bagianPenggarap, -500000);
    });
  });

  group('Kasus tambahan', () {
    test('Nelon rugi Rp1.000.000 dibagi porsi yang sama (1/3 : 2/3)', () {
      final r = BagiHasilCalculator.hitung(
          sistem: SistemBagiHasil.nelon, hasilKotor: 5000000, totalBiaya: 6000000);
      expect(r.bagianPemilik, -333333);
      expect(r.bagianPenggarap, -666667);
      expect(r.bagianPemilik + r.bagianPenggarap, r.hasilBersih);
    });

    test('Nelon Rp10.000.000 tidak kehilangan rupiah saat dibagi 3', () {
      final r = BagiHasilCalculator.hitung(
          sistem: SistemBagiHasil.nelon, hasilKotor: 10000000, totalBiaya: 0);
      expect(r.bagianPemilik, 3333333);
      expect(r.bagianPenggarap, 6666667);
      expect(r.bagianPemilik + r.bagianPenggarap, 10000000);
    });

    test('Panen bertahap dijumlah, berat desimal dibulatkan per catatan', () {
      final list = [
        Panen(musimId: 1, tanggal: tgl, beratKg: 3000, hargaPerKg: 6000),
        Panen(musimId: 1, tanggal: tgl, beratKg: 2000.5, hargaPerKg: 5500),
      ];
      // 18.000.000 + 11.002.750 = 29.002.750
      expect(BagiHasilCalculator.hasilKotor(list), 29002750);
    });

    test('Tanpa panen dan biaya: semua Rp0, tidak rugi', () {
      final r = BagiHasilCalculator.hitungMusim(
          sistem: SistemBagiHasil.nandu, panen: const [], biaya: const []);
      expect(r.hasilBersih, 0);
      expect(r.rugi, isFalse);
      expect(r.bagianPemilik, 0);
      expect(r.bagianPenggarap, 0);
    });

    test('Porsi penggarap = sisa dari porsi pemilik', () {
      expect(BagiHasilConfig.penggarap(SistemBagiHasil.nandu).label, '1/2');
      expect(BagiHasilConfig.penggarap(SistemBagiHasil.nelon).label, '2/3');
    });
  });
}
