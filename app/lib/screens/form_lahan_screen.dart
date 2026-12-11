import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/lahan.dart';
import '../providers/providers.dart';
import '../router.dart';
import '../models/enums.dart';
import '../services/formatters.dart';
import '../services/validators.dart';
import '../widgets/common.dart';
import '../widgets/form_widgets.dart';

/// Tambah/ubah lahan.
class FormLahanScreen extends ConsumerStatefulWidget {
  const FormLahanScreen({super.key, this.lahanId});
  final int? lahanId;

  @override
  ConsumerState<FormLahanScreen> createState() => _FormLahanScreenState();
}

class _FormLahanScreenState extends ConsumerState<FormLahanScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _luas = TextEditingController();
  final _lokasi = TextEditingController();
  int? _pemilikId;
  bool _menyimpan = false;
  Lahan? _lama;

  @override
  void initState() {
    super.initState();
    if (widget.lahanId != null) {
      _lama = ref.read(masterProvider).value?.lahanById(widget.lahanId!);
      if (_lama != null) {
        _nama.text = _lama!.nama;
        _luas.text = Fmt.angka(_lama!.luasAre).replaceAll('.', '');
        _lokasi.text = _lama!.lokasi;
        _pemilikId = _lama!.pemilikId;
      }
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _luas.dispose();
    _lokasi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      await ref.read(masterProvider.notifier).simpanLahan(Lahan(
            id: _lama?.id,
            nama: _nama.text.trim(),
            pemilikId: _pemilikId!,
            luasAre: Validators.parseAngka(_luas.text)!,
            lokasi: _lokasi.text.trim(),
          ));
      if (!mounted) return;
      tampilPesan(context, 'Lahan disimpan');
      context.pop();
    } catch (e) {
      if (mounted) tampilPesan(context, pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pemilik = ref.watch(masterProvider).value?.pemilik ?? const [];
    final luas = Validators.parseAngka(_luas.text);
    return FormPage(
      judul: _lama == null ? 'Tambah lahan' : 'Ubah lahan',
      formKey: _form,
      onSimpan: _simpan,
      menyimpan: _menyimpan,
      labelSimpan: 'Simpan lahan',
      children: [
        LabeledField(
          id: 'input_nama_lahan',
          label: 'Nama lahan',
          controller: _nama,
          hint: 'contoh: Sawah Lor',
          validator: (v) => Validators.nama(v, namaField: 'Nama lahan'),
        ),
        if (pemilik.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Belum ada pemilik'),
                subtitle: const Text('Tambah pemilik dulu sebelum menambah lahan.'),
                trailing: TextButton(
                  onPressed: () => context.push(Routes.orang(Peran.pemilik)),
                  child: const Text('Tambah'),
                ),
              ),
            ),
          ),
        LabeledDropdown<int>(
          id: 'pilih_pemilik',
          label: 'Pemilik lahan',
          hint: 'Pilih pemilik',
          value: _pemilikId,
          items: [
            for (final o in pemilik)
              DropdownMenuItem(value: o.id, child: Text(o.nama)),
          ],
          onChanged: (v) => setState(() => _pemilikId = v),
          validator: (v) => Validators.pilihan(v, 'Pemilik'),
        ),
        LabeledField(
          id: 'input_luas',
          label: 'Luas lahan',
          controller: _luas,
          suffix: 'are',
          hint: '50',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: LabeledField.desimal,
          validator: Validators.luasAre,
          onChanged: (_) => setState(() {}),
        ),
        if (luas != null && luas > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text('= ${Fmt.angka(luas / 100, desimal: 2)} hektar (1 ha = 100 are)',
                style: const TextStyle(fontSize: 12)),
          ),
        LabeledField(
          id: 'input_lokasi',
          label: 'Lokasi (opsional)',
          controller: _lokasi,
          hint: 'Desa / blok',
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
