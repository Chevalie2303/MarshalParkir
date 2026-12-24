# TEAM.md — Pembagian Tugas Tim

Tim: **Iqbal, Ade, Zakia, Dhani**
Acuan tugas rinci: `TASKS.md` · Struktur teknis: `ARCHITECTURE.md`

## 1. Ringkasan Peran
| Anggota | Peran | Fokus |
|---|---|---|
| **Iqbal** | UI/UX Lead | Riset alur, wireframe, desain visual, prototype, design system, implementasi UI Flutter |
| **Ade** | Backend & Infrastruktur | Supabase, autentikasi, database, RLS & storage policy, penyimpanan foto |
| **Zakia** | Fitur Kendaraan & QR | Registrasi motor, barang bawaan, pembuatan QR |
| **Dhani** | Fitur Scan, Riwayat & Admin | Scan masuk/keluar, log, panel admin web, testing & rilis |

## 2. Detail Tugas

### Iqbal — UI/UX
**Desain**
- [ ] Alur pengguna (user flow) untuk 3 peran: pengguna, petugas, admin
- [ ] Wireframe semua layar (mobile + web)
- [x] Desain visual high-fidelity (FigCraft — `designs/qparkir-app.figcraft`, 10 layar)
- [x] Design system: warna, tipografi, spacing, komponen (tombol, input, kartu, status)
- [x] Desain state hasil scan (diizinkan/ditolak/sudah di dalam); state loading/error/kosong menyusul di kode
- [ ] Prototype interaktif (alur antar layar) di FigCraft
- [ ] Panduan responsif (mobile < 600, tablet, desktop)

**Implementasi UI (Flutter)**
- [x] `core/theme/app_theme.dart` (`AppColors`, `AppGradients`, `AppTokens`) dan widget reusable di `core/widgets/`
- [x] Layout adaptif: bottom nav (mobile) dan side rail (desktop)
- [x] Layar login/daftar, form registrasi motor, tampilan QR, layar scan, hasil scan, riwayat
- [x] Beranda pengguna (`UserHomeScreen`), Detail Motor/QR bergaya FigCraft, Profil & Privasi UU PDP (`ProfileScreen`, `PrivacyUuPdpSheet`)
- [x] Panel Admin Web lengkap (`AdminShellScreen`: 7 menu — Dashboard, Data Motor, Pengguna, Petugas, Riwayat Log, Pendapatan, Laporan CSV + 3 modal)
- [ ] Uji kegunaan (usability test) ke minimal 3–5 calon pengguna, lalu revisi

**Layar utama yang perlu didesain**
1. Login / daftar
2. Beranda pengguna (daftar motor)
3. Form registrasi motor (+ upload foto opsional)
4. Detail motor + QR
5. Layar scan petugas + hasil validasi
6. Riwayat parkir
7. Dashboard admin (web)

### Ade — Backend & Infrastruktur
- [ ] Buat proyek Flutter + setup struktur folder + dependensi (Fase 0)
- [x] Hubungkan Supabase (Auth, Postgres, Storage) + Supabase CLI & migrasi
- [x] Tulis migrasi schema awal (`supabase/migrations/`) + skrip uji- [ ] Fitur autentikasi dan role (`user`, `officer`, `admin`) + route guard
- [ ] Repository & data source untuk `users`, `vehicles`, `parking_logs`
- [ ] Transaksi keunikan no polisi dan nomor rangka (constraint UNIQUE + mapping error)
- [ ] Supabase RLS (tabel) & Storage policy per role
- [ ] Setup CI sederhana (`flutter analyze` dan `flutter test`)

### Zakia — Kendaraan, Barang Bawaan & QR
- [ ] Form registrasi motor: no polisi, nama STNK, nomor rangka (logika + validator)
- [ ] Normalisasi no polisi
- [ ] Daftar motor milik pengguna, edit/hapus
- [ ] Upload foto barang bawaan (opsional, maks 5): pilih, kompres, upload, hapus
- [ ] Generate `qrToken` acak dan tampilkan QR
- [ ] Simpan QR sebagai gambar; nonaktifkan / buat ulang QR

### Dhani — Scan, Riwayat, Admin & Rilis
- [ ] Layar scan (`mobile_scanner`) + fallback web (input manual no polisi)
- [ ] Logika masuk/keluar dengan RPC `scan_vehicle` + validasi (diizinkan/ditolak/double entry)
- [ ] Tampilan ringkasan motor + foto barang untuk petugas
- [ ] Riwayat parkir pengguna
- [ ] Panel admin web: daftar motor, pencarian, log, nonaktifkan QR, ekspor CSV
- [ ] Unit/widget test inti, build APK, deploy web

## 3. Urutan & Ketergantungan
```
Sprint 1  Ade: setup proyek + Supabase + auth       Iqbal: user flow + wireframe + design system
Sprint 2  Zakia: registrasi motor + QR               Iqbal: desain final + theme + widget reusable
          Ade: repository, rules                     Dhani: scan (logika) dengan UI sementara
Sprint 3  Iqbal: implementasi UI semua layar         Zakia: barang bawaan
          Dhani: riwayat + admin web                 Ade: rules final, perbaikan
Sprint 4  Semua: integrasi, usability test, bug fix, test, rilis
```
- Ade menyelesaikan setup dulu karena semua orang butuh fondasinya.
- Iqbal menyerahkan **design system dan wireframe** lebih awal supaya Zakia dan Dhani tidak membangun UI dua kali.
- Sambil menunggu desain final, Zakia dan Dhani boleh memakai UI sementara (widget standar), lalu Iqbal menggantinya.

## 4. Aturan Kerja Tim
- Satu fitur = satu branch (`feature/<nama>`), merge lewat pull request, minimal 1 reviewer.
- Pembagian review: Iqbal mereview UI, Ade mereview data/keamanan, Zakia dan Dhani saling mereview fitur.
- Jangan mengubah file milik fitur orang lain tanpa koordinasi.
- Sync singkat rutin (mis. 2–3x seminggu) untuk membahas hambatan.
- Keputusan penting dicatat di `PRD.md` bagian Keputusan Terbuka.
