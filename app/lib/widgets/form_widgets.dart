import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/formatters.dart';
import 'common.dart';

/// Label di atas kolom input (gaya desain).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.teks, {super.key});
  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(teks, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      );
}

/// Kolom teks dengan label dan id untuk Maestro.
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.id,
    required this.label,
    required this.controller,
    this.validator,
    this.hint,
    this.suffix,
    this.prefix,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.maxLines = 1,
    this.textInputAction = TextInputAction.next,
  });

  final String id;
  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final String? hint;
  final String? suffix;
  final String? prefix;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final TextInputAction textInputAction;

  /// Angka bulat (rupiah).
  static final digits = [FilteringTextInputFormatter.digitsOnly];

  /// Angka dengan desimal koma (kg, are).
  static final desimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9,]'))];

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FieldLabel(label),
          Sid(id,
              child: TextFormField(
                controller: controller,
                validator: validator,
                keyboardType: keyboardType,
                inputFormatters: inputFormatters,
                onChanged: onChanged,
                maxLines: maxLines,
                textInputAction: textInputAction,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(
                  hintText: hint,
                  suffixText: suffix,
                  prefixText: prefix,
                ),
              )),
        ]),
      );
}

/// Pemilih tanggal yang tampil seperti kolom input.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String id;
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FieldLabel(label),
          Sid(id,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: value,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (d != null) onChanged(d);
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 20)),
                  child: Text(Fmt.tanggal(value)),
                ),
              )),
        ]),
      );
}

/// Kerangka halaman form: konten bisa digulir, tombol simpan di bawah,
/// ketuk area kosong untuk menutup keyboard.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.judul,
    required this.formKey,
    required this.children,
    required this.onSimpan,
    required this.labelSimpan,
    this.menyimpan = false,
    this.actions,
  });
  final String judul;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final VoidCallback onSimpan;
  final String labelSimpan;
  final bool menyimpan;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Scaffold(
          appBar: AppBar(title: Text(judul), actions: actions),
          body: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: children,
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Sid('btn_simpan',
                  child: FilledButton(
                    onPressed: menyimpan ? null : onSimpan,
                    child: menyimpan
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5))
                        : Text(labelSimpan),
                  )),
            ),
          ),
        ),
      );
}

/// Dropdown dengan label dan id.
class LabeledDropdown<T> extends StatelessWidget {
  const LabeledDropdown({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.hint,
    this.validator,
    this.helper,
  });
  final String id;
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String hint;
  final FormFieldValidator<T>? validator;
  final String? helper;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FieldLabel(label),
          Sid(id,
              child: DropdownButtonFormField<T>(
                initialValue: value,
                items: items,
                onChanged: onChanged,
                validator: validator,
                isExpanded: true,
                hint: Text(hint),
                decoration: InputDecoration(helperText: helper),
              )),
        ]),
      );
}
