import '../models/biaya.dart';
import '../models/enums.dart';
import '../models/panen.dart';

/// Pecahan porsi, misalnya 1/3.
class Porsi {
  const Porsi(this.pembilang, this.penyebut)
      : assert(penyebut > 0),
        assert(pembilang >= 0 && pembilang <= penyebut);

  final int pembilang;
  final int penyebut;

  int get persen => (pembilang * 100 / penyebut).round();
  String get label => '$pembilang/$penyebut';
}

/// ATURAN BISNIS yang boleh diubah saat demo ada di sini.
/// Contoh: ubah nelon menjadi 2/5 untuk pemilik → `Porsi(2, 5)`,
/// lalu jalankan `flutter test`.
class BagiHasilConfig {
  BagiHasilConfig._();

  /// Porsi untuk PEMILIK. Penggarap mendapat sisanya.
  static const Map<SistemBagiHasil, Porsi> porsiPemilik = {
    SistemBagiHasil.nandu: Porsi(1, 2), // 1/2 pemilik, 1/2 penggarap
    SistemBagiHasil.nelon: Porsi(1, 3), // 1/3 pemilik, 2/3 penggarap
  };

  static Porsi pemilik(SistemBagiHasil s) => porsiPemilik[s]!;

  static Porsi penggarap(SistemBagiHasil s) {
    final p = pemilik(s);
    return Porsi(p.penyebut - p.pembilang, p.penyebut);
  }
}

/// Hasil hitungan bagi hasil satu musim. Semua angka dalam rupiah (int).
class RincianBagiHasil {
  const RincianBagiHasil({
    required this.sistem,
    required this.hasilKotor,
    required this.totalBiaya,
    required this.hasilBersih,
    required this.bagianPemilik,
    required this.bagianPenggarap,
  });

  final SistemBagiHasil sistem;
  final int hasilKotor;
  final int totalBiaya;
  final int hasilBersih;
  final int bagianPemilik;
  final int bagianPenggarap;

  bool get rugi => hasilBersih < 0;
}

/// Logika bagi hasil, tanpa widget, supaya bisa diuji dengan unit test.
class BagiHasilCalculator {
  BagiHasilCalculator._();

  /// Hasil kotor satu catatan = berat panen x harga per kg, dibulatkan ke rupiah.
  static int hasilKotorPanen(double beratKg, int hargaPerKg) =>
      (beratKg * hargaPerKg).round();

  /// Hasil kotor = jumlah (berat x harga) semua catatan panen.
  static int hasilKotor(Iterable<Panen> panen) => panen.fold(
      0, (sum, p) => sum + hasilKotorPanen(p.beratKg, p.hargaPerKg));

  /// Total biaya bersama.
  static int totalBiaya(Iterable<Biaya> biaya) =>
      biaya.fold(0, (sum, b) => sum + b.jumlah);

  /// Hasil bersih = hasil kotor - biaya bersama (boleh negatif = rugi).
  static int hasilBersih(int hasilKotor, int totalBiaya) =>
      hasilKotor - totalBiaya;

  /// Membagi hasil bersih sesuai sistem.
  /// Bagian pemilik dihitung dengan pembagian bulat (dibulatkan menuju nol),
  /// bagian penggarap = sisanya, jadi pemilik + penggarap selalu = hasil bersih.
  /// Jika rugi (negatif), kerugian dibagi dengan porsi yang sama.
  static RincianBagiHasil hitung({
    required SistemBagiHasil sistem,
    required int hasilKotor,
    required int totalBiaya,
  }) {
    final bersih = hasilBersih(hasilKotor, totalBiaya);
    final porsi = BagiHasilConfig.pemilik(sistem);
    final pemilik = bersih * porsi.pembilang ~/ porsi.penyebut;
    return RincianBagiHasil(
      sistem: sistem,
      hasilKotor: hasilKotor,
      totalBiaya: totalBiaya,
      hasilBersih: bersih,
      bagianPemilik: pemilik,
      bagianPenggarap: bersih - pemilik,
    );
  }

  /// Versi praktis: langsung dari daftar panen dan biaya satu musim.
  static RincianBagiHasil hitungMusim({
    required SistemBagiHasil sistem,
    required Iterable<Panen> panen,
    required Iterable<Biaya> biaya,
  }) =>
      hitung(
        sistem: sistem,
        hasilKotor: hasilKotor(panen),
        totalBiaya: totalBiaya(biaya),
      );
}
