# AGENT.md — Panduan untuk AI Coding Agent

Proyek: **Sistem Parkir Motor Berbasis QR** (Flutter: mobile + web).
Baca `PRD.md` untuk kebutuhan produk dan `ARCHITECTURE.md` untuk struktur teknis sebelum mengerjakan tugas.

## Konteks Singkat
Pemilik motor mendaftarkan kendaraan (no polisi, nama STNK, nomor rangka, + foto barang bawaan opsional). Sistem membuat QR unik. Petugas scan QR untuk mencatat masuk/keluar.

## Tech Stack
- Flutter (stable), Dart 3, null safety
- State management: Riverpod
- Routing: go_router
- Backend: **Supabase** (Postgres · Auth · Storage · RLS) — keputusan final, lihat PRD
- Paket utama: `qr_flutter` (buat QR), `mobile_scanner` (scan), `image_picker`, `flutter_image_compress`, `supabase_flutter`, `freezed` + `json_serializable`

## Struktur Folder
Ikuti `ARCHITECTURE.md` (feature-first). Jangan membuat folder di luar struktur itu tanpa alasan jelas.

## Aturan Kode
1. Satu fitur = satu folder di `lib/features/<nama>/` dengan lapisan `data/`, `domain/`, `presentation/`.
2. UI tidak boleh memanggil Supabase langsung; lewat repository.
3. Gunakan model immutable (freezed). Hindari `dynamic`.
4. Semua teks UI dalam Bahasa Indonesia, dikumpulkan di satu tempat (mudah dilokalisasi).
5. Widget kecil dan reusable; hindari file > 300 baris.
6. Tangani state loading, error, dan empty di setiap layar.
7. UI harus responsif: breakpoint mobile < 600, tablet 600–1024, desktop > 1024.
8. Fitur kamera/scan harus punya fallback di web (izin kamera ditolak/tidak ada kamera).

## Aturan Domain (penting)
- No polisi dinormalisasi: huruf besar, tanpa spasi berlebih. **Unik** di seluruh sistem (Postgres `UNIQUE`).
- Nomor rangka **unik** (Postgres `UNIQUE`).
- QR hanya berisi **token acak**, tidak boleh memuat nama, no polisi, atau data pribadi.
- Foto barang bawaan **opsional**; jangan pernah memblokir registrasi bila kosong.
- Scan masuk saat motor masih berstatus "di dalam" → tolak sebagai *double entry*.
- Scan keluar tanpa sesi aktif → tolak.

## Keamanan
- Jangan commit kunci API (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `service_role_key`), atau file `.env`.
- Terapkan Supabase **RLS (Row Level Security)** pada tabel dan **Storage policy** berbasis role (`user`, `officer`, `admin`).
- Pengguna hanya boleh membaca data motor dan riwayat miliknya sendiri.
- Jangan log data pribadi (nama STNK, nomor rangka) ke konsol.

## Pengujian
- Unit test untuk validasi (no polisi, nomor rangka) dan logika masuk/keluar.
- Widget test untuk form registrasi.
- Jalankan sebelum selesai: `flutter analyze` dan `flutter test`.

## Cara Bekerja
- Kerjakan per tugas di `TASKS.md`, satu per satu, dan centang bila selesai.
- Ubah sekecil mungkin; jangan refactor di luar lingkup tugas.
- Bila ada kebutuhan yang ambigu atau bertentangan dengan PRD, **tanya dulu**, jangan berasumsi.
- Setiap selesai tugas, jelaskan singkat apa yang diubah dan cara mengujinya.

## Desain (FigCraft)
Sumber desain ada di `designs/` (format `.figcraft`), dikelola lewat MCP server `figcraft`.
Baca `designs/README.md` untuk token warna, tipografi, dan konvensi penamaan.
- Jangan mengarang warna/ukuran font: ambil dari token di `designs/` → `lib/app/theme.dart`.
- Komponen desain (tombol, input, badge, kartu) dipetakan ke widget di `lib/core/widgets/`.
- Sebelum implementasi layar, pastikan frame-nya sudah berstatus *Ready for dev*.
- Butuh versi Figma? Jalankan `./designs/figma/export-untuk-figma.sh`, lalu ikuti
  `designs/figma/README.md` (jalur paling andal: drag & drop `designs/figma/svg/*.svg`).

## Perintah Umum
```bash
flutter pub get
flutter run -d chrome          # web
flutter run                    # mobile
flutter analyze
flutter test
dart run build_runner build --delete-conflicting-outputs

# desain (FigCraft)
figcraft-cli info designs/qparkir-app.figcraft
figcraft-cli render designs/qparkir-app.figcraft -o designs/exports/preview.png --scale 2
```
