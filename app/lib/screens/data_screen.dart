import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/enums.dart';
import '../providers/providers.dart';
import '../router.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Data master: tab Pemilik, Penggarap, dan Lahan.
class DataScreen extends ConsumerStatefulWidget {
  const DataScreen({super.key});

  @override
  ConsumerState<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends ConsumerState<DataScreen>
    with SingleTickerProviderStateMixin {
  late final _tab = TabController(length: 3, vsync: this)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  static const _fab = ['Tambah pemilik', 'Tambah penggarap', 'Tambah lahan'];

  void _tambah() => switch (_tab.index) {
        0 => context.push(Routes.orang(Peran.pemilik)),
        1 => context.push(Routes.orang(Peran.penggarap)),
        _ => context.push(Routes.lahan()),
      };

  @override
  Widget build(BuildContext context) {
    final master = ref.watch(masterProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Master'),
        bottom: TabBar(controller: _tab, tabs: const [
          Sid('tab_pemilik', child: Tab(text: 'Pemilik')),
          Sid('tab_penggarap', child: Tab(text: 'Penggarap')),
          Sid('tab_lahan', child: Tab(text: 'Lahan')),
        ]),
      ),
      floatingActionButton: Sid('fab_tambah_data',
          child: FloatingActionButton.extended(
            heroTag: 'fab_data',
            onPressed: _tambah,
            icon: const Icon(Icons.add),
            label: Text(_fab[_tab.index]),
          )),
      body: master.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            ErrorView(error: e, onRetry: () => ref.invalidate(masterProvider)),
        data: (d) => TabBarView(controller: _tab, children: [
          _listOrang(d, Peran.pemilik),
          _listOrang(d, Peran.penggarap),
          _listLahan(d),
        ]),
      ),
    );
  }

  Future<void> _hapus(String nama, Future<void> Function() aksi) async {
    final ok = await konfirmasi(context,
        judul: 'Hapus $nama?', pesan: 'Data yang dihapus tidak bisa dikembalikan.');
    if (!ok) return;
    try {
      await aksi();
      if (mounted) tampilPesan(context, '$nama dihapus');
    } catch (e) {
      if (mounted) tampilPesan(context, pesanError(e), error: true);
    }
  }

  Widget _listOrang(MasterData d, Peran p) {
    final list = d.orang(p);
    if (list.isEmpty) {
      return EmptyView(
        ikon: p == Peran.pemilik ? '🧑‍🌾' : '👨‍🌾',
        judul: 'Belum ada ${p.label.toLowerCase()}',
        pesan: 'Tekan tombol "Tambah ${p.label.toLowerCase()}" di bawah.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final o = list[i];
        final sub = [o.noHp, o.alamat].where((s) => s.isNotEmpty).join(' · ');
        final pemilik = p == Peran.pemilik;
        return _Item(
          sid: '${p.name}_${o.id}',
          avatar: o.nama.characters.first.toUpperCase(),
          avatarBg: pemilik ? AppColors.pemilikSoft : AppColors.penggarapSoft,
          avatarFg: pemilik ? AppColors.pemilik : AppColors.penggarap,
          judul: o.nama,
          sub: sub.isEmpty ? '-' : sub,
          onEdit: () => context.push(Routes.orang(p, o.id)),
          onHapus: () => _hapus(
              o.nama, () => ref.read(masterProvider.notifier).hapusOrang(p, o.id!)),
        );
      },
    );
  }

  Widget _listLahan(MasterData d) {
    if (d.lahan.isEmpty) {
      return const EmptyView(
        ikon: '🌾',
        judul: 'Belum ada lahan',
        pesan: 'Tambahkan pemilik dulu, lalu tambah lahan miliknya.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: d.lahan.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final l = d.lahan[i];
        final pemilik = d.pemilikById(l.pemilikId)?.nama ?? '?';
        return _Item(
          sid: 'lahan_${l.id}',
          avatar: '🌾',
          avatarBg: AppColors.primarySoft,
          avatarFg: AppColors.primary,
          judul: l.nama,
          sub: [Fmt.luas(l.luasAre), pemilik, if (l.lokasi.isNotEmpty) l.lokasi]
              .join(' · '),
          onEdit: () => context.push(Routes.lahan(l.id)),
          onHapus: () =>
              _hapus(l.nama, () => ref.read(masterProvider.notifier).hapusLahan(l.id!)),
        );
      },
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.sid,
    required this.avatar,
    required this.avatarBg,
    required this.avatarFg,
    required this.judul,
    required this.sub,
    required this.onEdit,
    required this.onHapus,
  });
  final String sid, avatar, judul, sub;
  final Color avatarBg, avatarFg;
  final VoidCallback onEdit, onHapus;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
          onTap: onEdit,
          leading: CircleAvatar(
            radius: 22,
            backgroundColor: avatarBg,
            child: Text(avatar,
                style: TextStyle(color: avatarFg, fontWeight: FontWeight.w800)),
          ),
          title: Sid('${sid}_nama',
              child: Text(judul, style: const TextStyle(fontWeight: FontWeight.w700))),
          subtitle: Text(sub, style: const TextStyle(fontSize: 12)),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Sid('${sid}_edit',
                child: IconButton(
                    tooltip: 'Ubah', onPressed: onEdit, icon: const Icon(Icons.edit_outlined))),
            Sid('${sid}_hapus',
                child: IconButton(
                    tooltip: 'Hapus',
                    onPressed: onHapus,
                    color: AppColors.danger,
                    icon: const Icon(Icons.delete_outline))),
          ]),
        ),
      );
}
