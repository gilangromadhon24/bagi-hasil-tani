import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../services/bagi_hasil_calculator.dart';
import '../services/exceptions.dart';
import '../theme/app_theme.dart';

/// Memberi id yang stabil untuk tes E2E Maestro (resource-id di Android).
/// `container: true` wajib supaya id tidak menempel ke node induk.
class Sid extends StatelessWidget {
  const Sid(this.id, {super.key, required this.child});
  final String id;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(identifier: id, container: true, child: child);
}

/// Tampilan saat data sedang dimuat.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.pesan = 'Memuat data...'});
  final String pesan;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(pesan, style: const TextStyle(color: AppColors.muted)),
        ]),
      );
}

/// Tampilan saat data kosong.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.aksi,
  });
  final String ikon;
  final String judul;
  final String pesan;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(ikon, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(judul,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(pesan,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted)),
            if (aksi != null) ...[const SizedBox(height: 16), aksi!],
          ]),
        ),
      );
}

/// Tampilan saat terjadi error, dengan tombol coba lagi.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, size: 56, color: AppColors.danger),
            const SizedBox(height: 12),
            const Text('Gagal memuat data',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(pesanError(error),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted)),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              Sid('btn_coba_lagi',
                  child: OutlinedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'))),
            ],
          ]),
        ),
      );
}

String pesanError(Object e) =>
    e is AppException ? e.pesan : 'Terjadi kesalahan: $e';

void tampilPesan(BuildContext context, String pesan, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(pesan),
      backgroundColor: error ? AppColors.danger : null,
    ));
}

Future<bool> konfirmasi(BuildContext context,
    {required String judul, required String pesan, String ya = 'Hapus'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(judul),
      content: Text(pesan),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        Sid('btn_konfirmasi_ya',
            child: TextButton(
                onPressed: () => Navigator.pop(c, true),
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: Text(ya))),
      ],
    ),
  );
  return r ?? false;
}

class Pill extends StatelessWidget {
  const Pill(this.teks, {super.key, required this.bg, required this.fg});
  final String teks;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Text(teks,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
      );
}

class SistemChip extends StatelessWidget {
  const SistemChip(this.sistem, {super.key});
  final SistemBagiHasil sistem;

  @override
  Widget build(BuildContext context) {
    final pm = BagiHasilConfig.pemilik(sistem);
    final pg = BagiHasilConfig.penggarap(sistem);
    final nandu = sistem == SistemBagiHasil.nandu;
    return Pill('${sistem.label} ${pm.label} : ${pg.label}',
        bg: nandu ? AppColors.accentSoft : AppColors.pemilikSoft,
        fg: nandu ? AppColors.accentText : AppColors.pemilik);
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.selesai});
  final bool selesai;

  @override
  Widget build(BuildContext context) => selesai
      ? const Pill('Selesai', bg: Color(0xFFECEFEA), fg: AppColors.muted)
      : const Pill('Berjalan', bg: AppColors.primarySoft, fg: AppColors.primaryDark);
}

/// Teks angka yang mengecil otomatis supaya tidak terpotong.
class FitText extends StatelessWidget {
  const FitText(this.teks, {super.key, this.style, this.align = Alignment.centerLeft});
  final String teks;
  final TextStyle? style;
  final Alignment align;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: align,
        child: Text(teks, maxLines: 1, style: style),
      );
}
