import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BarItem {
  const BarItem({required this.label, required this.nilai, required this.teks});
  final String label;
  final double nilai;
  final String teks;
}

/// Grafik batang sederhana tanpa paket tambahan.
/// Nilai negatif (rugi) digambar ke bawah garis nol dengan warna merah.
class SimpleBarChart extends StatelessWidget {
  const SimpleBarChart({super.key, required this.items, this.height = 260});
  final List<BarItem> items;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxPos = items.map((e) => e.nilai).fold<double>(0, math.max);
    final maxNeg = items.map((e) => -e.nilai).fold<double>(0, math.max);
    final total = (maxPos + maxNeg) == 0 ? 1.0 : maxPos + maxNeg;
    const labelH = 34.0;
    const valueH = 18.0;
    final area = height - labelH - valueH * 2;
    final atas = area * maxPos / total;
    final bawah = area * maxNeg / total;

    return SizedBox(
      height: height,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
              minWidth: MediaQuery.sizeOf(context).width - 64),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final it in items)
                SizedBox(
                  width: 64,
                  child: Column(children: [
                    // bagian positif
                    SizedBox(
                      height: atas + valueH,
                      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                        if (it.nilai >= 0) ...[
                          Text(it.teks,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                          Container(
                            width: 28,
                            height: area * it.nilai / total,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
                            ),
                          ),
                        ],
                      ]),
                    ),
                    Container(height: 1, color: AppColors.line),
                    // bagian negatif
                    SizedBox(
                      height: bawah + valueH,
                      child: Column(children: [
                        if (it.nilai < 0) ...[
                          Container(
                            width: 28,
                            height: area * -it.nilai / total,
                            decoration: const BoxDecoration(
                              color: AppColors.danger,
                              borderRadius:
                                  BorderRadius.vertical(bottom: Radius.circular(6)),
                            ),
                          ),
                          Text(it.teks,
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.danger)),
                        ],
                      ]),
                    ),
                    SizedBox(
                      height: labelH - 1,
                      child: Text(it.label,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                    ),
                  ]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
