# TASKS.md — Rencana Pengerjaan

Kerjakan berurutan. Centang bila selesai.

## Fase 0 — Setup
- [x] Buat proyek Flutter (target: android, ios, web) — org `id.qparkir`
- [x] Setup struktur folder sesuai `ARCHITECTURE.md`
- [x] Tambah dependensi (riverpod, go_router, freezed, qr_flutter, mobile_scanner, image_picker, flutter_image_compress, supabase_flutter, material_ui)
- [x] Hubungkan Supabase (Auth, Postgres, Storage) — terhubung ke proyek live `smipoduocjjfyetyprdl`
- [x] Tulis migrasi schema awal + RLS + RPC `scan_vehicle` (teruji 11 skenario di Postgres lokal)
- [x] Tema dasar + layout responsif (mobile/desktop)
- [x] Izin kamera & galeri (Android manifest, iOS Info.plist)
- [x] `flutter analyze` bersih · `flutter test` lulus · build web & APK debug OK

## Fase 1 — Autentikasi
- [x] Layar login & daftar (terhubung ke Supabase Auth)
- [x] Penyimpanan role pengguna (`authSessionProvider`)
- [x] Route guard berdasarkan role (`RoleRouteGuard` + `appRouterProvider`)

## Fase 2 — Registrasi Kendaraan
- [x] Form: no polisi, nama STNK, nomor rangka
- [x] Validator + normalisasi no polisi
- [x] Cek keunikan no polisi & nomor rangka (constraint UNIQUE + handle error 23505)
- [x] Daftar motor milik pengguna (`myVehiclesProvider`)

## Fase 3 — Barang Bawaan (opsional)
- [x] Pilih foto dari kamera/galeri (maks 5)
- [x] Kompres & upload ke Supabase Storage (bucket privat + signed URL)
- [x] Tampilkan/hapus foto di detail motor (repository + signed URL)

## Fase 4 — QR Code
- [x] Generate `qrToken` acak saat motor terdaftar
- [x] Tampilkan QR + simpan sebagai gambar PNG (`QrImageExporter`)
- [x] Nonaktifkan / buat ulang QR (`regenerate_qr_token`)

## Fase 5 — Scan Masuk/Keluar
- [x] Layar scan (petugas — `mobile_scanner`)
- [x] Logika masuk/keluar dengan RPC `scan_vehicle` (atomik, `for update`)
- [x] Hasil validasi: diizinkan / ditolak / double entry
- [x] Tampilkan ringkasan motor + foto barang
- [x] Fallback web: input manual no polisi (`scan_by_plate`)

## Fase 6 — Riwayat & Admin
- [x] Riwayat parkir pengguna (`ParkingHistoryPage`)
- [x] Panel admin web: daftar motor, pencarian, log, nonaktifkan QR
- [x] Panel admin web: catatan & rekap pendapatan flat Rp 2.000 per motor selesai parkir (`admin_revenue_summary`, `admin_revenue_records`)
- [x] Ekspor CSV nyata (termasuk kolom `fee_idr`)

## Fase 7 — Keamanan & Rilis
- [x] Supabase RLS (tabel) & Storage policy per role (terverifikasi `test_rls_and_storage.sql` + 32/32 uji E2E live lulus)
- [x] Migrasi schema via Supabase CLI (`supabase/migrations/20261129000001_init_schema.sql`)
- [x] Skrip uji schema (`supabase/tests/test_schema.sql`) — 11 skenario lolos
- [x] Unit + widget test inti
- [x] `flutter analyze` bersih
- [x] Build & deploy web (GitHub Pages: https://chevalie2303.github.io/MarshalParkir/)
- [ ] Rebuild APK Android final dengan env Supabase live terbaru
