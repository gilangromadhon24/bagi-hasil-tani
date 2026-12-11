# PRD — Bagi Hasil Tani

## Ringkasan
Aplikasi Android offline untuk mencatat musim tanam sawah garapan: siapa pemilik, siapa penggarap, berapa biaya bersama, berapa hasil panen, lalu menghitung otomatis bagian pemilik dan penggarap dengan sistem **nandu** (1/2 : 1/2) atau **nelon** (1/3 : 2/3). UAS Pemrograman Mobile, NIM 2401020088.

## Target pengguna
- Pencatat tunggal (pemilik lahan, penggarap, atau ketua kelompok tani) dengan satu HP Android.
- Tidak terbiasa spreadsheet; butuh angka besar, istilah lokal (nandu, nelon, gabah), dan langkah singkat.

## User stories
1. Sebagai pencatat, saya menambah pemilik, penggarap, dan lahan beserta luasnya supaya bisa dipakai di musim tanam.
2. Sebagai pencatat, saya membuat musim tanam untuk satu lahan dan satu penggarap, lalu memilih sistem nandu atau nelon.
3. Sebagai pencatat, saya mencatat biaya bersama (bibit, pupuk, obat, lain-lain) selama musim berjalan.
4. Sebagai pencatat, saya mencatat hasil panen (kg) dan harga jual per kg, bisa lebih dari sekali.
5. Sebagai pencatat, saya melihat rincian bagi hasil: kotor, biaya, bersih, bagian pemilik, bagian penggarap — termasuk jika rugi.
6. Sebagai pencatat, saya mengubah atau menghapus data yang salah input.
7. Sebagai pencatat, saya melihat grafik hasil panen tiap musim (bonus).

## Daftar layar
| id | Nama | Tujuan | Komponen utama | Navigasi |
|---|---|---|---|---|
| beranda | Beranda | Ringkasan cepat | Kartu total musim aktif, total hasil bersih tahun ini, daftar musim aktif, FAB "Musim baru" | Bottom nav; tap musim → detail_musim |
| musim | Daftar Musim | Semua musim tanam | Filter chip (Semua / Berjalan / Selesai), kartu musim (lahan, penggarap, sistem, hasil bersih), FAB | Bottom nav; tap → detail_musim; FAB → form_musim |
| data | Data Master | CRUD pemilik, penggarap, lahan | Tab Pemilik / Penggarap / Lahan, list + tombol edit/hapus, FAB tambah | Bottom nav; FAB/edit → form data (dialog/halaman) |
| grafik | Grafik Panen | Bonus: riwayat panen | Bar chart kg per musim, toggle kg / rupiah, legenda | Bottom nav |
| form_musim | Form Musim | Tambah/ubah musim | Nama musim, dropdown lahan, dropdown penggarap, tanggal mulai, pilihan sistem (kartu nandu/nelon), simpan | Kembali ke musim/detail |
| detail_musim | Detail Musim | Biaya & panen satu musim | Header (lahan, pemilik, penggarap, sistem, status), tab Biaya / Panen, list item, FAB tambah, tombol "Lihat bagi hasil" | → form_panen / form biaya, → bagi_hasil |
| form_panen | Form Panen | Tambah/ubah catatan panen | Tanggal, berat kg, harga per kg, pratinjau hasil kotor, simpan | Kembali ke detail_musim |
| bagi_hasil | Rincian Bagi Hasil | Hasil hitungan | Kotor, biaya, bersih, bar porsi, kartu pemilik & penggarap, status untung/rugi, tombol tandai selesai | Kembali ke detail_musim |

Form biaya dan form data master memakai pola yang sama dengan form_panen.

## Alur pengguna utama (jadi tes E2E)
1. **data_master**: buka Data → tambah pemilik "Pak Darto" → tambah penggarap "Mas Joko" → tambah lahan "Sawah Lor" 50 are milik Pak Darto.
2. **musim_baru**: Musim → Musim baru → isi nama "MT I 2026", pilih Sawah Lor, Mas Joko, sistem Nandu → simpan → muncul di daftar.
3. **catat_biaya_panen**: buka musim → tab Biaya → tambah Pupuk Rp6.000.000 → tab Panen → tambah 5.000 kg × Rp6.000.
4. **bagi_hasil**: Lihat bagi hasil → kotor Rp30.000.000, bersih Rp24.000.000, pemilik Rp12.000.000, penggarap Rp12.000.000.
5. **validasi**: simpan form panen kosong / berat 0 → pesan error muncul, data tidak tersimpan.

## Model data (sqflite)
| Tabel | Kolom |
|---|---|
| pemilik | id INTEGER PK, nama TEXT NOT NULL, no_hp TEXT, alamat TEXT |
| penggarap | id INTEGER PK, nama TEXT NOT NULL, no_hp TEXT, alamat TEXT |
| lahan | id PK, nama TEXT NOT NULL, pemilik_id FK→pemilik, luas_are REAL > 0, lokasi TEXT |
| musim | id PK, nama TEXT NOT NULL, lahan_id FK→lahan, penggarap_id FK→penggarap, sistem TEXT ('nandu'/'nelon'), tanggal_mulai TEXT ISO, selesai INTEGER 0/1 |
| biaya | id PK, musim_id FK→musim ON DELETE CASCADE, kategori TEXT ('bibit','pupuk','obat','lain'), jumlah INTEGER ≥ 0, tanggal TEXT, keterangan TEXT |
| panen | id PK, musim_id FK→musim ON DELETE CASCADE, tanggal TEXT, berat_kg REAL > 0, harga_per_kg INTEGER > 0 |

Hapus pemilik/penggarap/lahan yang masih dipakai ditolak (`ON DELETE RESTRICT` + cek di service, pesan jelas).

## Aturan bisnis (kelas Dart murni, `lib/services/bagi_hasil_calculator.dart`)
- `SistemBagiHasil` menyimpan porsi pemilik sebagai pecahan (nandu 1/2, nelon 1/3) di `BagiHasilConfig` — satu tempat untuk diubah saat demo.
- `hasilKotor = Σ round(berat × harga)`; `hasilBersih = kotor − Σ biaya`.
- `pemilik = bersih × pembilang ~/ penyebut`; `penggarap = bersih − pemilik` (rugi ikut porsi yang sama).
- Validasi: berat > 0, harga > 0, biaya ≥ 0, luas > 0, nama wajib.

### Unit test (wajib + tambahan)
1. 5.000 kg × 6.000 = kotor 30.000.000, biaya 6.000.000 → bersih 24.000.000
2. Nandu → 12.000.000 / 12.000.000
3. Nelon → 8.000.000 / 16.000.000
4. Kotor 5.000.000, biaya 6.000.000, nandu → masing-masing −500.000
5. Nelon rugi 1.000.000 → −333.333 / −666.667, jumlah tetap −1.000.000
6. Nelon 10.000.000 → 3.333.333 / 6.666.667 (tidak ada rupiah hilang)
7. Validator menolak berat 0, harga negatif, biaya negatif
8. Model `toMap`/`fromMap` bolak-balik

## Non-goals
- Login, multi-user, sinkronisasi cloud.
- Pelacakan siapa yang menalangi biaya / utang-piutang.
- iOS build (lingkungan Windows).

## Asumsi
Lihat `docs/brief.md`. Kunci: uang `int` rupiah, rugi ikut porsi sistem, panen bisa beberapa kali, musim selesai dikunci.
