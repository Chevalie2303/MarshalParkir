# QParkir 🅿️

**Sistem Parkir Motor Berbasis QR** — Flutter (Android · iOS · Web) + Supabase.

> Status: **MVP lengkap & terhubung ke Supabase live** · Web live: https://chevalie2303.github.io/MarshalParkir/

---

## 📚 Baca dulu

| Dokumen | Isi |
|---|---|
| [`PRD.md`](PRD.md) | Kebutuhan produk, peran, alur, kriteria MVP |
| [`ARCHITECTURE.md`](ARCHITECTURE.md) | Struktur folder, model data Postgres, alur scan, RLS |
| [`AGENT.md`](AGENT.md) | Aturan kode & domain untuk AI coding agent |
| [`TASKS.md`](TASKS.md) | Rencana pengerjaan per fase |
| [`TEAM.md`](TEAM.md) | Pembagian tugas (Iqbal, Ade, Zakia, Dhani) |

---

## 🧱 Tech Stack

| Layer | Teknologi |
|---|---|
| Framework | Flutter 3.50 · Dart 3.14 · null safety |
| UI | `material_ui` (Material Design resmi) |
| State | Riverpod |
| Routing | go_router |
| Model | freezed + json_serializable |
| Backend | **Supabase** — Postgres · Auth · Storage · RLS |
| QR | `qr_flutter` (buat) · `mobile_scanner` (scan) |
| Foto | `image_picker` + `flutter_image_compress` |

---

## 🚀 Cara Menjalankan

### 1. Prasyarat
- Flutter 3.50+ (`flutter --version`)
- Akun & proyek Supabase (gratis)

### 2. Ambil dependensi
```bash
flutter pub get
```

### 3. Siapkan kredensial Supabase

Ambil dari dashboard Supabase → **Project Settings → API**:
- `Project URL` → `SUPABASE_URL`
- `publishable key` (dulu bernama *anon key*) → `SUPABASE_PUBLISHABLE_KEY`

Kredensial **tidak** dibaca dari file `.env` saat runtime. Berikan lewat
`--dart-define`:

```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxx
```

> 💡 Supaya tidak mengetik panjang terus, simpan di file `run_dev.sh` (jangan di-commit).
> Contoh isi file `config.json` untuk VS Code launch:
> ```json
> { "flutterMode": "debug",
>   "args": ["--dart-define=SUPABASE_URL=...", "--dart-define=SUPABASE_PUBLISHABLE_KEY=..."] }
> ```

### 4. Jalankan
```bash
flutter run -d chrome     # web
flutter run               # emulator/perangkat
```

---

## 🗂 Struktur Folder

```
lib/
├─ main.dart
├─ app/            # app.dart, router.dart
├─ core/           # config, constants, errors, theme, utils, widgets
└─ features/       # feature-first: data / domain / presentation
   ├─ auth/        ├─ vehicle/     ├─ belongings/   ├─ qr/
   ├─ scan/        ├─ history/     └─ admin/
supabase/
└─ migrations/     # schema SQL (Supabase CLI)
test/
```

Penjelasan lengkap ada di [`ARCHITECTURE.md`](ARCHITECTURE.md).

---

## ✅ Perintah Harian

```bash
flutter pub get                  # ambil dependensi
flutter run -d chrome            # jalankan di web
flutter analyze                  # cek kualitas kode (harus bersih)
flutter test                     # jalankan test
dart run build_runner build --delete-conflicting-outputs   # generate freezed/json
supabase migration new <nama>    # buat migrasi baru
supabase db push                 # terapkan schema ke Supabase
```

---

## 📋 Status Fase 0

- [x] Proyek Flutter dibuat (android, ios, web) — org `id.qparkir`
- [x] Struktur folder feature-first
- [x] Dependensi terpasang (riverpod, go_router, freezed, qr_flutter, mobile_scanner, image_picker, flutter_image_compress, supabase_flutter, material_ui)
- [x] `flutter analyze` bersih · `flutter test` 86 lulus · 32/32 uji E2E live Supabase lulus
- [x] Build web & APK debug berhasil
- [x] Tema dasar + helper layout responsif
- [x] Normalisasi/validator no polisi & nomor rangka
- [x] Klien Supabase + konfigurasi `--dart-define`
- [x] `.gitignore`, `.env.example`, `analysis_options.yaml`
- [x] **Migrasi schema database** — tabel, RLS, RPC `scan_vehicle` (`supabase/migrations/`)
- [x] Skrip uji schema — 11 skenario, lolos di Postgres 16 lokal
- [x] ⭐ **TERSAMBUNG ke proyek Supabase** — 4 tabel, Auth, RPC aktif & terverifikasi
- [x] Bucket Storage `belongings` aktif & privat (policy terverifikasi)
- [x] Fitur inti Fase 1–6 selesai · **Berikutnya:** rebuild APK Android final & usability test

