import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/enums.dart';
import '../models/musim.dart';
import '../providers/providers.dart';
import '../router.dart';
import '../services/bagi_hasil_calculator.dart';
import '../services/formatters.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/form_widgets.dart';

/// Tambah/ubah musim tanam.
class FormMusimScreen extends ConsumerStatefulWidget {
  const FormMusimScreen({super.key, this.musimId});
  final int? musimId;

  @override
  ConsumerState<FormMusimScreen> createState() => _FormMusimScreenState();
}

class _FormMusimScreenState extends ConsumerState<FormMusimScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  int? _lahanId;
  int? _penggarapId;
  DateTime _mulai = DateTime.now();
  SistemBagiHasil _sistem = SistemBagiHasil.nandu;
  bool _menyimpan = false;
  Musim? _lama;

  @override
  void initState() {
    super.initState();
    if (widget.musimId != null) {
      _lama = ref
          .read(musimProvider)
          .value
          ?.where((m) => m.id == widget.musimId)
          .firstOrNull
          ?.musim;
      if (_lama != null) {
        _nama.text = _lama!.nama;
        _lahanId = _lama!.lahanId;
        _penggarapId = _lama!.penggarapId;
        _mulai = _lama!.tanggalMulai;
        _sistem = _lama!.sistem;
      }
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      final id = await ref.read(musimProvider.notifier).simpanMusim(Musim(
            id: _lama?.id,
            nama: _nama.text.trim(),
            lahanId: _lahanId!,
            penggarapId: _penggarapId!,
            sistem: _sistem,
            tanggalMulai: _mulai,
            selesai: _lama?.selesai ?? false,
          ));
      if (!mounted) return;
      tampilPesan(context, 'Musim disimpan');
      if (_lama == null) {
        context.pushReplacement(Routes.detailMusim(id));
      } else {
        context.pop();
      }
    } catch (e) {
      if (mounted) tampilPesan(context, pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final master = ref.watch(masterProvider);
    return master.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(appBar: AppBar(), body: ErrorView(error: e)),
      data: (d) {
        if (d.lahan.isEmpty || d.penggarap.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Musim baru')),
            body: EmptyView(
              ikon: '📋',
              judul: 'Data belum lengkap',
              pesan: 'Butuh minimal 1 lahan dan 1 penggarap. '
                  'Isi dulu di menu Data.',
              aksi: FilledButton(
                onPressed: () {
                  context.pop();
                  context.go('/data');
                },
                child: const Text('Buka menu Data'),
              ),
            ),
          );
        }
        final lahan = _lahanId == null ? null : d.lahanById(_lahanId!);
        return FormPage(
          judul: _lama == null ? 'Musim baru' : 'Ubah musim',
          formKey: _form,
          onSimpan: _simpan,
          menyimpan: _menyimpan,
          labelSimpan: 'Simpan musim',
          children: [
            LabeledField(
              id: 'input_nama_musim',
              label: 'Nama musim',
              controller: _nama,
              hint: 'contoh: MT I 2026',
              validator: (v) => Validators.nama(v, namaField: 'Nama musim'),
              textInputAction: TextInputAction.done,
            ),
            LabeledDropdown<int>(
              id: 'pilih_lahan',
              label: 'Lahan',
              hint: 'Pilih lahan',
              value: _lahanId,
              helper: lahan == null
                  ? null
                  : 'Pemilik: ${d.pemilikById(lahan.pemilikId)?.nama ?? '?'}',
              items: [
                for (final l in d.lahan)
                  DropdownMenuItem(
                      value: l.id, child: Text('${l.nama} · ${Fmt.luas(l.luasAre)}')),
              ],
              onChanged: (v) => setState(() => _lahanId = v),
              validator: (v) => Validators.pilihan(v, 'Lahan'),
            ),
            LabeledDropdown<int>(
              id: 'pilih_penggarap',
              label: 'Penggarap',
              hint: 'Pilih penggarap',
              value: _penggarapId,
              items: [
                for (final o in d.penggarap)
                  DropdownMenuItem(value: o.id, child: Text(o.nama)),
              ],
              onChanged: (v) => setState(() => _penggarapId = v),
              validator: (v) => Validators.pilihan(v, 'Penggarap'),
            ),
            DateField(
              id: 'input_tanggal_mulai',
              label: 'Tanggal mulai tanam',
              value: _mulai,
              onChanged: (v) => setState(() => _mulai = v),
            ),
            const FieldLabel('Sistem bagi hasil'),
            Row(children: [
              for (final s in SistemBagiHasil.values) ...[
                Expanded(child: _kartuSistem(s)),
                if (s != SistemBagiHasil.values.last) const SizedBox(width: 10),
              ],
            ]),
          ],
        );
      },
    );
  }

  Widget _kartuSistem(SistemBagiHasil s) {
    final on = _sistem == s;
    final pm = BagiHasilConfig.pemilik(s);
    final pg = BagiHasilConfig.penggarap(s);
    return Sid('sistem_${s.name}',
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => setState(() => _sistem = s),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: on ? AppColors.primarySoft : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                  color: on ? AppColors.primary : AppColors.line, width: 1.5),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(s.label,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                if (on) const Icon(Icons.check_circle, color: AppColors.primary, size: 18),
              ]),
              Text('Pemilik ${pm.label} · Penggarap ${pg.label}',
                  style: const TextStyle(fontSize: 11, color: AppColors.muted)),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  height: 8,
                  child: Row(children: [
                    Expanded(flex: pm.pembilang, child: Container(color: AppColors.pemilik)),
                    Expanded(
                        flex: pg.pembilang,
                        child: Container(
                            color: AppColors.penggarap.withValues(alpha: .6))),
                  ]),
                ),
              ),
            ]),
          ),
        ));
  }
}
