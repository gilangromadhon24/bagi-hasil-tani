import 'package:bagi_hasil_tani/models/biaya.dart';
import 'package:bagi_hasil_tani/models/enums.dart';
import 'package:bagi_hasil_tani/models/lahan.dart';
import 'package:bagi_hasil_tani/models/musim.dart';
import 'package:bagi_hasil_tani/models/orang.dart';
import 'package:bagi_hasil_tani/models/panen.dart';
import 'package:bagi_hasil_tani/services/formatters.dart';
import 'package:bagi_hasil_tani/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('Berat panen harus > 0', () {
      expect(Validators.beratKg(''), isNotNull);
      expect(Validators.beratKg('0'), 'Berat panen harus lebih dari 0 kg');
      expect(Validators.beratKg('abc'), isNotNull);
      expect(Validators.beratKg('5000'), isNull);
      expect(Validators.beratKg('1.250,5'), isNull);
    });

    test('Harga per kg harus bilangan bulat > 0', () {
      expect(Validators.hargaPerKg('0'), isNotNull);
      expect(Validators.hargaPerKg('-100'), isNotNull);
      expect(Validators.hargaPerKg('6000'), isNull);
    });

    test('Biaya tidak boleh kosong, 0, atau negatif', () {
      expect(Validators.jumlahBiaya(''), isNotNull);
      expect(Validators.jumlahBiaya('0'), isNotNull);
      expect(Validators.jumlahBiaya('-5'), 'Biaya tidak boleh negatif');
      expect(Validators.jumlahBiaya('6000000'), isNull);
    });

    test('Luas, nama, no HP, dan pilihan', () {
      expect(Validators.luasAre('0'), isNotNull);
      expect(Validators.luasAre('50'), isNull);
      expect(Validators.nama(' '), 'Nama wajib diisi');
      expect(Validators.nama('A'), isNotNull);
      expect(Validators.nama('Pak Darto'), isNull);
      expect(Validators.noHp(''), isNull);
      expect(Validators.noHp('12ab'), isNotNull);
      expect(Validators.noHp('081234567890'), isNull);
      expect(Validators.pilihan(null, 'Lahan'), 'Lahan wajib dipilih');
    });

    test('parseAngka format Indonesia', () {
      expect(Validators.parseAngka('5.000'), 5000);
      expect(Validators.parseAngka('1.250,5'), 1250.5);
      expect(Validators.parseRupiah('6.000'), 6000);
      expect(Validators.parseRupiah('1,5'), isNull);
    });
  });

  group('Formatter', () {
    test('Rupiah dan angka', () {
      expect(Fmt.rupiah(24000000), 'Rp 24.000.000');
      expect(Fmt.rupiah(-500000), '−Rp 500.000');
      expect(Fmt.angka(1250.5), '1.250,5');
      expect(Fmt.angka(4.96, desimal: 1), '5');
      expect(Fmt.angka(3400.4, desimal: 0), '3.400');
      expect(Fmt.luas(50), '50 are');
      expect(Fmt.luas(120), '1,2 ha');
    });
  });

  group('Model toMap / fromMap', () {
    test('Semua model bolak-balik tanpa kehilangan data', () {
      final tgl = DateTime(2026, 1, 12);
      final o = Orang(id: 1, peran: Peran.pemilik, nama: 'Pak Darto', noHp: '0812');
      final o2 = Orang.fromMap(o.toMap(), Peran.pemilik);
      expect([o2.id, o2.nama, o2.noHp, o2.peran], [1, 'Pak Darto', '0812', Peran.pemilik]);

      final l = Lahan.fromMap(
          const Lahan(id: 2, nama: 'Sawah Lor', pemilikId: 1, luasAre: 50).toMap());
      expect([l.id, l.nama, l.pemilikId, l.luasAre, l.luasHektar],
          [2, 'Sawah Lor', 1, 50.0, 0.5]);

      final m = Musim.fromMap(Musim(
              id: 3,
              nama: 'MT I 2026',
              lahanId: 2,
              penggarapId: 4,
              sistem: SistemBagiHasil.nelon,
              tanggalMulai: tgl,
              selesai: true)
          .toMap());
      expect([m.sistem, m.tanggalMulai, m.selesai], [SistemBagiHasil.nelon, tgl, true]);

      final b = Biaya.fromMap(Biaya(
              id: 5,
              musimId: 3,
              kategori: KategoriBiaya.obat,
              jumlah: 1000000,
              tanggal: tgl,
              keterangan: 'Insektisida')
          .toMap());
      expect([b.kategori, b.jumlah, b.keterangan],
          [KategoriBiaya.obat, 1000000, 'Insektisida']);

      final p = Panen.fromMap(
          Panen(id: 6, musimId: 3, tanggal: tgl, beratKg: 5000, hargaPerKg: 6000).toMap());
      expect([p.beratKg, p.hargaPerKg, p.musimId], [5000.0, 6000, 3]);
    });
  });
}
