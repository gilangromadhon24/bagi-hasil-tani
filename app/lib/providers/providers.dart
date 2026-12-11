import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/biaya.dart';
import '../models/enums.dart';
import '../models/lahan.dart';
import '../models/musim.dart';
import '../models/musim_ringkas.dart';
import '../models/orang.dart';
import '../models/panen.dart';
import '../services/database_service.dart';
import '../services/master_repository.dart';
import '../services/musim_repository.dart';

// ---------- Service ----------
final databaseProvider = Provider<DatabaseService>((ref) => DatabaseService());
final masterRepoProvider =
    Provider<MasterRepository>((ref) => MasterRepository(ref.watch(databaseProvider)));
final musimRepoProvider =
    Provider<MusimRepository>((ref) => MusimRepository(ref.watch(databaseProvider)));

// ---------- Data master ----------
class MasterData {
  const MasterData({required this.pemilik, required this.penggarap, required this.lahan});
  final List<Orang> pemilik;
  final List<Orang> penggarap;
  final List<Lahan> lahan;

  List<Orang> orang(Peran p) => p == Peran.pemilik ? pemilik : penggarap;
  Orang? pemilikById(int id) => pemilik.where((o) => o.id == id).firstOrNull;
  Lahan? lahanById(int id) => lahan.where((l) => l.id == id).firstOrNull;
}

class MasterNotifier extends AsyncNotifier<MasterData> {
  MasterRepository get _repo => ref.read(masterRepoProvider);

  @override
  Future<MasterData> build() => _muat();

  Future<MasterData> _muat() async => MasterData(
        pemilik: await _repo.semuaOrang(Peran.pemilik),
        penggarap: await _repo.semuaOrang(Peran.penggarap),
        lahan: await _repo.semuaLahan(),
      );

  Future<void> _segarkan() async {
    state = AsyncData(await _muat());
    ref.invalidate(musimProvider); // nama di kartu musim ikut berubah
  }

  Future<void> simpanOrang(Orang o) async {
    await _repo.simpanOrang(o);
    await _segarkan();
  }

  /// Melempar DataDipakaiException jika masih dipakai.
  Future<void> hapusOrang(Peran p, int id) async {
    await _repo.hapusOrang(p, id);
    await _segarkan();
  }

  Future<void> simpanLahan(Lahan l) async {
    await _repo.simpanLahan(l);
    await _segarkan();
  }

  Future<void> hapusLahan(int id) async {
    await _repo.hapusLahan(id);
    await _segarkan();
  }
}

final masterProvider =
    AsyncNotifierProvider<MasterNotifier, MasterData>(MasterNotifier.new);

// ---------- Musim, biaya, panen ----------
class MusimNotifier extends AsyncNotifier<List<MusimRingkas>> {
  MusimRepository get _repo => ref.read(musimRepoProvider);

  @override
  Future<List<MusimRingkas>> build() => _repo.semuaRingkas();

  Future<void> _segarkan() async {
    state = AsyncData(await _repo.semuaRingkas());
  }

  Future<int> simpanMusim(Musim m) async {
    final id = await _repo.simpanMusim(m);
    await _segarkan();
    return id;
  }

  Future<void> hapusMusim(int id) async {
    await _repo.hapusMusim(id);
    await _segarkan();
  }

  Future<void> setSelesai(int id, bool selesai) async {
    await _repo.setSelesai(id, selesai);
    await _segarkan();
  }

  Future<void> simpanBiaya(Biaya b) async {
    await _repo.simpanBiaya(b);
    await _segarkan();
  }

  Future<void> hapusBiaya(Biaya b) async {
    await _repo.hapusBiaya(b);
    await _segarkan();
  }

  Future<void> simpanPanen(Panen p) async {
    await _repo.simpanPanen(p);
    await _segarkan();
  }

  Future<void> hapusPanen(Panen p) async {
    await _repo.hapusPanen(p);
    await _segarkan();
  }
}

final musimProvider =
    AsyncNotifierProvider<MusimNotifier, List<MusimRingkas>>(MusimNotifier.new);

/// Satu musim berdasarkan id (null jika sudah dihapus).
final musimByIdProvider = Provider.family<AsyncValue<MusimRingkas?>, int>((ref, id) =>
    ref.watch(musimProvider).whenData(
        (list) => list.where((m) => m.id == id).firstOrNull));
