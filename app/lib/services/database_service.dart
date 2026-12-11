import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Membuka database sqflite lokal. Data tetap ada setelah aplikasi ditutup.
class DatabaseService {
  DatabaseService({this.namaFile = 'bagi_hasil.db'});

  final String namaFile;
  Database? _db;

  static const versi = 1;

  Future<Database> get db async => _db ??= await _buka();

  Future<Database> _buka() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, namaFile),
      version: versi,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        final batch = db.batch();
        for (final sql in skema) {
          batch.execute(sql);
        }
        await batch.commit(noResult: true);
      },
    );
  }

  static const skema = [
    '''CREATE TABLE pemilik (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL,
      no_hp TEXT NOT NULL DEFAULT '',
      alamat TEXT NOT NULL DEFAULT ''
    )''',
    '''CREATE TABLE penggarap (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL,
      no_hp TEXT NOT NULL DEFAULT '',
      alamat TEXT NOT NULL DEFAULT ''
    )''',
    '''CREATE TABLE lahan (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL,
      pemilik_id INTEGER NOT NULL REFERENCES pemilik(id) ON DELETE RESTRICT,
      luas_are REAL NOT NULL CHECK (luas_are > 0),
      lokasi TEXT NOT NULL DEFAULT ''
    )''',
    '''CREATE TABLE musim (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL,
      lahan_id INTEGER NOT NULL REFERENCES lahan(id) ON DELETE RESTRICT,
      penggarap_id INTEGER NOT NULL REFERENCES penggarap(id) ON DELETE RESTRICT,
      sistem TEXT NOT NULL CHECK (sistem IN ('nandu','nelon')),
      tanggal_mulai TEXT NOT NULL,
      selesai INTEGER NOT NULL DEFAULT 0
    )''',
    '''CREATE TABLE biaya (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      musim_id INTEGER NOT NULL REFERENCES musim(id) ON DELETE CASCADE,
      kategori TEXT NOT NULL,
      jumlah INTEGER NOT NULL CHECK (jumlah >= 0),
      tanggal TEXT NOT NULL,
      keterangan TEXT NOT NULL DEFAULT ''
    )''',
    '''CREATE TABLE panen (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      musim_id INTEGER NOT NULL REFERENCES musim(id) ON DELETE CASCADE,
      tanggal TEXT NOT NULL,
      berat_kg REAL NOT NULL CHECK (berat_kg > 0),
      harga_per_kg INTEGER NOT NULL CHECK (harga_per_kg > 0)
    )''',
  ];
}
