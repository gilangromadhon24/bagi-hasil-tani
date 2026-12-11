import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/musim_ringkas.dart';
import '../providers/providers.dart';
import '../router.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/musim_card.dart';

class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final musim = ref.watch(musimProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Bagi Hasil Tani 🌾')),
      floatingActionButton: Sid('fab_musim_baru',
          child: FloatingActionButton.extended(
            heroTag: 'fab_beranda',
            onPressed: () => context.push('/musim-baru'),
            icon: const Icon(Icons.add),
            label: const Text('Musim baru'),
          )),
      body: musim.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            ErrorView(error: e, onRetry: () => ref.invalidate(musimProvider)),
        data: (list) => _isi(context, list),
      ),
    );
  }

  Widget _isi(BuildContext context, List<MusimRingkas> list) {
    final berjalan = list.where((m) => !m.musim.selesai).toList();
    final totalBersih = list.fold(0, (s, m) => s + m.rincian.hasilBersih);
    final totalKg = list.fold(0.0, (s, m) => s + m.totalKg);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 100), children: [
      Sid('kartu_ringkasan',
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total hasil bersih semua musim',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 4),
              FitText(Fmt.rupiah(totalBersih),
                  style: const TextStyle(
                      color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Row(children: [
                _mini('Musim berjalan', '${berjalan.length}'),
                const SizedBox(width: 10),
                _mini('Musim selesai', '${list.length - berjalan.length}'),
                const SizedBox(width: 10),
                _mini('Total panen', Fmt.berat(totalKg)),
              ]),
            ]),
          )),
      const SizedBox(height: 20),
      Row(children: [
        const Expanded(
            child: Text('Musim berjalan',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
        TextButton(onPressed: () => context.go('/musim'), child: const Text('Lihat semua')),
      ]),
      const SizedBox(height: 6),
      if (list.isEmpty)
        const EmptyView(
          ikon: '🌱',
          judul: 'Belum ada musim tanam',
          pesan: 'Isi dulu data pemilik, penggarap, dan lahan di tab Data, '
              'lalu buat musim baru.',
        )
      else if (berjalan.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Text('Semua musim sudah selesai.',
              textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted)),
        )
      else
        for (final m in berjalan)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: MusimCard(
                data: m, onTap: () => context.push(Routes.detailMusim(m.id))),
          ),
    ]);
  }

  Widget _mini(String label, String nilai) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            FitText(nilai,
                style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
        ),
      );
}
