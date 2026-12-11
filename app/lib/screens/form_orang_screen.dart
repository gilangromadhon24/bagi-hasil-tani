import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/enums.dart';
import '../models/orang.dart';
import '../providers/providers.dart';
import '../services/validators.dart';
import '../widgets/common.dart';
import '../widgets/form_widgets.dart';

/// Tambah/ubah pemilik atau penggarap.
class FormOrangScreen extends ConsumerStatefulWidget {
  const FormOrangScreen({super.key, required this.peran, this.orangId});
  final Peran peran;
  final int? orangId;

  @override
  ConsumerState<FormOrangScreen> createState() => _FormOrangScreenState();
}

class _FormOrangScreenState extends ConsumerState<FormOrangScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _hp = TextEditingController();
  final _alamat = TextEditingController();
  bool _menyimpan = false;
  Orang? _lama;

  @override
  void initState() {
    super.initState();
    if (widget.orangId != null) {
      final d = ref.read(masterProvider).value;
      _lama = d?.orang(widget.peran).where((o) => o.id == widget.orangId).firstOrNull;
      _nama.text = _lama?.nama ?? '';
      _hp.text = _lama?.noHp ?? '';
      _alamat.text = _lama?.alamat ?? '';
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      await ref.read(masterProvider.notifier).simpanOrang(Orang(
            id: _lama?.id,
            peran: widget.peran,
            nama: _nama.text.trim(),
            noHp: _hp.text.trim(),
            alamat: _alamat.text.trim(),
          ));
      if (!mounted) return;
      tampilPesan(context, '${widget.peran.label} disimpan');
      context.pop();
    } catch (e) {
      if (mounted) tampilPesan(context, pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.peran.label;
    return FormPage(
      judul: _lama == null ? 'Tambah ${label.toLowerCase()}' : 'Ubah ${label.toLowerCase()}',
      formKey: _form,
      onSimpan: _simpan,
      menyimpan: _menyimpan,
      labelSimpan: 'Simpan ${label.toLowerCase()}',
      children: [
        LabeledField(
          id: 'input_nama',
          label: 'Nama $label',
          controller: _nama,
          hint: widget.peran == Peran.pemilik ? 'contoh: Pak Darto' : 'contoh: Mas Joko',
          validator: (v) => Validators.nama(v, namaField: 'Nama'),
        ),
        LabeledField(
          id: 'input_hp',
          label: 'No. HP (opsional)',
          controller: _hp,
          hint: '081234567890',
          keyboardType: TextInputType.phone,
          validator: Validators.noHp,
        ),
        LabeledField(
          id: 'input_alamat',
          label: 'Alamat (opsional)',
          controller: _alamat,
          hint: 'Desa / dusun',
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
