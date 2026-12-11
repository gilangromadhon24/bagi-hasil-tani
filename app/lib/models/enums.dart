/// Sistem bagi hasil antara pemilik lahan dan penggarap.
/// Porsi pembagiannya ada di `BagiHasilConfig` (services/bagi_hasil_calculator.dart).
enum SistemBagiHasil {
  nandu('Nandu'),
  nelon('Nelon');

  const SistemBagiHasil(this.label);
  final String label;

  static SistemBagiHasil fromName(String name) =>
      SistemBagiHasil.values.firstWhere((e) => e.name == name);
}

/// Kategori biaya bersama.
enum KategoriBiaya {
  bibit('Bibit', '🌱'),
  pupuk('Pupuk', '🧪'),
  obat('Obat', '🐛'),
  lain('Lain-lain', '📦');

  const KategoriBiaya(this.label, this.ikon);
  final String label;
  final String ikon;

  static KategoriBiaya fromName(String name) =>
      KategoriBiaya.values.firstWhere((e) => e.name == name);
}

/// Peran orang: pemilik lahan atau penggarap. Disimpan di tabel terpisah.
enum Peran {
  pemilik('Pemilik', 'pemilik'),
  penggarap('Penggarap', 'penggarap');

  const Peran(this.label, this.tabel);
  final String label;
  final String tabel;

  static Peran fromName(String name) =>
      Peran.values.firstWhere((e) => e.name == name);
}
