# User Flow & Panduan Responsif — QParkir

> Pelengkap [`designs/UI-UX-DOKUMENTASI.md`](UI-UX-DOKUMENTASI.md) dan [`lib/core/constants/breakpoints.dart`](../lib/core/constants/breakpoints.dart).

## 1. Alur Pengguna (User Flow) — 3 Peran

### A. Pemilik Motor (`role: user`)
```mermaid
flowchart LR
  Login["Login / Daftar"] --> Guard{"RoleRouteGuard"}
  Guard -->|"user"| Home["Beranda (/home)"]
  Home --> Reg["Daftar Motor Baru (+ 0-5 Foto Opsional)"]
  Reg -->|"UNIQUE OK + Upload"| Success["Dialog Berhasil"]
  Success --> QR["Kartu Akses QR (/home/vehicle/:id)"]
  Home --> QR
  QR --> Save["Simpan PNG QR"]
  QR --> Regen["Buat Ulang Token (regenerate_qr_token)"]
  Home --> Hist["Riwayat Parkir"]
  Home --> Prof["Profil & Info Privasi UU PDP"]
```

### B. Petugas Gerbang (`role: officer`)
```mermaid
flowchart LR
  Login["Login Petugas"] --> Guard{"RoleRouteGuard"}
  Guard -->|"officer"| Scan["Scan QR Gerbang (/scan)"]
  Scan -->|"Kamera QR"| RPC["RPC scan_vehicle(p_qr_token)"]
  Scan -->|"Fallback Manual"| Plate["RPC scan_by_plate(p_plate)"]
  RPC --> Result{"Status Validasi"}
  Plate --> Result
  Result -->|"ok (in / out)"| Allowed["Diizinkan (Lihat STNK & Foto Barang)"]
  Result -->|"rejected / forbidden"| Rejected["Ditolak (Laporkan Insiden)"]
  Allowed --> Scan
  Rejected --> Scan
```

### C. Admin (`role: admin`)
```mermaid
flowchart LR
  Login["Login Admin"] --> Guard{"RoleRouteGuard"}
  Guard -->|"admin"| Dash["Dashboard (/admin)"]
  Dash --> Vehicles["Data Motor (Nonaktifkan / Aktifkan QR)"]
  Dash --> Users["Pengguna (Role: user)"]
  Dash --> Officers["Petugas (Promosi Role: officer)"]
  Dash --> Logs["Riwayat Log Audit"]
  Dash --> Revenue["Pendapatan Rp 2.000 (Hari Ini & 7 Hari)"]
  Dash --> CSV["Laporan & Ekspor CSV (fee_idr)"]
```

## 2. Panduan Responsif (Mobile / Tablet / Desktop)

| Breakpoint | Lebar Layar | Navigasi Utama (`AdaptiveScaffold`) | Padding Konten | Grid KPI / Kartu |
|---|---|---|---|---|
| **Mobile** | `< 600 px` | Bottom Nav (≤ 5 menu) atau tombol `Menu` + Drawer (> 5 menu Admin) | `16 px` | 1–2 kolom |
| **Tablet** | `600 – 1024 px` | Side Rail *collapsed* (`80 px`, bisa diperluas ke `248 px`) | `24 px` | 2–3 kolom |
| **Desktop** | `> 1024 px` | Side Rail *expanded* (`248 px`, bisa diperkecil ke `80 px`) | `32 px` | 2–4 kolom |

### Aturan konsistensi responsif
- Seluruh tabel Panel Admin dibungkus `AdminScrollableTable` agar bisa di-scroll horizontal tanpa overflow pada viewport sempit.
- Grafik batang `Arus Kendaraan` menggunakan `FittedBox` pada label angka & hari agar aman di layar `390 px`.
- Kartu QR selalu memakai latar putih konstan (`#FFFFFF`) agar tetap mudah dipindai di mode gelap.
