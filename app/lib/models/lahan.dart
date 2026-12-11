/// Lahan sawah. Luas disimpan dalam are (1 hektar = 100 are).
class Lahan {
  const Lahan({
    this.id,
    required this.nama,
    required this.pemilikId,
    required this.luasAre,
    this.lokasi = '',
  });

  final int? id;
  final String nama;
  final int pemilikId;
  final double luasAre;
  final String lokasi;

  double get luasHektar => luasAre / 100;

  factory Lahan.fromMap(Map<String, Object?> map) => Lahan(
        id: map['id'] as int?,
        nama: map['nama'] as String,
        pemilikId: map['pemilik_id'] as int,
        luasAre: (map['luas_are'] as num).toDouble(),
        lokasi: (map['lokasi'] as String?) ?? '',
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nama': nama,
        'pemilik_id': pemilikId,
        'luas_are': luasAre,
        'lokasi': lokasi,
      };
}
