import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/musim_ringkas.dart';
import '../providers/providers.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';
import '../widgets/bar_chart.dart';
import '../widgets/common.dart';

/// Bonus: riwayat hasil panen per musim dalam grafik.
class GrafikScreen extends ConsumerStatefulWidget {
  const GrafikScreen({super.key});

  @override
  ConsumerState<GrafikScreen> createState() => _GrafikScreenState();
}

class _GrafikScreenState extends ConsumerState<GrafikScreen> {
  bool _rupiah = false;

  @override
  Widget build(BuildContext context) {
    final v = ref.watch(musimProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Grafik Panen')),
      body: v.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            ErrorView(error: e, onRetry: () => ref.invalidate(musimProvider)),
        data: (semua) {
          // urut dari musim terlama ke terbaru, hanya yang sudah panen
          final list = semua.where((m) => m.sudahPanen).toList()
            ..sort((a, b) => a.musim.tanggalMulai.compareTo(b.musim.tanggalMulai));
          if (list.isEmpty) {
            return const EmptyView(
              ikon: '📊',
              judul: 'Belum ada data panen',
              pesan: 'Grafik muncul setelah ada musim yang punya catatan panen.',
            );
          }
          return ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            Sid('toggle_grafik',
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Berat (kg)')),
                    ButtonSegment(value: true, label: Text('Hasil bersih (Rp)')),
                  ],
                  selected: {_rupiah},
                  onSelectionChanged: (s) => setState(() => _rupiah = s.first),
                )),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
                child: SimpleBarChart(items: [
                  for (final m in list)
                    BarItem(
                      label: m.musim.nama,
                      nilai: _rupiah ? m.rincian.hasilBersih.toDouble() : m.totalKg,
                      teks: _rupiah ? _singkat(m.rincian.hasilBersih) : Fmt.angka(m.totalKg),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            _statistik(list),
          ]);
        },
      ),
    );
  }

  Widget _statistik(List<MusimRingkas> list) {
    final rata = list.fold(0.0, (s, m) => s + m.totalKg) / list.length;
    final terbaik = list.reduce((a, b) => a.totalKg >= b.totalKg ? a : b);
    return Row(children: [
      Expanded(child: _stat('Rata-rata/musim', '${Fmt.angka(rata, desimal: 0)} kg')),
      const SizedBox(width: 10),
      Expanded(child: _stat('Panen terbaik', terbaik.musim.nama)),
    ]);
  }

  Widget _stat(String l, String v) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            FitText(v, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
        ),
      );

  /// 24000000 → "24 jt", -500000 → "−500 rb"
  static String _singkat(int n) {
    final a = n.abs();
    final s = a >= 1000000
        ? '${Fmt.angka(a / 1000000)} jt'
        : a >= 1000
            ? '${Fmt.angka(a / 1000, desimal: 0)} rb'
            : '$a';
    return n < 0 ? '−$s' : s;
  }
}
