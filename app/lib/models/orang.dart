import 'enums.dart';

/// Pemilik lahan atau penggarap (strukturnya sama, tabelnya beda).
class Orang {
  const Orang({
    this.id,
    required this.peran,
    required this.nama,
    this.noHp = '',
    this.alamat = '',
  });

  final int? id;
  final Peran peran;
  final String nama;
  final String noHp;
  final String alamat;

  factory Orang.fromMap(Map<String, Object?> map, Peran peran) => Orang(
        id: map['id'] as int?,
        peran: peran,
        nama: map['nama'] as String,
        noHp: (map['no_hp'] as String?) ?? '',
        alamat: (map['alamat'] as String?) ?? '',
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'nama': nama,
        'no_hp': noHp,
        'alamat': alamat,
      };

  Orang copyWith({int? id, String? nama, String? noHp, String? alamat}) =>
      Orang(
        id: id ?? this.id,
        peran: peran,
        nama: nama ?? this.nama,
        noHp: noHp ?? this.noHp,
        alamat: alamat ?? this.alamat,
      );
}
