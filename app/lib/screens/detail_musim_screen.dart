import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/musim_ringkas.dart';
import '../providers/providers.dart';
import '../router.dart';
import '../services/bagi_hasil_calculator.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Detail satu musim: tab Biaya dan Panen.
class DetailMusimScreen extends ConsumerStatefulWidget {
  const DetailMusimScreen({super.key, required this.musimId});
  final int musimId;

  @override
  ConsumerState<DetailMusimScreen> createState() => _DetailMusimScreenState();
}

class _DetailMusimScreenState extends ConsumerState<DetailMusimScreen>
    with SingleTickerProviderStateMixin {
  late final _tab = TabController(length: 2, vsync: this)
    ..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _hapusMusim(MusimRingkas d) async {
    final ok = await konfirmasi(context,
        judul: 'Hapus ${d.musim.nama}?',
        pesan: 'Semua biaya dan catatan panen musim ini ikut terhapus.');
    if (!ok || !mounted) return;
    try {
      await ref.read(musimProvider.notifier).hapusMusim(d.id);
      if (!mounted) return;
      tampilPesan(context, 'Musim dihapus');
      context.pop();
    } catch (e) {
      if (mounted) tampilPesan(context, pesanError(e), error: true);
    }
  }

  Future<void> _aksi(Future<void> Function() f, String sukses) async {
    try {
      await f();
      if (mounted) tampilPesan(context, sukses);
    } catch (e) {
      if (mounted) tampilPesan(context, pesanError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = ref.watch(musimByIdProvider(widget.musimId));
    return v.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(error: e, onRetry: () => ref.invalidate(musimProvider))),
      data: (d) {
        if (d == null) {
          return Scaffold(
              appBar: AppBar(),
              body: const EmptyView(
                  ikon: '🗑', judul: 'Musim tidak ditemukan', pesan: 'Mungkin sudah dihapus.'));
        }
        final kunci = d.musim.selesai;
        final tabBiaya = _tab.index == 0;
        return Scaffold(
          appBar: AppBar(
            title: Text(d.musim.nama),
            actions: [
              Sid('btn_edit_musim',
                  child: IconButton(
                      tooltip: 'Ubah musim',
                      onPressed: () => context.push(Routes.editMusim(d.id)),
                      icon: const Icon(Icons.edit_outlined))),
              Sid('btn_hapus_musim',
                  child: IconButton(
                      tooltip: 'Hapus musim',
                      onPressed: () => _hapusMusim(d),
                      icon: const Icon(Icons.delete_outline))),
            ],
          ),
          floatingActionButton: kunci
              ? null
              : Sid(tabBiaya ? 'fab_tambah_biaya' : 'fab_tambah_panen',
                  child: FloatingActionButton.extended(
                    heroTag: 'fab_detail',
                    onPressed: () => context.push(
                        tabBiaya ? Routes.biaya(d.id) : Routes.panen(d.id)),
                    icon: const Icon(Icons.add),
                    label: Text(tabBiaya ? 'Biaya' : 'Panen'),
                  )),
          body: Column(children: [
            _Header(d: d),
            if (kunci)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: const Color(0xFFECEFEA),
                    borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Row(children: [
                  const Icon(Icons.lock_outline, size: 18, color: AppColors.muted),
                  const SizedBox(width: 8),
                  const Expanded(
                      child: Text('Musim selesai, data dikunci.',
                          style: TextStyle(fontSize: 13))),
                  Sid('btn_buka_kunci',
                      child: TextButton(
                          onPressed: () => _aksi(
                              () => ref.read(musimProvider.notifier).setSelesai(d.id, false),
                              'Kunci dibuka'),
                          child: const Text('Buka kunci'))),
                ]),
              ),
            TabBar(controller: _tab, tabs: [
              Sid('tab_biaya', child: Tab(text: 'Biaya (${d.biaya.length})')),
              Sid('tab_panen', child: Tab(text: 'Panen (${d.panen.length})')),
            ]),
            Expanded(
              child: TabBarView(controller: _tab, children: [
                _BiayaList(d: d, aksi: _aksi),
                _PanenList(d: d, aksi: _aksi),
              ]),
            ),
          ]),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Sid('btn_lihat_bagi_hasil',
                  child: FilledButton.icon(
                    onPressed: () => context.push(Routes.bagiHasil(d.id)),
                    icon: const Icon(Icons.pie_chart_outline),
                    label: const Text('Lihat bagi hasil'),
                  )),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.d});
  final MusimRingkas d;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Row(children: [
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                        text: d.lahanNama,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    TextSpan(
                        text: ' · ${Fmt.luas(d.luasAre)} · mulai ${Fmt.tanggalPendek(d.musim.tanggalMulai)}',
                        style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ])),
                ),
                SistemChip(d.musim.sistem),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: _orang('Pemilik · ${BagiHasilConfig.pemilik(d.musim.sistem).label}',
                        d.pemilikNama, AppColors.pemilikSoft)),
                const SizedBox(width: 10),
                Expanded(
                    child: _orang(
                        'Penggarap · ${BagiHasilConfig.penggarap(d.musim.sistem).label}',
                        d.penggarapNama,
                        AppColors.penggarapSoft)),
              ]),
            ]),
          ),
        ),
      );

  Widget _orang(String label, String nama, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 11)),
          Text(nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ]),
      );
}

