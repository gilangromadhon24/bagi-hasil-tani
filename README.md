# Bagi Hasil Tani 🌾

Aplikasi Flutter untuk mencatat musim tanam sawah garapan dan menghitung **bagi hasil antara pemilik lahan dan penggarap** dengan sistem **nandu** (½ : ½) atau **nelon** (⅓ : ⅔).

| | |
|---|---|
| **Nama** | Moch. Gilang Romadhon |
| **NIM** | 2401020088 |
| **Judul aplikasi** | Bagi Hasil Petani Penggarap |
| **Mata kuliah** | Pemrograman Mobile (IF23P1903), TI PAGI3 Jumat |
| **Dosen** | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |

## Screenshot

| Beranda | Data Master | Daftar Musim | Form Musim |
|---|---|---|---|
| ![Beranda](docs/screenshots/beranda.png) | ![Data Master](docs/screenshots/data.png) | ![Daftar Musim](docs/screenshots/musim.png) | ![Form Musim](docs/screenshots/form_musim.png) |

| Detail Musim | Catat Panen | Rincian Bagi Hasil | Grafik Panen (bonus) |
|---|---|---|---|
| ![Detail Musim](docs/screenshots/detail_musim.png) | ![Form Panen](docs/screenshots/form_panen.png) | ![Bagi Hasil](docs/screenshots/bagi_hasil.png) | ![Grafik](docs/screenshots/grafik.png) |

| Validasi form | Hapus data yang masih dipakai ditolak |
|---|---|
| ![Validasi](docs/screenshots/validasi.png) | ![Hapus ditolak](docs/screenshots/hapus_ditolak.png) |

## Fitur

**Fitur wajib**
1. Data pemilik lahan, penggarap, dan lahan (luas dalam are, 1 ha = 100 are).
2. Musim tanam dan pilihan sistem bagi hasil (nandu / nelon).
3. Catat biaya bersama: bibit, pupuk, obat, lain-lain.
4. Catat hasil panen (kg) dan harga jual per kg, boleh lebih dari sekali per musim.
5. Rincian bagi hasil per musim: hasil kotor, biaya, hasil bersih, bagian pemilik dan penggarap.

**Bonus:** grafik riwayat hasil panen per musim (berat kg atau hasil bersih Rp).

**Tambahan:** musim yang sudah selesai dikunci, ringkasan di beranda, filter musim (berjalan / selesai), produktivitas ton/ha.

## Aturan bisnis

| Aturan | Rumus |
|---|---|
| Hasil kotor | Σ (berat panen × harga per kg) |
| Hasil bersih | hasil kotor − biaya bersama |
| Nandu | pemilik ½, penggarap ½ dari hasil bersih |
| Nelon | pemilik ⅓, penggarap ⅔ dari hasil bersih |
| Rugi | jika hasil bersih negatif, kerugian dibagi dengan porsi yang sama |

Semua aturan ada di kelas Dart murni [`lib/services/bagi_hasil_calculator.dart`](app/lib/services/bagi_hasil_calculator.dart) (tanpa widget).

**Asumsi pembulatan:** uang disimpan sebagai bilangan bulat rupiah. Bagian pemilik = `bersih × pembilang ~/ penyebut` (dibulatkan menuju nol), bagian penggarap = `bersih − bagian pemilik`. Dengan begitu pemilik + penggarap selalu sama dengan hasil bersih, tidak ada rupiah yang hilang saat dibagi 3.

### Mengubah aturan (untuk demo)

Porsi tiap sistem diatur di satu tempat:

```dart
// app/lib/services/bagi_hasil_calculator.dart
static const Map<SistemBagiHasil, Porsi> porsiPemilik = {
  SistemBagiHasil.nandu: Porsi(1, 2), // 1/2 pemilik, 1/2 penggarap
  SistemBagiHasil.nelon: Porsi(1, 3), // 1/3 pemilik, 2/3 penggarap
};
```

Contoh: ubah nelon menjadi `Porsi(2, 5)`, lalu jalankan `flutter test`. Tes yang memakai angka lama akan gagal dan menunjukkan nilai barunya.

## Contoh uji (unit test)

| Kasus | Hasil |
|---|---|
| Panen 5.000 kg × Rp6.000, biaya Rp6.000.000 | kotor Rp30.000.000, bersih Rp24.000.000 |
| Nandu | pemilik Rp12.000.000, penggarap Rp12.000.000 |
| Nelon | pemilik Rp8.000.000, penggarap Rp16.000.000 |
| Kotor Rp5.000.000, biaya Rp6.000.000, nandu | masing-masing rugi Rp500.000 |
| Nelon rugi Rp1.000.000 | pemilik −Rp333.333, penggarap −Rp666.667 |
| Nelon Rp10.000.000 | Rp3.333.333 + Rp6.666.667 = Rp10.000.000 |

Total 16 unit test di folder [`app/test`](app/test): kalkulator bagi hasil, validasi form, formatter, dan `toMap` / `fromMap` semua model.

## Teknologi

- Flutter (stable) + Dart 3
- State management: **Riverpod** (`flutter_riverpod`)
- Navigasi: **go_router** (bottom navigation dengan `StatefulShellRoute`)
- Penyimpanan lokal: **sqflite** (data tetap ada setelah aplikasi ditutup, tanpa internet)
- Uji E2E: Maestro

## Struktur folder

```
app/lib/
  main.dart              # MaterialApp.router + ProviderScope
  router.dart            # semua rute go_router
  models/                # Orang, Lahan, Musim, Biaya, Panen (+ fromMap/toMap)
  services/              # kalkulator bagi hasil, validator, formatter,
                         # database sqflite, repository
  providers/             # Riverpod: MasterNotifier, MusimNotifier
  screens/               # 11 layar + shell bottom nav (beranda, data, musim, detail, 5 form, bagi hasil, grafik)
  widgets/               # komponen bersama (empty/loading/error, kartu musim, grafik)
  theme/                 # warna dan ThemeData
app/test/                # unit test
.maestro/                # flow E2E Maestro
```

## Cara menjalankan

Prasyarat: Flutter stable, Android SDK, emulator atau HP Android.

```bash
cd app
flutter pub get
flutter analyze      # tidak ada issue
flutter test         # 16 test lulus
flutter run          # jalankan di emulator / HP
```

Build APK release:

```bash
cd app
flutter build apk --release
# hasil: app/build/app/outputs/flutter-apk/app-release.apk
```

Pasang APK di HP: kirim file APK ke HP Android lalu buka, atau `adb install -r app-release.apk`.

### Uji E2E (opsional)

Dengan emulator menyala dan aplikasi terpasang:

```bash
maestro test .maestro/flows/
```

Flow yang diuji: `data_master`, `musim_baru`, `catat_biaya_panen`, `bagi_hasil`, `validasi`.

## Alur pemakaian

1. **Data** → tambah pemilik, penggarap, lalu lahan (pilih pemiliknya).
2. **Musim** → *Musim baru* → pilih lahan, penggarap, dan sistem nandu/nelon.
3. Di detail musim, tab **Biaya** → catat bibit/pupuk/obat; tab **Panen** → catat berat dan harga.
4. **Lihat bagi hasil** → rincian bagian pemilik dan penggarap.
5. **Tandai musim selesai** untuk mengunci data musim itu.
