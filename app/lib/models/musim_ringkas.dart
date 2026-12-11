import '../services/bagi_hasil_calculator.dart';
import 'biaya.dart';
import 'musim.dart';
import 'panen.dart';

/// Musim beserta data terkait dan hasil hitungan bagi hasilnya (untuk tampilan).
class MusimRingkas {
  MusimRingkas({
    required this.musim,
    required this.lahanNama,
    required this.luasAre,
    required this.pemilikNama,
    required this.penggarapNama,
    required this.panen,
    required this.biaya,
  }) : rincian = BagiHasilCalculator.hitungMusim(
          sistem: musim.sistem,
          panen: panen,
          biaya: biaya,
        );

  final Musim musim;
  final String lahanNama;
  final double luasAre;
  final String pemilikNama;
  final String penggarapNama;
  final List<Panen> panen;
  final List<Biaya> biaya;
  final RincianBagiHasil rincian;

  int get id => musim.id!;
  bool get sudahPanen => panen.isNotEmpty;
  double get totalKg => panen.fold(0.0, (s, p) => s + p.beratKg);

  /// Produktivitas dalam ton per hektar.
  double get tonPerHa => luasAre <= 0 ? 0 : (totalKg / 1000) / (luasAre / 100);
}