typedef _Aksi = Future<void> Function(Future<void> Function() f, String sukses);

class _Total extends StatelessWidget {
  const _Total(this.label, this.nilai, {this.warna = AppColors.text});
  final String label;
  final String nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted))),
          Text(nilai, style: TextStyle(fontWeight: FontWeight.w700, color: warna)),
        ]),
      );
}

class _BiayaList extends ConsumerWidget {
  const _BiayaList({required this.d, required this.aksi});
  final MusimRingkas d;
  final _Aksi aksi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (d.biaya.isEmpty) {
      return const EmptyView(
          ikon: '🧾',
          judul: 'Belum ada biaya',
          pesan: 'Catat biaya bersama: bibit, pupuk, obat, dan lainnya.');
    }
    return ListView(padding: const EdgeInsets.only(bottom: 160), children: [
      _Total('Total biaya bersama', Fmt.rupiah(d.rincian.totalBiaya),
          warna: AppColors.danger),
      for (final b in d.biaya)
        Sid('biaya_${b.id}',
            child: ListTile(
              tileColor: AppColors.surface,
              onTap: d.musim.selesai ? null : () => context.push(Routes.biaya(d.id, b.id)),
              leading: _ikon(b.kategori.ikon),
              title: Text(b.kategori.label,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              subtitle: Text(
                  [Fmt.tanggalPendek(b.tanggal), if (b.keterangan.isNotEmpty) b.keterangan]
                      .join(' · '),
                  style: const TextStyle(fontSize: 12)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(Fmt.rupiah(b.jumlah),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                if (!d.musim.selesai)
                  IconButton(
                    tooltip: 'Hapus biaya',
                    icon: const Icon(Icons.close, size: 18, color: AppColors.muted),
                    onPressed: () async {
                      if (await konfirmasi(context,
                          judul: 'Hapus biaya ${b.kategori.label}?',
                          pesan: '${Fmt.rupiah(b.jumlah)} akan dihapus dari musim ini.')) {
                        await aksi(() => ref.read(musimProvider.notifier).hapusBiaya(b),
                            'Biaya dihapus');
                      }
                    },
                  ),
              ]),
            )),
    ]);
  }
}

class _PanenList extends ConsumerWidget {
  const _PanenList({required this.d, required this.aksi});
  final MusimRingkas d;
  final _Aksi aksi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (d.panen.isEmpty) {
      return const EmptyView(
          ikon: '🌾',
          judul: 'Belum ada panen',
          pesan: 'Catat berat gabah (kg) dan harga jual per kg saat panen.');
    }
    return ListView(padding: const EdgeInsets.only(bottom: 160), children: [
      _Total('Hasil kotor (${Fmt.angka(d.totalKg)} kg)', Fmt.rupiah(d.rincian.hasilKotor),
          warna: AppColors.primary),
      for (final p in d.panen)
        Sid('panen_${p.id}',
            child: ListTile(
              tileColor: AppColors.surface,
              onTap: d.musim.selesai ? null : () => context.push(Routes.panen(d.id, p.id)),
              leading: _ikon('🌾'),
              title: Text('${Fmt.angka(p.beratKg)} kg × ${Fmt.rupiah(p.hargaPerKg)}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              subtitle: Text(Fmt.tanggalPendek(p.tanggal), style: const TextStyle(fontSize: 12)),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(Fmt.rupiah(BagiHasilCalculator.hasilKotorPanen(p.beratKg, p.hargaPerKg)),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                if (!d.musim.selesai)
                  IconButton(
                    tooltip: 'Hapus panen',
                    icon: const Icon(Icons.close, size: 18, color: AppColors.muted),
                    onPressed: () async {
                      if (await konfirmasi(context,
                          judul: 'Hapus catatan panen?',
                          pesan: '${Fmt.angka(p.beratKg)} kg akan dihapus.')) {
                        await aksi(() => ref.read(musimProvider.notifier).hapusPanen(p),
                            'Panen dihapus');
                      }
                    },
                  ),
              ]),
            )),
    ]);
  }
}

Widget _ikon(String e) => Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: AppColors.accentSoft, borderRadius: BorderRadius.circular(10)),
      child: Text(e, style: const TextStyle(fontSize: 18)),
    );
