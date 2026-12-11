/// Format angka dan tanggal gaya Indonesia tanpa dependensi tambahan.
class Fmt {
  Fmt._();

  static const _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli',
    'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static String ribuan(int n) {
    final s = n.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return '${n < 0 ? '−' : ''}$buf';
  }

  /// 24000000 → "Rp 24.000.000", -500000 → "−Rp 500.000"
  static String rupiah(int n) =>
      n < 0 ? '−Rp ${ribuan(-n)}' : 'Rp ${ribuan(n)}';

  /// 5000.0 → "5.000", 1250.5 → "1.250,5"
  static String angka(double v, {int desimal = 1}) {
    final bagian = v.abs().toStringAsFixed(desimal).split('.');
    final bulat = int.parse(bagian[0]);
    final d = bagian.length > 1 ? bagian[1].replaceAll(RegExp(r'0+$'), '') : '';
    final negatif = v < 0 && (bulat != 0 || d.isNotEmpty);
    return '${negatif ? '−' : ''}${ribuan(bulat)}${d.isEmpty ? '' : ',$d'}';
  }

  /// Luas: di bawah 100 are tampil "50 are", selebihnya "1,2 ha".
  static String luas(double are) =>
      are >= 100 ? '${angka(are / 100, desimal: 2)} ha' : '${angka(are)} are';

  static String berat(double kg) =>
      kg >= 1000 ? '${angka(kg / 1000, desimal: 1)} t' : '${angka(kg)} kg';

  static String tanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

  static String tanggalPendek(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_bulan[d.month - 1].substring(0, 3)} ${d.year}';
}
