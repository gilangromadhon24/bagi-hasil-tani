/// Satu catatan panen: berat gabah (kg) dan harga jual per kg.
/// Satu musim boleh punya beberapa catatan (dijual bertahap).
class Panen {
  const Panen({
    this.id,
    required this.musimId,
    required this.tanggal,
    required this.beratKg,
    required this.hargaPerKg,
  });

  final int? id;
  final int musimId;
  final DateTime tanggal;
  final double beratKg;
  final int hargaPerKg;

  factory Panen.fromMap(Map<String, Object?> map) => Panen(
        id: map['id'] as int?,
        musimId: map['musim_id'] as int,
        tanggal: DateTime.parse(map['tanggal'] as String),
        beratKg: (map['berat_kg'] as num).toDouble(),
        hargaPerKg: map['harga_per_kg'] as int,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'musim_id': musimId,
        'tanggal': tanggal.toIso8601String(),
        'berat_kg': beratKg,
        'harga_per_kg': hargaPerKg,
      };
}
