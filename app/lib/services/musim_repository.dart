import '../models/biaya.dart';
import '../models/musim.dart';
import '../models/musim_ringkas.dart';
import '../models/panen.dart';
import 'database_service.dart';
import 'exceptions.dart';

/// CRUD musim tanam beserta biaya bersama dan catatan panennya.
class MusimRepository {
  MusimRepository(this._dbs);
  final DatabaseService _dbs;

  /// Semua musim lengkap dengan nama lahan/pemilik/penggarap, panen, dan biaya.
  Future<List<MusimRingkas>> semuaRingkas() async {
    final db = await _dbs.db;
    final rows = await db.rawQuery('''
      SELECT m.*, l.nama AS lahan_nama, l.luas_are, o.nama AS pemilik_nama,
             g.nama AS penggarap_nama
      FROM musim m
      JOIN lahan l ON l.id = m.lahan_id
      JOIN pemilik o ON o.id = l.pemilik_id
      JOIN penggarap g ON g.id = m.penggarap_id
      ORDER BY m.tanggal_mulai DESC, m.id DESC''');
    final panen = (await db.query('panen', orderBy: 'tanggal, id'))
        .map(Panen.fromMap)
        .toList();
    final biaya = (await db.query('biaya', orderBy: 'tanggal, id'))
        .map(Biaya.fromMap)
        .toList();
    return rows.map((r) {
      final m = Musim.fromMap(r);
      return MusimRingkas(
        musim: m,
        lahanNama: r['lahan_nama'] as String,
        luasAre: (r['luas_are'] as num).toDouble(),
        pemilikNama: r['pemilik_nama'] as String,
        penggarapNama: r['penggarap_nama'] as String,
        panen: panen.where((p) => p.musimId == m.id).toList(),
        biaya: biaya.where((b) => b.musimId == m.id).toList(),
      );
    }).toList();
  }

  Future<int> simpanMusim(Musim m) async {
    final db = await _dbs.db;
    if (m.id == null) return db.insert('musim', m.toMap());
    await db.update('musim', m.toMap(), where: 'id = ?', whereArgs: [m.id]);
    return m.id!;
  }

  /// Menghapus musim beserta biaya dan panennya (ON DELETE CASCADE).
  Future<void> hapusMusim(int id) async {
    final db = await _dbs.db;
    await db.delete('musim', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setSelesai(int id, bool selesai) async {
    final db = await _dbs.db;
    await db.update('musim', {'selesai': selesai ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> _cekTidakTerkunci(int musimId) async {
    final db = await _dbs.db;
    final r = await db.query('musim',
        columns: ['selesai'], where: 'id = ?', whereArgs: [musimId]);
    if (r.isNotEmpty && r.first['selesai'] == 1) {
      throw const MusimTerkunciException();
    }
  }

  // ---------- Biaya ----------
  Future<int> simpanBiaya(Biaya b) async {
    await _cekTidakTerkunci(b.musimId);
    final db = await _dbs.db;
    if (b.id == null) return db.insert('biaya', b.toMap());
    await db.update('biaya', b.toMap(), where: 'id = ?', whereArgs: [b.id]);
    return b.id!;
  }

  Future<void> hapusBiaya(Biaya b) async {
    await _cekTidakTerkunci(b.musimId);
    final db = await _dbs.db;
    await db.delete('biaya', where: 'id = ?', whereArgs: [b.id]);
  }

  // ---------- Panen ----------
  Future<int> simpanPanen(Panen p) async {
    await _cekTidakTerkunci(p.musimId);
    final db = await _dbs.db;
    if (p.id == null) return db.insert('panen', p.toMap());
    await db.update('panen', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
    return p.id!;
  }

  Future<void> hapusPanen(Panen p) async {
    await _cekTidakTerkunci(p.musimId);
    final db = await _dbs.db;
    await db.delete('panen', where: 'id = ?', whereArgs: [p.id]);
  }
}
