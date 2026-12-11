# Brief — Bagi Hasil Tani

**Sumber:** UAS Pemrograman Mobile TI PAGI3 (IF23P1903), NIM 2401020088, Moch. Gilang Romadhon.
**Aplikasi:** Bagi Hasil Petani Penggarap.

## Masalah
Pemilik sawah dan penggarap sering menghitung bagi hasil secara manual: biaya bibit, pupuk, dan obat tercecer, hasil panen dijual bertahap, lalu pembagian nandu/nelon dihitung di kertas. Rawan salah dan rawan sengketa.

## Target pengguna
Satu pencatat (pemilik lahan, penggarap, atau ketua kelompok tani) yang mencatat semua data di satu HP Android. Tidak perlu login.

## Fitur inti (fitur wajib UAS)
1. Data pemilik lahan, penggarap, dan lahan (luas).
2. Musim tanam dan sistem bagi hasil (nandu / nelon).
3. Catat biaya bersama (bibit, pupuk, obat, lain-lain).
4. Catat hasil panen (kg) dan harga jual per kg.
5. Rincian bagi hasil per musim.
6. Bonus: grafik riwayat hasil panen per musim.

## Aturan bisnis
- Nandu: hasil bersih 1/2 pemilik, 1/2 penggarap.
- Nelon: 1/3 pemilik, 2/3 penggarap.
- Hasil kotor = Σ (berat panen × harga per kg).
- Hasil bersih = hasil kotor − Σ biaya bersama.
- Hasil bersih negatif: kerugian dibagi dengan porsi yang sama.

## Keputusan stack (disetujui user)
- Flutter stable + Dart 3, **Riverpod**, **go_router** (dari skill, diizinkan UAS).
- **sqflite lokal** menggantikan Supabase, karena syarat UAS nomor 4: data tersimpan di perangkat dan aplikasi offline.
- Platform: **Android saja** (lingkungan Windows; iOS Simulator tidak tersedia). Tes di AVD `Pixel_8`, APK debug + release.

## Asumsi
- Uang disimpan sebagai `int` rupiah. Porsi pemilik = `bersih × pembilang ~/ penyebut` (dibulatkan ke bawah, menuju nol untuk rugi), porsi penggarap = `bersih − pemilik`, jadi jumlahnya selalu pas.
- "Porsi yang sama" untuk rugi = porsi sistem yang dipakai (nelon rugi Rp1.000.000 → pemilik −333.333, penggarap −666.667).
- Satu musim bisa punya banyak catatan panen (dijual bertahap dengan harga berbeda).
- Biaya bersama langsung dipotong dari hasil kotor; siapa yang menalangi tidak dilacak.
- Musim berstatus *selesai* dikunci (biaya/panen tidak bisa diubah) sampai dibuka lagi.
- Pemilik/lahan/penggarap yang masih dipakai musim tidak bisa dihapus (pesan error jelas).
- Luas lahan disimpan dalam **are** (1 ha = 100 are); dipakai untuk menampilkan produktivitas kg/ha.
- Gaya visual: hijau padi + kuning gabah, bersih, angka besar dan mudah dibaca, bahasa Indonesia.
