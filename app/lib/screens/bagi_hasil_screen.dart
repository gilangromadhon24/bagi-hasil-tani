import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/musim_ringkas.dart';
import '../providers/providers.dart';
import '../services/bagi_hasil_calculator.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Rincian bagi hasil satu musim.
class BagiHasilScreen extends ConsumerWidget {
  const BagiHasilScreen({super.key, required this.musimId});
  final int musimId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(musimByIdProvider(musimId));
    return Scaffold(
      appBar: AppBar(title: const Text('Rincian bagi hasil')),
      body: v.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            ErrorView(error: e, onRetry: () => ref.invalidate(musimProvider)),
        data: (d) => d == null
            ? const EmptyView(ikon: '🗑', judul: 'Musim tidak ditemukan', pesan: '')
            : _isi(context, ref, d),
      ),
    );
  }

  Widget _isi(BuildContext context, WidgetRef ref, MusimRingkas d) {
    final r = d.rincian;
    final pm = BagiHasilConfig.pemilik(r.sistem);
    final pg = BagiHasilConfig.penggarap(r.sistem);
    final kosong = d.panen.isEmpty && d.biaya.isEmpty;

    return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
      Row(children: [
        Flexible(
          child: Text('${d.musim.nama} · ${d.lahanNama} · ',
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ),
        SistemChip(r.sistem),
      ]),
      const SizedBox(height: 10),
      if (kosong)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text('Belum ada biaya maupun panen. Angka di bawah masih Rp 0.',
              style: TextStyle(color: AppColors.muted)),
        ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            _baris(
              'Hasil kotor',
              '(${Fmt.angka(d.totalKg)} kg, ${d.panen.length} catatan)',
              Fmt.rupiah(r.hasilKotor),
              'nilai_kotor',
            ),
            _baris('Biaya bersama', '(${d.biaya.length} item)',
                '− ${Fmt.rupiah(r.totalBiaya)}', 'nilai_biaya',
                warna: AppColors.danger),
            const Divider(thickness: 2, color: AppColors.text, height: 20),
            _baris(r.rugi ? 'Hasil bersih (rugi)' : 'Hasil bersih', '',
                Fmt.rupiah(r.hasilBersih), 'nilai_bersih',
                warna: r.rugi ? AppColors.danger : AppColors.primary, tebal: true),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: SizedBox(
          height: 14,
          child: Row(children: [
            Expanded(flex: pm.pembilang, child: Container(color: AppColors.pemilik)),
            Expanded(flex: pg.pembilang, child: Container(color: AppColors.penggarap)),
          ]),
        ),
      ),
      const SizedBox(height: 14),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            child: _kartu('PEMILIK · ${pm.label}', d.pemilikNama, r.bagianPemilik,
                pm.persen, AppColors.pemilikSoft, AppColors.pemilik, 'nilai_pemilik', r.rugi)),
        const SizedBox(width: 12),
        Expanded(
            child: _kartu('PENGGARAP · ${pg.label}', d.penggarapNama, r.bagianPenggarap,
                pg.persen, AppColors.penggarapSoft, AppColors.penggarap, 'nilai_penggarap',
                r.rugi)),
      ]),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: r.rugi ? AppColors.dangerSoft : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Text(
          r.rugi
              ? '⚠ Rugi. Kerugian ${Fmt.rupiah(-r.hasilBersih)} ditanggung dengan porsi '
                  '${pm.label} : ${pg.label}.'
              : d.panen.isEmpty
                  ? 'Belum panen.'
                  : '✓ Untung · produktivitas ${Fmt.angka(d.tonPerHa, desimal: 1)} ton/ha',
          style: TextStyle(
              fontWeight: FontWeight.w600,
              color: r.rugi ? AppColors.danger : AppColors.primaryDark),
        ),
      ),
      const SizedBox(height: 20),
      Sid(d.musim.selesai ? 'btn_buka_kunci_musim' : 'btn_tandai_selesai',
          child: OutlinedButton.icon(
            onPressed: () async {
              try {
                await ref
                    .read(musimProvider.notifier)
                    .setSelesai(d.id, !d.musim.selesai);
                if (context.mounted) {
                  tampilPesan(context,
                      d.musim.selesai ? 'Musim dibuka lagi' : 'Musim ditandai selesai');
                }
              } catch (e) {
                if (context.mounted) tampilPesan(context, pesanError(e), error: true);
              }
            },
            icon: Icon(d.musim.selesai ? Icons.lock_open : Icons.lock_outline),
            label: Text(d.musim.selesai ? 'Buka kunci musim' : 'Tandai musim selesai'),
          )),
    ]);
  }

  Widget _baris(String label, String ket, String nilai, String id,
          {Color warna = AppColors.text, bool tebal = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Expanded(
            child: Text.rich(TextSpan(children: [
              TextSpan(
                  text: label,
                  style: TextStyle(
                      fontWeight: tebal ? FontWeight.w700 : FontWeight.w400,
                      fontSize: tebal ? 15 : 13)),
              if (ket.isNotEmpty)
                TextSpan(
                    text: ' $ket',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ])),
          ),
          Sid(id,
              child: Text(nilai,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: warna,
                      fontSize: tebal ? 16 : 14))),
        ]),
      );

  Widget _kartu(String label, String nama, int nilai, int persen, Color bg, Color fg,
          String id, bool rugi) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.md)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
          const SizedBox(height: 2),
          Text(nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Sid(id,
              child: FitText(Fmt.rupiah(nilai),
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: rugi ? AppColors.danger : fg))),
          Text(rugi ? 'menanggung $persen% rugi' : '$persen% hasil bersih',
              style: TextStyle(fontSize: 11, color: fg)),
        ]),
      );
}
