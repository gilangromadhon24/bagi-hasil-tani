/// Validasi input form. Mengembalikan pesan error, atau null jika valid.
/// Dipisah dari widget supaya bisa diuji dengan unit test.
class Validators {
  Validators._();

  /// Mengubah teks angka format Indonesia ("5.000", "1.250,5") menjadi double.
  /// Titik = pemisah ribuan, koma = desimal.
  static double? parseAngka(String? teks) {
    if (teks == null) return null;
    final bersih =
        teks.trim().replaceAll(' ', '').replaceAll('.', '').replaceAll(',', '.');
    if (bersih.isEmpty) return null;
    return double.tryParse(bersih);
  }

  /// Rupiah harus bilangan bulat.
  static int? parseRupiah(String? teks) {
    final v = parseAngka(teks);
    if (v == null || v != v.truncateToDouble()) return null;
    return v.toInt();
  }

  static String? wajib(String? v, String namaField) =>
      (v == null || v.trim().isEmpty) ? '$namaField wajib diisi' : null;

  static String? nama(String? v, {String namaField = 'Nama'}) {
    final e = wajib(v, namaField);
    if (e != null) return e;
    if (v!.trim().length < 2) return '$namaField minimal 2 huruf';
    if (v.trim().length > 50) return '$namaField maksimal 50 huruf';
    return null;
  }

  static String? noHp(String? v) {
    if (v == null || v.trim().isEmpty) return null; // opsional
    if (!RegExp(r'^(\+62|0)[0-9]{8,13}$').hasMatch(v.trim())) {
      return 'No. HP tidak valid (contoh 081234567890)';
    }
    return null;
  }

  static String? beratKg(String? v) {
    if (v == null || v.trim().isEmpty) return 'Berat panen wajib diisi';
    final n = parseAngka(v);
    if (n == null) return 'Berat harus berupa angka';
    if (n <= 0) return 'Berat panen harus lebih dari 0 kg';
    if (n > 1000000) return 'Berat terlalu besar (maks. 1.000.000 kg)';
    return null;
  }

  static String? hargaPerKg(String? v) {
    if (v == null || v.trim().isEmpty) return 'Harga per kg wajib diisi';
    final n = parseRupiah(v);
    if (n == null) return 'Harga harus bilangan bulat rupiah';
    if (n <= 0) return 'Harga per kg harus lebih dari Rp 0';
    if (n > 1000000) return 'Harga per kg terlalu besar';
    return null;
  }

  static String? jumlahBiaya(String? v) {
    if (v == null || v.trim().isEmpty) return 'Jumlah biaya wajib diisi';
    final n = parseRupiah(v);
    if (n == null) return 'Jumlah harus bilangan bulat rupiah';
    if (n < 0) return 'Biaya tidak boleh negatif';
    if (n == 0) return 'Biaya harus lebih dari Rp 0';
    if (n > 10000000000) return 'Biaya terlalu besar';
    return null;
  }

  static String? luasAre(String? v) {
    if (v == null || v.trim().isEmpty) return 'Luas lahan wajib diisi';
    final n = parseAngka(v);
    if (n == null) return 'Luas harus berupa angka';
    if (n <= 0) return 'Luas lahan harus lebih dari 0 are';
    if (n > 100000) return 'Luas terlalu besar (maks. 100.000 are)';
    return null;
  }

  static String? pilihan(Object? v, String namaField) =>
      v == null ? '$namaField wajib dipilih' : null;
}
