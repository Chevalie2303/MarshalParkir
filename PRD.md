# PRD — Sistem Parkir Motor Berbasis QR

> Versi: 0.1 (draft) · Tech: Flutter (Android/iOS + Web) · Backend: Supabase

## 1. Ringkasan
Aplikasi parkir motor yang memakai QR Code sebagai akses masuk dan keluar. Pemilik motor mendaftarkan kendaraan terlebih dahulu (dari mana saja), lalu cukup scan QR saat masuk area parkir.

## 2. Tujuan
- Mempercepat proses masuk/keluar parkir tanpa tiket kertas.
- Hanya kendaraan terdaftar yang bisa masuk.
- Verifikasi kepemilikan lewat data STNK (nama, no polisi, no rangka).
- Mencatat barang bawaan (opsional, mis. helm) lewat foto sebagai bukti tambahan.

## 3. Peran Pengguna
| Peran | Deskripsi | Platform utama |
|---|---|---|
| **Pengguna** | Pemilik motor; mendaftar, melihat QR, riwayat parkir | Aplikasi mobile + web |
| **Petugas** | Scan QR di gerbang, cek data & foto barang | Aplikasi mobile (kamera) |
| **Admin** | Kelola data kendaraan, petugas, laporan | Web |

## 4. Alur Utama
1. **Registrasi** — Pengguna login, isi data motor, (opsional) upload foto barang bawaan.
2. **QR dibuat** — Sistem membuat QR unik per motor (status: aktif).
3. **Masuk** — QR di-scan → sistem validasi → catat waktu masuk.
4. **Keluar** — QR di-scan lagi → cocokkan sesi aktif → catat waktu keluar.

## 5. Kebutuhan Fungsional

### F1. Autentikasi
- Daftar/login pengguna (email atau nomor HP).
- Role: pengguna, petugas, admin.

### F2. Registrasi Kendaraan (wajib)
| Field | Aturan |
|---|---|
| Nomor polisi | Wajib, unik, format plat Indonesia, otomatis huruf besar |
| Nama di STNK | Wajib |
| Nomor rangka | Wajib, unik |
- Satu pengguna boleh punya lebih dari satu motor.
- Pendaftaran bisa dilakukan dari aplikasi maupun web, di lokasi mana pun.

### F3. Barang Bawaan (opsional)
- Upload 0–5 foto (kamera atau galeri), mis. helm, tas, jaket.
- Boleh dikosongkan; tidak memblokir registrasi.
- Foto dikompres sebelum upload.

### F4. QR Code
- Satu QR unik per motor, berisi token acak (bukan data pribadi langsung).
- Ditampilkan di aplikasi/web, bisa disimpan sebagai gambar.
- Bisa dinonaktifkan atau dibuat ulang bila hilang/bocor.

### F5. Scan Masuk/Keluar
- Petugas scan QR lewat kamera (aplikasi).
- Hasil validasi: **Diizinkan**, **Ditolak** (QR tidak valid/nonaktif), atau **Sudah di dalam** (double entry).
- Petugas melihat ringkasan: no polisi, nama, foto barang (jika ada).
- Setiap kejadian tercatat: waktu, petugas, jenis (masuk/keluar).

### F6. Riwayat
- Pengguna: riwayat parkir motornya sendiri.
- Admin/petugas: seluruh log, filter tanggal dan no polisi.

### F7. Panel Admin (web)
- CRUD kendaraan dan pengguna, kelola petugas.
- Cari berdasarkan no polisi atau nomor rangka.
- Nonaktifkan QR, lihat foto barang, ekspor laporan (CSV).
- **Catatan Pendapatan Parkir (khusus Admin):** otomatis menghitung tarif tetap **Rp 2.000** setiap kali satu motor tercatat selesai parkir (`scan keluar` / `type = 'out'`), menampilkan rekap harian, 7 hari, bulanan, daftar transaksi selesai parkir, serta menyertakan kolom `fee_idr` di ekspor CSV. Tidak ditampilkan ke pengguna/petugas.

## 6. Kebutuhan Non-Fungsional
- **Keamanan:** data pribadi dienkripsi saat transit; akses berbasis role; foto hanya bisa dilihat petugas/admin/pemilik.
- **Performa:** validasi scan < 2 detik pada koneksi normal.
- **Kompatibilitas:** Android, iOS, dan browser modern.
- **Responsif:** UI web adaptif (mobile/tablet/desktop).
- **Privasi:** patuhi UU PDP; kumpulkan data seminimal mungkin.

## 7. Di Luar Cakupan (v1)
- Pembayaran online / payment gateway & tarif progresif per jam (v1 hanya pencatatan pendapatan flat Rp 2.000 khusus Admin)
- Pembacaan plat otomatis (ANPR)
- Multi-lokasi parkir
- Parkir mobil

## 8. Keputusan Terbuka
- [x] Backend: **Supabase** (Postgres + Auth + Storage + RLS) — dipilih; satu platform gratis, Postgres asli, tanpa backend API terpisah
- [x] Biaya parkir: tarif flat **Rp 2.000 / motor selesai parkir**, dicatat otomatis di backend & khusus untuk rekap keuangan Admin (tanpa payment gateway di v1)
- [x] Verifikasi STNK: **input manual data STNK** (no polisi, nama STNK, nomor rangka) di v1 — tanpa upload foto STNK
- [x] Scan oleh **petugas** di gerbang (dengan fallback input manual no polisi di web); gerbang self-scan di luar cakupan v1
- [x] QR **langsung aktif otomatis** saat kendaraan selesai didaftarkan (tanpa approval manual petugas); pemilik atau admin dapat menonaktifkan/membuat ulang QR kapan saja

## 9. Kriteria Selesai (MVP)
- [x] Pengguna bisa daftar motor dan mendapat QR
- [x] Foto barang bawaan opsional berfungsi
- [x] Petugas bisa scan masuk dan keluar dengan hasil validasi yang benar
- [x] Log keluar-masuk tersimpan dan bisa dilihat admin
- [x] Berjalan di Android (teruji build & emulator; rebuild APK final menyusul) dan web (live di GitHub Pages)
