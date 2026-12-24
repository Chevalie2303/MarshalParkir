# designs/ — Desain FigCraft

Folder ini berisi file desain QParkir dalam format **`.figcraft`** dan hasil ekspornya.
Tool: [FigCraft](https://github.com/storytold/figcraft) (open source, MIT/Apache-2.0).

## Isi

```
designs/
├─ qparkir-app.figcraft             # file desain utama (sumber kebenaran)
├─ design-system-qparkir.figcraft   # arsip board token/komponen awal
├─ figma/                           # hasil konversi untuk Figma (lihat figma/README.md)
│  ├─ qparkir-app.fig               # coba File ▸ Import di Figma (eksperimental)
│  ├─ svg/01-login.svg …            # drag & drop ke Figma, teks tetap editable
│  ├─ qparkir-tokens.dtcg.json      # token untuk plugin Tokens Studio
│  └─ export-untuk-figma.sh         # skrip ekspor ulang
└─ exports/
   ├─ 00-semua-layar.png            # semua 10 layar dalam satu gambar
   ├─ 01-login.png … 10-admin-dashboard.png   # preview tiap layar (2x)
   ├─ komponen-2x.png               # tombol, input, badge status, kartu motor
   ├─ palet-2x.png                  # palet warna
   ├─ tipografi-2x.png              # skala tipografi
   └─ design-system.svg             # semua board dalam satu SVG
```

Halaman di dalam file:

| Halaman | Isi |
|---|---|
| **Komponen** | Komponen lepas: `Kartu/Motor` |
| **Token** | Palet warna, tipografi, dan board komponen + status |
| **Aplikasi** | 10 frame layar (lihat tabel di bawah) |

### Layar (halaman `Aplikasi`)

| Frame | Ukuran | Isi |
|---|---|---|
| `Pengguna/Login` | 390×844 | Hero gradient, form email + kata sandi, CTA Masuk |
| `Pengguna/Beranda` | 390×844 | Header gradient, kartu status area, daftar motor, aktivitas, bottom nav |
| `Pengguna/Registrasi Motor` | 390×844 | Progress 3 langkah, nomor polisi, STNK, merek/tipe, foto opsional |
| `Pengguna/Detail Motor` | 390×844 | Kartu QR, info kendaraan, tombol Bagikan & Riwayat |
| `Petugas/Scan QR` | 390×844 | Kamera gelap, bingkai pindai, sheet petugas + input kode manual |
| `Petugas/Hasil - Diizinkan` | 390×844 | Hero hijau, detail validasi, catatan, tombol Selesai |
| `Petugas/Hasil - Ditolak` | 390×844 | Hero merah, detail, tombol Tutup & Laporkan |
| `Petugas/Hasil - Sudah di dalam` | 390×844 | Hero oranye, detail, tombol Selesai |
| `Pengguna/Riwayat` | 390×844 | Filter status, daftar per tanggal, badge status |
| `Admin/Dashboard` | 1440×1024 | Sidebar, topbar, 4 stat card, grafik arus, distribusi status, tabel aktivitas |

Semua layar memakai token yang sama. Breakpoint: mobile `< 600`, tablet `600–1024`, desktop `> 1024`.

## Ekspor ke Figma

FigCraft bukan Figma, jadi file `.figcraft` tidak bisa dibuka langsung. Tiga jalur tersedia
(detail + batasan di [`figma/README.md`](figma/README.md)):

| Jalur | File | Keandalan |
|---|---|---|
| Drag & drop SVG | `figma/svg/*.svg` atau `figma/semua-layar.svg` | **paling andal**, teks tetap editable |
| Import `.fig` | `figma/qparkir-app.fig` | eksperimental — import dari **file browser**, bukan editor |
| Token | `figma/qparkir-tokens.dtcg.json` | impor via plugin Tokens Studio |

Regenerate semuanya dengan `./designs/figma/export-untuk-figma.sh`. Yang tidak terbawa:
auto layout, komponen/instance, dan binding variabel (SVG menyimpan posisi absolut).
Sumber kebenaran tetap `qparkir-app.figcraft` — jangan mengedit hasil ekspor sebagai master.

## Cara membuka dan mengedit

1. Buka **FigCraft.app** (atau unduh dari halaman release FigCraft).
2. `File ▸ Open…` → pilih `designs/qparkir-app.figcraft` (semua layar ada di halaman `Aplikasi`).
3. Edit seperti biasa. Warna, spasi, dan radius tersimpan sebagai **variable** di dua koleksi:
   - `Warna` → Primary, Success, Danger, Warning, Netral
   - `Spasi & Radius` → `Spasi/xs…2xl`, `Radius/sm…pil`

   Ubah nilainya di jendela **Variables**, bukan di tiap layer, supaya seluruh desain ikut berubah.

## Konvensi penamaan layer

FigCraft memakai `/` untuk mengelompokkan komponen di panel **Assets**, dan `Property=Nilai`
untuk varian. Pakai pola ini:

| Jenis | Pola | Contoh |
|---|---|---|
| Komponen | `Kategori/Nama` | `Tombol/Primer`, `Kartu/Motor`, `Badge/Diizinkan` |
| Varian | `Property=Nilai` | `State=Default`, `State=Hover`, `State=Disabled` |
| Frame layar | `<peran>/<layar>` | `Pengguna/Beranda`, `Petugas/Scan` |
| Teks gaya | `Teks/<nama>` | `Teks/Display`, `Teks/Caption` |

Komponen yang berulang (tombol, input, baris daftar, tab bar, ikon) dibuat **sekali** lalu
disalin sebagai *instance*, bukan digandakan.

## Token yang sudah ditetapkan

**Warna** (kontras sudah lolos WCAG AA, skor audit 100)

| Nama | Hex | Dipakai untuk |
|---|---|---|
| `Primary/500` | `#1D4ED8` | tombol utama, tautan |
| `Primary/600` | `#1E40AF` | hover tombol utama |
| `Primary/50` | `#EFF6FF` | latar tombol sekunder |
| `Success/500` | `#15803D` | status **Diizinkan**, **Aktif** |
| `Danger/500` | `#B91C1C` | status **Ditolak** |
| `Warning/500` | `#B45309` | status **Sudah di dalam** |
| `Netral/900` | `#0F172A` | teks utama |
| `Netral/700` | `#334155` | teks sekunder (juga aman untuk latar terang) |
| `Netral/500` | `#64748B` | ikon, placeholder non-kritis |
| `Netral/300` | `#CBD5E1` | garis, batas input |
| `Netral/100` | `#F1F5F9` | latar isian, latar badge netral |
| `Netral/0` | `#FFFFFF` | permukaan kartu |

> Catatan: `Netral/500` (#64748B) **gagal** kontras 4.5:1 di atas latar terang —
> pakai `Netral/700` untuk teks yang harus terbaca. Board token memakai **variable**;
> frame layar memakai hex yang sama dari palet ini (termasuk turunan `#60A5FA`, `#F8FAFC`,
> `#DCFCE7`, `#FEE2E2`, `#FEF3C7`, `#EDE9FE`) supaya mudah disalin ke tema Flutter.

**Tipografi** — keluarga Inter

| Nama | Ukuran / line-height | Berat |
|---|---|---|
| `Display` | 32 / 40 | Bold |
| `Judul` | 24 / 32 | Bold |
| `Subjudul` | 18 / 28 | Semi Bold |
| `Badan` | 16 / 24 | Regular |
| `Kecil` | 14 / 20 | Regular |
| `Caption` | 12 / 16 | Bold |

**Spasi** (grid 4px): `4 · 8 · 16 · 24 · 32 · 48`
**Radius**: `8 · 12 · 16 · 999 (pil)`

**Breakpoint** (sesuai `AGENT.md`): mobile `< 600`, tablet `600–1024`, desktop `> 1024`.

## Status di FigCraft (untuk agent/AI)

`fetch`/MCP sudah dikonfigurasi di `.opencode/opencode.json` sebagai server `figcraft`
(mode headless, akses file dibatasi ke folder `designs/`). Yang bisa dilakukan dari sini:

```bash
# ringkasan file
figcraft-cli info designs/qparkir-app.figcraft

# render seluruh halaman ke PNG
figcraft-cli render designs/qparkir-app.figcraft -o preview.png --scale 2

# ekspor semua frame ke SVG
figcraft-cli export designs/qparkir-app.figcraft -o designs/exports --format svg

# cek kualitas desain (spacing, kontras, tipografi) — juga tersedia sebagai `design.audit` lewat MCP
```

## Menyerahkan desain ke kode Flutter

Lapisan `presentation/` mengambil dari sini:

1. **Warna & teks** → salin ke `lib/app/theme.dart` (`ColorScheme` + `TextTheme`). Jangan pakai hex
   lepas di widget.
2. **Komponen** → tiap komponen FigCraft jadi satu widget di `lib/core/widgets/`
   (`Tombol/Primer` → `AppButton`, `Badge/*` → `StatusBadge`).
3. **Cuplikan kode** → FigCraft bisa menghasilkan kode Flutter: pilih layer →
   `Plugin/Developer Mode` → `inspect.code` dengan `language: "flutter"`. Anggap ini sebagai
   *referensi angka* (ukuran, padding, warna), bukan kode final — tetap tulis ulang mengikuti
   aturan Riverpod dan tema di proyek ini.
4. **Aset** → bila desain memakai ikon/gambar, ekspor ke `assets/icons/` atau `assets/images/`
   (sudah terdaftar di `pubspec.yaml`).
5. **Font kustom** → bila Iqbal memakai font selain Inter, taruh di `assets/fonts/` dan
   daftarkan di `pubspec.yaml` (blok `fonts:` yang saat ini masih dikomentari).

## Alur kerja tim

- Desain di FigCraft → simpan `.figcraft` di `designs/` → commit bersama perubahan kode.
- Sebelum minta implementasi, tandai frame dengan status **Ready for dev**
  (`node.set { devStatus: "readyForDev" }`) dan tambahkan anotasi bila ada perilaku khusus.
- Jalankan audit desain sebelum serah terima:

  | Board | Temuan `high` | Catatan |
  |---|---|---|
  | `Komponen & Status` | 0 | warna, spacing, kontras, radius bersih |
  | `Palet Warna` | 0 | semua swatch ter-bind ke variable |
  | `Aplikasi` (10 layar) | **0** | sudah dibersihkan: kontras teks, clipping, font < 11px, spacing off-grid |

  Sisa temuan `medium` di halaman `Aplikasi` hanya `color.gradient` (gradien hero/brand
  memang bagian dari gaya visual) dan `type.sizes` (15 ukuran font di seluruh 10 layar —
  wajar untuk 10 layar berbeda). Jalankan audit dengan
  `run_command {command:"design.audit", params:{scope:"page", minSeverity:"high"}}`.

  Untuk board spesimen, skor mentah lebih rendah hanya karena angka contoh (ukuran font 11–13 px,
  opacity garis) memang sengaja beragam — bukan cacat komponen. Aturan yang perlu dijaga:
  **nol temuan `high`** dan nol temuan `spacing.off-grid` / `color.contrast`.
