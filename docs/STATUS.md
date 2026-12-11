# STATUS — Bagi Hasil Tani

- Dashboard: http://localhost:4000 (pm2 `builder-bagi_hasil`)
- Platform: Android saja (Windows). AVD: `Pixel_8`. Maestro: `~/.maestro/bin/maestro`.
- Stack: Flutter 3.47.7 + Riverpod + go_router + sqflite (pengganti Supabase, syarat UAS no. 4).

| Tahap | Status |
|---|---|
| intake | done — docs/brief.md |
| design | done — docs/PRD.md, design/screens/*.html (8 layar), design/png |
| build | waiting_approval — app/ (Riverpod + go_router + sqflite), analyze bersih, 16 unit test lulus, tur Maestro lulus (8 screenshot di .builder/artifacts/build/android), APK release dist/bagi_hasil-1.0.0-release.apk (52 MB, debug-signed) |
| promo | pending |
| test | pending |
| fix | pending |

Lanjutkan: baca `.builder/status.json`, lanjut dari tahap pertama yang belum `done`.

## Catatan build
- applicationId: `id.ac.uas.gilang.bagi_hasil_tani`, emulator `emulator-5554` (AVD Pixel_8).
- Maestro: semua `assertVisible` teks memakai regex `(?s).*...*` karena Flutter menggabungkan teks dalam satu node semantik; start debug lambat → `extendedWaitUntil` 60 dtk.
- Aturan bisnis yang diubah saat demo: `app/lib/services/bagi_hasil_calculator.dart` → `BagiHasilConfig.porsiPemilik`.
