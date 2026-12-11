import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/panen.dart';
import '../providers/providers.dart';
import '../services/bagi_hasil_calculator.dart';
import '../services/formatters.dart';
import '../services/validators.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/form_widgets.dart';

/// Tambah/ubah catatan panen: berat (kg) dan harga jual per kg.
class FormPanenScreen extends ConsumerStatefulWidget {
  const FormPanenScreen({super.key, required this.musimId, this.panenId});
  final int musimId;
  final int? panenId;

  @override
  ConsumerState<FormPanenScreen> createState() => _FormPanenScreenState();
}

class _FormPanenScreenState extends ConsumerState<FormPanenScreen> {
  final _form = GlobalKey<FormState>();
  final _berat = TextEditingController();
  final _harga = TextEditingController();
  DateTime _tanggal = DateTime.now();
  bool _menyimpan = false;
  Panen? _lama;

  @override
  void initState() {
    super.initState();
    final m = ref.read(musimByIdProvider(widget.musimId)).value;
    if (widget.panenId != null && m != null) {
      _lama = m.panen.where((p) => p.id == widget.panenId).firstOrNull;
      if (_lama != null) {
        _berat.text = Fmt.angka(_lama!.beratKg).replaceAll('.', '');
        _harga.text = '${_lama!.hargaPerKg}';
        _tanggal = _lama!.tanggal;
      }
    }
  }

  @override
  void dispose() {
    _berat.dispose();
    _harga.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    try {
      await ref.read(musimProvider.notifier).simpanPanen(Panen(
            id: _lama?.id,
            musimId: widget.musimId,
            tanggal: _tanggal,
            beratKg: Validators.parseAngka(_berat.text)!,
            hargaPerKg: Validators.parseRupiah(_harga.text)!,
          ));
      if (!mounted) return;
      tampilPesan(context, 'Panen disimpan');
      context.pop();
    } catch (e) {
      if (mounted) tampilPesan(context, pesanError(e), error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(musimByIdProvider(widget.musimId)).value;
    final berat = Validators.parseAngka(_berat.text);
    final harga = Validators.parseRupiah(_harga.text);
    final ok = berat != null && berat > 0 && harga != null && harga > 0;
    return FormPage(
      judul: _lama == null ? 'Catat panen' : 'Ubah panen',
      formKey: _form,
      onSimpan: _simpan,
      menyimpan: _menyimpan,
      labelSimpan: 'Simpan panen',
      children: [
        if (m != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text('${m.musim.nama} · ${m.lahanNama}',
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ),
        DateField(
          id: 'input_tanggal_panen',
          label: 'Tanggal panen',
          value: _tanggal,
          onChanged: (v) => setState(() => _tanggal = v),
        ),
        LabeledField(
          id: 'input_berat',
          label: 'Berat gabah',
          controller: _berat,
          suffix: 'kg',
          hint: '5000',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: LabeledField.desimal,
          validator: Validators.beratKg,
          onChanged: (_) => setState(() {}),
        ),
        LabeledField(
          id: 'input_harga',
          label: 'Harga jual per kg',
          controller: _harga,
          prefix: 'Rp ',
          suffix: '/kg',
          hint: '6000',
          keyboardType: TextInputType.number,
          inputFormatters: LabeledField.digits,
          validator: Validators.hargaPerKg,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.done,
        ),
        Sid('pratinjau_kotor',
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('PRATINJAU HASIL KOTOR',
                    style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accentText)),
                const SizedBox(height: 2),
                FitText(
                    ok
                        ? Fmt.rupiah(BagiHasilCalculator.hasilKotorPanen(berat, harga))
                        : 'Rp -',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                Text(
                    ok
                        ? '${Fmt.angka(berat)} kg × ${Fmt.rupiah(harga)}'
                        : 'Isi berat dan harga untuk melihat hasil',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ]),
            )),
      ],
    );
  }
}
