# STATUS — Bagi Hasil Tani (laporan akhir)

UAS Pemrograman Mobile TI PAGI3 · NIM 2401020088 · Aplikasi Bagi Hasil Petani Penggarap.

- Dashboard: http://localhost:4000 (pm2 `builder-bagi_hasil`, tetap menyala)
- Stack: Flutter 3.47.7 + Riverpod 3.5 + go_router 18 + sqflite (offline, pengganti Supabase sesuai syarat UAS no. 4)
- Platform: Android (Windows, iOS tidak tersedia). AVD `Pixel_8`, serial `emulator-5554`.

| Tahap | Status |
|---|---|
| intake | done — docs/brief.md |
| design | done — docs/PRD.md, 8 layar di design/screens, PNG di design/png |
| build | done — app/, APK release di dist/ |
| promo | skipped — atas permintaan user (promo/copy.md sudah ada sebagai draf) |
| test | done — 5/5 flow Maestro lulus |
| fix | skipped — tidak ada tes gagal |

## Yang dibangun
- 8 layar utama + form biaya/pemilik/penggarap/lahan, navigasi go_router (StatefulShellRoute + bottom nav).
- CRUD pemilik, penggarap, lahan, musim, biaya, panen (sqflite, foreign key, hapus berantai biaya/panen saat musim dihapus, hapus master yang masih dipakai ditolak).
- Aturan bisnis di `app/lib/services/bagi_hasil_calculator.dart` (kelas Dart murni). Ubah aturan saat demo: `BagiHasilConfig.porsiPemilik`.
- Validasi form (`app/lib/services/validators.dart`), tampilan kosong / memuat / error (`app/lib/widgets/common.dart`).
- Bonus: grafik panen per musim (kg / hasil bersih).

## Hasil uji
- `flutter analyze`: tidak ada issue.
- `flutter test`: 16 test lulus (4 contoh uji soal + nelon rugi, pembulatan nelon, panen bertahap, validator, formatter, toMap/fromMap).
- Maestro Android: data_master, musim_baru, catat_biaya_panen, bagi_hasil, validasi → semua pass. Tur 8 layar pass.

## Cara menjalankan
```
cd app
flutter pub get
flutter test
flutter run
```
APK release: `dist/bagi_hasil-1.0.0-release.apk` (52 MB, ditandatangani debug key — untuk sideload, bukan Play Store).
Pasang: `adb install -r dist/bagi_hasil-1.0.0-release.apk`, atau kirim file APK ke HP Android lalu buka.
E2E: `maestro --device emulator-5554 test .maestro/flows/`.

## Sisa pekerjaan untuk pengumpulan UAS
- README.md (nama, NIM, judul, cara menjalankan, ≥4 screenshot — bisa pakai `.builder/artifacts/build/android/*.png`).
- Push ke repository GitHub.
- Video demo 3–5 menit.
