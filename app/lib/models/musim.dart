import 'enums.dart';

/// Satu musim tanam pada satu lahan dengan satu penggarap.
class Musim {
  const Musim({
    this.id,
    required this.nama,
    required this.lahanId,
    required this.penggarapId,
    required this.sistem,
    required this.tanggalMulai,
    this.selesai = false,
  });

  final int? id;
  final String nama;
  final int lahanId;
  final int penggarapId;
  final SistemBagiHasil sistem;
  final DateTime tanggalMulai;
  final bool selesai;

  factory Musim.fromMap(Map<String, Object?> map) => Musim(
        id: map['id'] as int?,
        nama: map['nama'] as String,
        lahanId: map['lahan_id'] as int,
        penggarapId: map['penggarap_id'] as int,
        sistem: SistemBagiHasil.fromName(map['sistem'] as String),
        tanggalMulai: DateTime.parse(map['tanggal_mulai'] as String),
        selesai: (map['selesai'] as int? ?? 0) == 1,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nama': nama,
        'lahan_id': lahanId,
        'penggarap_id': penggarapId,
        'sistem': sistem.name,
        'tanggal_mulai': tanggalMulai.toIso8601String(),
        'selesai': selesai ? 1 : 0,
      };

  Musim copyWith({bool? selesai}) => Musim(
        id: id,
        nama: nama,
        lahanId: lahanId,
        penggarapId: penggarapId,
        sistem: sistem,
        tanggalMulai: tanggalMulai,
        selesai: selesai ?? this.selesai,
      );
}
