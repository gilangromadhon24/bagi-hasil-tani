import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/biaya.dart';
import '../models/enums.dart';
import '../providers/providers.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/form_widgets.dart';

/// Tambah/ubah biaya bersama.
class FormBiayaScreen extends ConsumerStatefulWidget {
  const FormBiayaScreen({super.key, required this.musimId, this.biayaId});
  final int musimId;
  final int? biayaId;

  @override
  ConsumerState<FormBiayaScreen> createState() => _FormBiayaScreenState();
}

class _FormBiayaScreenState extends ConsumerState<FormBiayaScreen> {
  final _form = GlobalKey<FormState>();
  final _jumlah = TextEditingController();
  final _ket = TextEditingController();
  KategoriBiaya _kategori = KategoriBiaya.pupuk;
  DateTime _tanggal = DateTime.now();
  bool _menyimpan = false;
  Biaya? _lama;

  @override
  void initState() {
    super.initState();
    final m = ref.read(musimByIdProvider(widget.musimId)).value;
    if (widget.biayaId != null && m != null) {
      _lama = m.biaya.where((b) => b.id == widget.biayaId).firstOrNull;
      if (_lama != null) {
        _jumlah.text = '${_lama!.jumlah}';
        _ket.text = _lama!.keterangan;
        _kategori = _lama!.kategori;
        _tanggal = _lama!.tanggal;
      }
    }
  }

  @override
  void dispose() {
    _jumlah.dispose();
    _ket.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      await ref.read(musimProvider.notifier).simpanBiaya(Biaya(
            id: _lama?.id,
            musimId: widget.musimId,
            kategori: _kategori,
            jumlah: Validators.parseRupiah(_jumlah.text)!,
            tanggal: _tanggal,
            keterangan: _ket.text.trim(),
          ));
      if (!mounted) return;
      tampilPesan(context, 'Biaya disimpan');
      context.pop();
    } catch (e) {
      if (mounted) tampilPesan(context, pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) => FormPage(
        judul: _lama == null ? 'Catat biaya' : 'Ubah biaya',
        formKey: _form,
        onSimpan: _simpan,
        menyimpan: _menyimpan,
        labelSimpan: 'Simpan biaya',
        children: [
          const FieldLabel('Kategori'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final k in KategoriBiaya.values)
              Sid('kategori_${k.name}',
                  child: ChoiceChip(
                    label: Text('${k.ikon} ${k.label}'),
                    selected: _kategori == k,
                    selectedColor: AppColors.primarySoft,
                    onSelected: (_) => setState(() => _kategori = k),
                  )),
          ]),
          const SizedBox(height: 16),
          LabeledField(
            id: 'input_jumlah_biaya',
            label: 'Jumlah biaya',
            controller: _jumlah,
            prefix: 'Rp ',
            hint: '6000000',
            keyboardType: TextInputType.number,
            inputFormatters: LabeledField.digits,
            validator: Validators.jumlahBiaya,
          ),
          DateField(
            id: 'input_tanggal_biaya',
            label: 'Tanggal',
            value: _tanggal,
            onChanged: (v) => setState(() => _tanggal = v),
          ),
          LabeledField(
            id: 'input_keterangan',
            label: 'Keterangan (opsional)',
            controller: _ket,
            hint: 'contoh: Urea 2 karung',
            textInputAction: TextInputAction.done,
          ),
        ],
      );
}
