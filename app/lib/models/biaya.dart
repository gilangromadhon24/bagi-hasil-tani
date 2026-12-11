import 'enums.dart';

/// Biaya bersama (bibit, pupuk, obat, lain-lain) dalam rupiah.
class Biaya {
  const Biaya({
    this.id,
    required this.musimId,
    required this.kategori,
    required this.jumlah,
    required this.tanggal,
    this.keterangan = '',
  });

  final int? id;
  final int musimId;
  final KategoriBiaya kategori;
  final int jumlah;
  final DateTime tanggal;
  final String keterangan;

  factory Biaya.fromMap(Map<String, Object?> map) => Biaya(
        id: map['id'] as int?,
        musimId: map['musim_id'] as int,
        kategori: KategoriBiaya.fromName(map['kategori'] as String),
        jumlah: map['jumlah'] as int,
        tanggal: DateTime.parse(map['tanggal'] as String),
        keterangan: (map['keterangan'] as String?) ?? '',
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'musim_id': musimId,
        'kategori': kategori.name,
        'jumlah': jumlah,
        'tanggal': tanggal.toIso8601String(),
        'keterangan': keterangan,
      };
}