---

## ✅ Status Koneksi Supabase

Proyek: `https://smipoduocjjfyetyprdl.supabase.co`

| Pemeriksaan | Status |
|---|---|
| Auth (GoTrue) hidup | ✅ |
| Tabel `users` | ✅ terpasang & RLS aktif |
| Tabel `vehicles` | ✅ terpasang & RLS aktif |
| Tabel `belonging_photos` | ✅ terpasang & RLS aktif |
| Tabel `parking_logs` | ✅ terpasang & RLS aktif |
| RPC `scan_vehicle` | ✅ menolak anon (HTTP 401) & non-petugas (`forbidden`) |
| RPC `scan_by_plate` | ✅ menolak anon (HTTP 401) & plat tidak ditemukan (`not_found`) |
| RPC `admin_revenue_summary` & `admin_revenue_records` | ✅ khusus `admin` (anon 401, user/officer 403) |
| Bucket Storage `belongings` | ✅ aktif & privat (maks 2 MB, signed URL terverifikasi) |

Cek ulang kapan saja:

```bash
set -a && source .env && set +a
dart run tool/verify_supabase.dart
```

### ⏳ Buat bucket Storage (sekali saja)

**Cara termudah:** Supabase Dashboard → **Storage** → **New bucket**
- Name: `belongings`
- Public: **OFF** (wajib privat)
- File size limit: `2 MB`
- Allowed MIME types: `image/jpeg, image/png, image/webp`

Lalu jalankan `supabase/migrations/20261129000002_storage_bucket.sql` di SQL Editor
untuk memasang policy aksesnya.

### 🚀 Menjalankan aplikasi

```bash
./scripts/run_dev.sh            # otomatis
./scripts/run_dev.sh chrome     # paksa web
```

Skrip membacakan `.env` dan meneruskannya lewat `--dart-define`.

---

## 🗄 Menerapkan Schema ke Supabase

### Cara A — SQL Editor (paling cepat)

1. Buka proyek Supabase → **SQL Editor**
2. Buka file `supabase/migrations/20261129000001_init_schema.sql`
3. Tempel seluruh isinya → **Run**
4. (Opsional) Jalankan `supabase/tests/test_schema.sql` untuk memverifikasi

### Cara B — Supabase CLI

```bash
brew install supabase/tap/supabase
supabase link --project-ref <project-ref>
supabase db push
```

### Setelah migrasi: jadikan dirimu admin

1. Daftar akun lewat aplikasi (atau **Authentication → Users → Add user**)
2. Jalankan di SQL Editor:

```sql
update public.users set role = 'admin' where email = 'emailmu@contoh.com';
```

3. Untuk petugas: daftarkan akun, lalu set `role = 'officer'`

> ⚠️ Trigger `guard_user_role` mencegah pengguna menaikkan role sendiri.
> Perubahan role hanya bisa lewat SQL Editor (tanpa sesi) atau oleh admin.

### Yang dibuat migrasi

| Objek | Isi |
|---|---|
| Tabel | `users`, `vehicles`, `belonging_photos`, `parking_logs` |
| Constraint | `UNIQUE` plat, nomor rangka, QR token · CHECK role & tipe log |
| Trigger | Profil otomatis, normalisasi plat/rangka, batas 5 foto, proteksi role |
| Fungsi | `scan_vehicle`, `scan_by_plate`, `regenerate_qr_token`, `current_user_role`, `admin_revenue_summary`, `admin_revenue_records` |
| RLS | Policy per peran untuk semua tabel |
| Storage | Bucket privat `belongings` (maks 2 MB, jpg/png/webp) + policy |

---

## ⚠️ Catatan Teknis

- Folder `assets/images/`, `assets/icons/`, `assets/fonts/` sudah terdaftar di
  `pubspec.yaml` tetapi masih kosong. Tambahkan aset di sana.
- `material_ui` dipakai karena Material Design sudah dipisah dari SDK sejak
  Flutter 3.50. Gunakan `import 'package:material_ui/material_ui.dart';`
- Warning build Android: `flutter_image_compress_common` masih memakai Kotlin
  Gradle Plugin lama. Aman untuk sekarang, pantau changelog plugin.
- Kamera di web butuh **HTTPS** (atau `localhost`) dan izin pengguna.
  Wajib ada fallback input manual no polisi.
