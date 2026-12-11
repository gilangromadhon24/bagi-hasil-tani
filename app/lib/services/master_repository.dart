import '../models/enums.dart';
import '../models/lahan.dart';
import '../models/orang.dart';
import 'database_service.dart';
import 'exceptions.dart';

/// CRUD pemilik, penggarap, dan lahan.
class MasterRepository {
  MasterRepository(this._dbs);
  final DatabaseService _dbs;

  // ---------- Pemilik & penggarap ----------
  Future<List<Orang>> semuaOrang(Peran peran) async {
    final db = await _dbs.db;
    final rows = await db.query(peran.tabel, orderBy: 'nama COLLATE NOCASE');
    return rows.map((r) => Orang.fromMap(r, peran)).toList();
  }

  Future<int> simpanOrang(Orang o) async {
    final db = await _dbs.db;
    if (o.id == null) return db.insert(o.peran.tabel, o.toMap());
    await db.update(o.peran.tabel, o.toMap(), where: 'id = ?', whereArgs: [o.id]);
    return o.id!;
  }

  Future<void> hapusOrang(Peran peran, int id) async {
    final db = await _dbs.db;
    final (tabel, kolom, apa) = peran == Peran.pemilik
        ? ('lahan', 'pemilik_id', 'lahan')
        : ('musim', 'penggarap_id', 'musim tanam');
    final n = _count(await db.rawQuery(
        'SELECT COUNT(*) c FROM $tabel WHERE $kolom = ?', [id]));
    if (n > 0) {
      throw DataDipakaiException(
          '${peran.label} ini masih dipakai di $n $apa. Hapus $apa-nya dulu.');
    }
    await db.delete(peran.tabel, where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Lahan ----------
  Future<List<Lahan>> semuaLahan() async {
    final db = await _dbs.db;
    final rows = await db.query('lahan', orderBy: 'nama COLLATE NOCASE');
    return rows.map(Lahan.fromMap).toList();
  }

  Future<int> simpanLahan(Lahan l) async {
    final db = await _dbs.db;
    if (l.id == null) return db.insert('lahan', l.toMap());
    await db.update('lahan', l.toMap(), where: 'id = ?', whereArgs: [l.id]);
    return l.id!;
  }

  Future<void> hapusLahan(int id) async {
    final db = await _dbs.db;
    final n = _count(await db
        .rawQuery('SELECT COUNT(*) c FROM musim WHERE lahan_id = ?', [id]));
    if (n > 0) {
      throw DataDipakaiException(
          'Lahan ini masih dipakai di $n musim tanam. Hapus musimnya dulu.');
    }
    await db.delete('lahan', where: 'id = ?', whereArgs: [id]);
  }

  int _count(List<Map<String, Object?>> r) => (r.first['c'] as int?) ?? 0;
}
