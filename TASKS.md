# TASKS.md — Rencana Pengerjaan

Kerjakan berurutan. Centang bila selesai.

## Fase 0 — Setup
- [x] Buat proyek Flutter (target: android, ios, web) — org `id.qparkir`
- [x] Setup struktur folder sesuai `ARCHITECTURE.md`
- [x] Tambah dependensi (riverpod, go_router, freezed, qr_flutter, mobile_scanner, image_picker, flutter_image_compress, supabase_flutter, material_ui)
- [ ] Hubungkan Supabase (Auth, Postgres, Storage) — *butuh URL + publishable key proyek*
- [x] Tulis migrasi schema awal + RLS + RPC `scan_vehicle` (teruji 11 skenario di Postgres lokal)
- [x] Tema dasar + layout responsif (mobile/desktop)
- [x] Izin kamera & galeri (Android manifest, iOS Info.plist)
- [x] `flutter analyze` bersih · `flutter test` lulus · build web & APK debug OK

## Fase 1 — Autentikasi
- [ ] Layar login & daftar
- [ ] Penyimpanan role pengguna
- [ ] Route guard berdasarkan role

## Fase 2 — Registrasi Kendaraan
- [ ] Form: no polisi, nama STNK, nomor rangka
- [ ] Validator + normalisasi no polisi
- [ ] Cek keunikan no polisi & nomor rangka (constraint UNIQUE + handle error 23505)
- [ ] Daftar motor milik pengguna

## Fase 3 — Barang Bawaan (opsional)
- [ ] Pilih foto dari kamera/galeri (maks 5)
- [ ] Kompres & upload ke Supabase Storage (bucket privat + signed URL)
- [ ] Tampilkan/hapus foto di detail motor

## Fase 4 — QR Code
- [ ] Generate `qrToken` acak saat motor terdaftar
- [ ] Tampilkan QR + simpan sebagai gambar
- [ ] Nonaktifkan / buat ulang QR

## Fase 5 — Scan Masuk/Keluar
- [ ] Layar scan (petugas)
- [ ] Logika masuk/keluar dengan RPC `scan_vehicle` (atomik, `for update`)
- [ ] Hasil validasi: diizinkan / ditolak / double entry
- [ ] Tampilkan ringkasan motor + foto barang
- [ ] Fallback web: input manual no polisi

## Fase 6 — Riwayat & Admin
- [ ] Riwayat parkir pengguna
- [ ] Panel admin web: daftar motor, pencarian, log, nonaktifkan QR
- [ ] Panel admin web: catatan & rekap pendapatan flat Rp 2.000 per motor selesai parkir (`admin_revenue_summary`, `admin_revenue_records`)
- [ ] Ekspor CSV (termasuk kolom `fee_idr`)

## Fase 7 — Keamanan & Rilis
- [ ] Supabase RLS (tabel) & Storage policy per role
- [x] Migrasi schema via Supabase CLI (`supabase/migrations/20261129000001_init_schema.sql`)
- [x] Skrip uji schema (`supabase/tests/test_schema.sql`) — 11 skenario lolos
- [ ] Unit + widget test
- [ ] `flutter analyze` bersih
- [ ] Build & deploy web, build APK
