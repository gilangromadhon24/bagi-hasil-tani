import 'package:flutter/material.dart';

import '../models/musim_ringkas.dart';
import '../services/formatters.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Kartu ringkas satu musim (dipakai di Beranda dan Daftar Musim).
class MusimCard extends StatelessWidget {
  const MusimCard({super.key, required this.data, required this.onTap});
  final MusimRingkas data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = data.rincian;
    final m = data.musim;
    final (label, nilai, warna) = !data.sudahPanen
        ? (
            data.biaya.isEmpty ? 'Belum ada catatan' : 'Biaya',
            data.biaya.isEmpty ? '' : Fmt.rupiah(r.totalBiaya),
            AppColors.danger,
          )
        : r.rugi
            ? ('Rugi', Fmt.rupiah(r.hasilBersih), AppColors.danger)
            : ('Bersih', Fmt.rupiah(r.hasilBersih), AppColors.text);

    return Sid('musim_${m.id}',
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(m.nama,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text('${data.lahanNama} · ${data.pemilikNama} ↔ ${data.penggarapNama}',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ]),
                  ),
                  StatusChip(selesai: m.selesai),
                ]),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: AppColors.line),
                ),
                Row(children: [
                  SistemChip(m.sistem),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: '$label ', style: const TextStyle(color: AppColors.muted)),
                        TextSpan(
                            text: nilai,
                            style: TextStyle(fontWeight: FontWeight.w700, color: warna)),
                      ]),
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ]),
              ]),
            ),
          ),
        ));
  }
}
