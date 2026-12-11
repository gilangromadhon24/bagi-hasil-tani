import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/providers.dart';
import '../router.dart';
import '../widgets/common.dart';
import '../widgets/musim_card.dart';

enum _Filter { semua, berjalan, selesai }

class MusimListScreen extends ConsumerStatefulWidget {
  const MusimListScreen({super.key});

  @override
  ConsumerState<MusimListScreen> createState() => _MusimListScreenState();
}

class _MusimListScreenState extends ConsumerState<MusimListScreen> {
  _Filter _filter = _Filter.semua;

  @override
  Widget build(BuildContext context) {
    final musim = ref.watch(musimProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Musim Tanam')),
      floatingActionButton: Sid('fab_musim_baru',
          child: FloatingActionButton.extended(
            heroTag: 'fab_musim',
            onPressed: () => context.push('/musim-baru'),
            icon: const Icon(Icons.add),
            label: const Text('Musim baru'),
          )),
      body: musim.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            ErrorView(error: e, onRetry: () => ref.invalidate(musimProvider)),
        data: (semua) {
          if (semua.isEmpty) {
            return const EmptyView(
              ikon: '🌾',
              judul: 'Belum ada musim tanam',
              pesan: 'Tekan "Musim baru" untuk mulai mencatat.',
            );
          }
          final n = {
            _Filter.semua: semua.length,
            _Filter.berjalan: semua.where((m) => !m.musim.selesai).length,
            _Filter.selesai: semua.where((m) => m.musim.selesai).length,
          };
          final list = switch (_filter) {
            _Filter.semua => semua,
            _Filter.berjalan => semua.where((m) => !m.musim.selesai).toList(),
            _Filter.selesai => semua.where((m) => m.musim.selesai).toList(),
          };
          return Column(children: [
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final f in _Filter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Sid('filter_${f.name}',
                          child: ChoiceChip(
                            label: Text(
                                '${f.name[0].toUpperCase()}${f.name.substring(1)} (${n[f]})'),
                            selected: _filter == f,
                            onSelected: (_) => setState(() => _filter = f),
                          )),
                    ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? const EmptyView(
                      ikon: '🔍', judul: 'Tidak ada musim', pesan: 'Coba filter lain.')
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => MusimCard(
                        data: list[i],
                        onTap: () => context.push(Routes.detailMusim(list[i].id)),
                      ),
                    ),
            ),
          ]);
        },
      ),
    );
  }
}
