/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class AppException implements Exception {
  const AppException(this.pesan);
  final String pesan;

  @override
  String toString() => pesan;
}

/// Data tidak bisa dihapus karena masih dipakai data lain.
class DataDipakaiException extends AppException {
  const DataDipakaiException(super.pesan);
}

/// Musim sudah ditandai selesai, biaya dan panennya dikunci.
class MusimTerkunciException extends AppException {
  const MusimTerkunciException()
      : super('Musim sudah selesai dan dikunci. Buka kunci dulu untuk mengubah.');
}
