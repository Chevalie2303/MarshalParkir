# Ekspor ke Figma

FigCraft **bukan** Figma, jadi tidak ada tombol "buka di Figma". Yang bisa dilakukan:
mengonversi file `.figcraft` ke format yang diterima Figma, dengan beberapa jalur
bertingkat keandalan.

Semua file di folder ini dibuat ulang dengan:

```bash
./designs/figma/export-untuk-figma.sh
```

## Jalur 1 — `.fig` (paling cepat, belum tentu berhasil)

`qparkir-app.fig` dihasilkan oleh `figcraft-cli convert`. Format `.fig` adalah format
internal Figma, dan konverter ini menulisnya dari pengetahuan publik soal format itu
(eksperimental — dokumentasi resmi menyebut "other apps may not open every file").

**Cara coba:**

Import **tidak ada di dalam editor**. Tombolnya hanya di **file browser**:

1. Buka <https://www.figma.com/files> (halaman daftar file, jangan buka file dulu).
2. Cari tombol **Import** di kanan atas, atau klik panah di samping **Create new ▸**
   lalu pilih **Import file…**
   (di UI lama: tombol **Import file** di kanan atas daftar Drafts).
3. Pilih `designs/figma/qparkir-app.fig`.
4. Alternatif: **drag file `.fig` langsung ke jendela file browser** — ini yang paling
   sering berhasil kalau tombol Import tidak kelihatan.

Kalau Figma menolak ("Can't open file" / "Corrupted"), wajar: format `.fig` belum
sepenuhnya terbuka. Pakai Jalur 2.

Yang ikut: 3 halaman, 10 frame layar, 22 variabel (koleksi `Warna` dan `Spasi & Radius`),
layer teks, gradient, shadow, corner radius.

Yang **tidak** ikut (dicatat oleh konverter): Developer Mode annotation, status
*Ready for dev*, resource, measurement, dan code link. Tidak ada di desain ini, jadi
tidak ada yang hilang.

## Jalur 2 — SVG per layar (paling andal) ✅ disarankan

`svg/*.svg` berisi 10 layar, satu file per frame, **teks tetap sebagai `<text>`** sehingga
masih bisa diedit di Figma (bukan outline path), plus gradient dan clip yang valid.

**Cara pakai (pilih salah satu):**

1. **Drag & drop** — buka file Figma baru, lalu seret semua file dari
   `designs/figma/svg/` ke canvas. Ini cara paling cepat dan tidak butuh menu apa pun.
2. **Place image** — di dalam editor tekan `Shift + Cmd + K` (Place image), pilih
   file SVG. Bisa satu per satu, atau pilih beberapa sekaligus.
3. Ada juga versi zip (`qparkir-layar-svg.zip`) dan versi gabungan semua layar dalam
   satu file (`semua-layar.svg`, 2230×2904) kalau ingin sekali tempatkan.

Tiap SVG masuk sebagai satu frame 390×844 (dashboard 1440×1024).
Pilih frame → klik kanan → **Ungroup** beberapa kali bila ingin mengedit layer di dalamnya.

Catatan:

- Teks akan tampil dengan **Inter** kalau font itu aktif di Figma (Inter tersedia default
  di Figma, jadi aman).
- Auto layout tidak terbawa (SVG tidak menyimpan auto layout) — semuanya jadi posisi absolut.
- Variabel/token tidak terbawa; impor terpisah lewat Jalur 3.
- Efek shadow ikut sebagai `<filter>` atau ter-flatten; gradient ikut.

## Jalur 3 — Token warna & spacing

- `qparkir-tokens.dtcg.json` — format [DTCG](https://tr.designtokens.org/), bisa diimpor
  di Figma lewat plugin **Tokens Studio**. Hasilnya: variabel `Primary/500`,
  `Spasi/md`, `Radius/lg`, dst.
- `qparkir-tokens.dart` — konstanta Dart (`Warna.primary500`, …) untuk `lib/app/theme.dart`.
  Ini yang dipakai langsung oleh kode Flutter, bukan Figma.

## Ringkasan isi

| File | Isi | Untuk |
|---|---|---|
| `qparkir-app.fig` | seluruh dokumen, 620 node | coba import di file browser Figma |
| `svg/01-login.svg` … `svg/10-admin-dashboard.svg` | 1 layar per file, teks editable | drag & drop ke canvas Figma |
| `semua-layar.svg` | 10 layar dalam satu SVG (2230×2904) | sekali tempatkan |
| `qparkir-layar-svg.zip` | 10 SVG di atas dalam satu zip | unduh sekali klik |
| `qparkir-tokens.dtcg.json` | 22 variabel (DTCG) | Tokens Studio di Figma |
| `qparkir-tokens.dart` | 22 variabel sebagai konstanta Dart | tema Flutter |
| `export-untuk-figma.sh` | skrip ekspor ulang | regenerate semua di atas |

## Batasan yang perlu diketahui
- **Auto layout, komponen, dan instance tidak terbawa** ke SVG maupun `.fig` eksperimental.
  Desain ini memang disusun dengan posisi absolut, jadi tampilannya sama.
- **Prototype/interaksi** tidak ada di desain ini, jadi tidak ada yang hilang.
- Kalau nanti FigCraft menambah dukungan `.fig` yang lebih lengkap, cukup jalankan ulang
  skripnya.
- Sumber kebenaran tetap `designs/qparkir-app.figcraft`. Jangan mengedit hasil ekspor di
  Figma lalu menganggapnya sinkron — perubahan desain dilakukan di FigCraft.
