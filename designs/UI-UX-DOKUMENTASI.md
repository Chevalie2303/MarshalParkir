# Dokumentasi UI/UX — QParkir

> Sumber desain & prototipe: [`designs/qparkir-app.figcraft`](qparkir-app.figcraft)  
> Total: **3 halaman utama** (`Token`, `Aplikasi Mobile`, `Panel Admin Web`) · **39 layar & overlay** · **3 flow prototipe** · **218 interaksi animasi** · Skor audit WCAG AA **100/100**.

Dokumen ini merangkum **fungsi tiap layar dan overlay** di QParkir secara singkat agar mudah dipahami oleh tim desain, developer Flutter, maupun saat presentasi.

---

## 0. Fondasi Visual (Halaman `Token`)

| Board | Fungsi Utama | Ringkasan Isi |
|---|---|---|
| **Palet Warna** | Menjaga konsistensi warna & kontras aksesibel (WCAG AA) | 12 token semantik: Primary (`#1D4ED8`), Success (`#15803D`), Danger (`#B91C1C`), Warning (`#B45309`), dan skala Netral (`#0F172A`–`#FFFFFF`). |
| **Tipografi** | Mengatur hierarki baca di mobile dan desktop | Font **Inter** mulai `Display` (32px) hingga `Caption` (12px), grid spasi kelipatan 4px, dan radius 8–999px. |
| **Komponen & Status** | Standar elemen *reusable* untuk dipetakan ke widget Flutter | Varian tombol (*Default/Hover/Disabled*), input field, 5 *status badge*, dan kartu motor. |

---

## 1. Aplikasi Mobile — Peran Pengguna (`390×844`)

Pratinjau seluruh layar mobile: [`exports/00-semua-layar-mobile.png`](exports/00-semua-layar-mobile.png)

### A. Autentikasi
| Layar / Overlay | Fungsi Utama | Elemen & Interaksi Kunci |
|---|---|---|
| **`Pengguna/Login`** | Halaman masuk pemilik motor | Hero gradien *brand*, pemilih peran (*Pemilik Motor* / *Petugas Gerbang*), form email & sandi, tautan *Lupa kata sandi?*, tombol **Masuk Sekarang** → Beranda, dan **Daftar Motor**. |
| **`Pengguna/Login - Petugas`** | Varian layar login saat peran *Petugas Gerbang* dipilih | Otomatis menyesuaikan konteks petugas (*Shift Pagi · Gerbang Utama*) dan tombol **Buka Scanner Gerbang** → langsung ke layar Scan QR. |
| **`Overlay/Reset Sandi`** | Sheet pemulihan kata sandi | Muncul dari bawah saat klik *Lupa kata sandi?*; mengirim tautan verifikasi ke email terdaftar. |

### B. Beranda & Profil
| Layar / Overlay | Fungsi Utama | Elemen & Interaksi Kunci |
|---|---|---|
| **`Pengguna/Beranda`** | Pusat kendali harian pemilik motor | Kartu kaca status parkir aktif (*1 Motor di Dalam*), 3 pintasan cepat (`+ Daftar`, `Kartu QR`, `Petugas`), daftar **multi-motor** (`B 1234 XYZ` & `B 9876 ABC`), aktivitas terakhir, dan navigasi bawah 4 tab. |
| **`Pengguna/Profil`** | Kelola akun, privasi, & perpindahan peran demo | Info akun terverifikasi, pintasan ke *Mode Petugas Gerbang* dan *Tambah Motor Baru*, menu privasi, toggle notifikasi (`Aktif`), dan tombol keluar akun. |
| **`Pengguna/Profil - Notif Nonaktif`** | State saat notifikasi akses gerbang dimatikan | Menampilkan status pil `Nonaktif` saat toggle notifikasi diketuk (*Smart Animate*). |
| **`Overlay/Info Privasi UU PDP`** | Penjelasan transparan soal perlindungan data | Merangkum aturan QR tanpa PII (token acak 32-byte), foto di bucket privat (*Signed URL*), dan keamanan RLS Postgres. |

### C. Registrasi Kendaraan
| Layar / Overlay | Fungsi Utama | Elemen & Interaksi Kunci |
|---|---|---|
| **`Pengguna/Registrasi Motor`** | Form pendaftaran motor baru (Langkah 1/3) | **Pratinjau plat ternormalisasi** otomatis huruf besar, input Nomor Polisi unik, Nama STNK, Nomor Rangka 17 karakter, serta area unggah **0–5 foto barang bawaan opsional**. |
| **`Pengguna/Registrasi - Foto Terunggah`** | State registrasi setelah foto barang ditambahkan (Langkah 2/3) | Progress bar naik ke 2/3, lencana berubah `Terunggah · 2/5`, dan menampilkan pil foto terkompresi (`Helm Fullface · 420 KB`, `Jaket · 380 KB`). |
| **`Overlay/Registrasi Berhasil`** | Modal konfirmasi pendaftaran selesai | Memberi umpan balik sukses bahwa plat tervalidasi unik dan QR aktif siap dipakai, dengan tombol langsung **Lihat Kartu QR Sekarang**. |

### D. Kartu Akses QR & Detail Motor
| Layar / Overlay | Fungsi Utama | Elemen & Interaksi Kunci |
|---|---|---|
| **`Pengguna/Detail Motor`** | Menampilkan kartu QR & data resmi motor utama (`B 1234 XYZ`) | Matriks QR 21×21 berbasis token acak (`QP-7F2A-91C3`), status *Sedang Parkir*, detail STNK/rangka/barang bawaan, tombol **Simpan QR**, **Riwayat Parkir**, dan **Buat ulang token baru**. |
| **`Pengguna/Detail Motor - NMAX`** | Kartu QR untuk motor kedua (`B 9876 ABC`) | Menunjukkan dukungan **multi-motor** per akun dengan token unik berbeda (`QP-3C8B-40E9`) dan status *Di Luar Area*. |
| **`Pengguna/Detail Motor - Token Baru`** | State setelah token QR berhasil diperbarui | Menampilkan token baru (`QP-9A4E-22F8`), pola QR baru, dan bingkai hijau penanda token lama sudah tidak berlaku. |
| **`Overlay/QR Tersimpan`** | Sheet konfirmasi simpan gambar QR | Muncul saat klik **Simpan QR**; memastikan gambar QR tersimpan ke galeri perangkat. |
| **`Overlay/Buat Ulang Token`** | Modal konfirmasi keamanan ganti token | Meminta persetujuan sebelum menonaktifkan token lama bila stiker QR hilang atau bocor. |

### E. Riwayat Parkir
| Layar / Overlay | Fungsi Utama | Elemen & Interaksi Kunci |
|---|---|---|
| **`Pengguna/Riwayat`** | Daftar lengkap seluruh aktivitas parkir (*Semua*) | Ringkasan *14 Sesi Bulan Ini* & rata-rata durasi, 4 pil filter aktif, serta log masuk/keluar/ditolak dikelompokkan per tanggal. |
| **`Pengguna/Riwayat - Masuk`** | Filter khusus riwayat masuk | Hanya menampilkan catatan *Masuk* beserta jam dan gerbang. |
| **`Pengguna/Riwayat - Keluar`** | Filter khusus riwayat keluar | Hanya menampilkan catatan *Keluar* beserta total durasi parkir. |
| **`Pengguna/Riwayat - Ditolak`** | Filter khusus percobaan akses ditolak | Menampilkan log *Ditolak* disertai kotak informasi keamanan otomatis. |

---

## 2. Aplikasi Mobile — Peran Petugas Gerbang (`390×844`)

| Layar / Overlay | Fungsi Utama | Elemen & Interaksi Kunci |
|---|---|---|
| **`Petugas/Scan QR`** | Layar kamera pemindai QR di gerbang | Tampilan gelap kontras tinggi, lencana `LIVE · Gerbang Utama`, bingkai bidik neon + *laser beam*, tombol **Flash**, 3 tombol simulasi hasil, kartu shift petugas (*Rizky Pratama*), dan tombol **Input Kode / Plat Manual**. |
| **`Petugas/Scan QR - Flash Aktif`** | State kamera saat lampu kilat dinyalakan | Ikon flash berubah kuning terang dan viewfinder menyala hangat untuk kondisi gerbang gelap/malam. |
| **`Petugas/Input Manual`** *(Overlay)* | Sheet cadangan input plat/kode manual | Fallback wajib untuk web/kamera bermasalah (`RPC scan_by_plate`); menyediakan tombol uji valid maupun uji ditolak. |
| **`Petugas/Hasil - Diizinkan`** | Umpan balik validasi sukses (Hijau) | Hero hijau + centang konsentris, plat `B 1234 XYZ`, nama STNK, waktu masuk, info foto barang (*Helm Fullface*), dan tombol **Scan Berikutnya**. |
| **`Petugas/Hasil - Ditolak`** | Umpan balik QR asing / nonaktif (Merah) | Hero merah + tanda silang, menampilkan token tak dikenal (`QP-XXXX-9910`) tanpa data palsu, peringatan cegah masuk, tombol **Tutup** dan **Laporkan**. |
| **`Petugas/Hasil - Sudah di dalam`** | Proteksi anti *double-entry* (Oranye) | Hero oranye saat motor masih tercatat di dalam area; menampilkan jam masuk & durasi berjalan, tombol **Kembali** atau **Scan Keluar**. |
| **`Overlay/Laporan Terkirim`** | Modal konfirmasi pelaporan insiden | Muncul saat petugas menekan **Laporkan** di layar Ditolak; mencatat insiden ke Dashboard Admin. |

---

## 3. Panel Admin Web (`1440×1024`)

Pratinjau seluruh layar admin: [`exports/00-semua-layar-admin.png`](exports/00-semua-layar-admin.png)

> Seluruh 10 halaman penuh menggunakan *sidebar* gelap konsisten dengan 7 menu utama yang saling terhubung (*Dashboard, Data Motor, Pengguna, Petugas, Riwayat Log, Pendapatan, Laporan CSV*) serta tombol cepat **Unduh CSV Hari Ini**.

| Layar / Overlay | Fungsi Utama | Elemen & Interaksi Kunci |
|---|---|---|
| **`Admin/Dashboard`** | Ringkasan operasional & pendapatan *real-time* | 4 kartu KPI (*Total Motor 128*, *Sedang Parkir 82*, ***Pendapatan Hari Ini Rp 168.000***, *Akses Ditolak 7*), grafik batang arus 7 hari (puncak Jumat 142), distribusi kapasitas slot (tersisa 64/192), dan tabel aktivitas terbaru beserta kolom `TARIF KELUAR`. |
| **`Admin/Data Motor`** | Direktori & kontrol seluruh kendaraan terdaftar | Filter *Semua Motor (128)* / *QR Nonaktif (3)*, tabel plat/STNK/rangka/posisi/status QR, dan tombol **Lihat Detail** di tiap baris. |
| **`Admin/Data Motor - QR Nonaktif`** | Daftar motor yang QR-nya dicabut/diblokir | Menampilkan kendaraan nonaktif disertai penjelasan bahwa akses otomatis ditolak `scan_vehicle` di semua gerbang. |
| **`Admin/Pengguna`** | Manajemen akun pemilik kendaraan | Tabel 94 akun *user* terdaftar lengkap dengan kontak, jumlah motor per akun, status verifikasi, dan tanggal daftar. |
| **`Admin/Petugas`** | Manajemen akun petugas gerbang (*officer*) | Daftar petugas, jadwal shift, penugasan gerbang, total scan hari ini, status aktif, dan tombol **+ Tambah Petugas**. |
| **`Admin/Riwayat Log`** | Audit log seluruh keluar-masuk gerbang | Filter *Semua Log* / *Akses Ditolak*, menampilkan waktu, plat, STNK, jenis (`Masuk`/`Keluar`), gerbang & petugas, status, dan tarif keluar (`+ Rp 2.000`). |
| **`Admin/Riwayat Log - Ditolak`** | Fokus audit insiden keamanan | Menyaring khusus percobaan akses yang ditolak untuk evaluasi keamanan gerbang. |
| **`Admin/Pendapatan`** *(Khusus Admin)* | Catatan pendapatan tarif tetap **Rp 2.000 / motor selesai** (Hari Ini) | Lencana tarif tetap Rp 2.000, 4 KPI keuangan (*Hari Ini Rp 168.000*, *7 Hari Rp 1.512.000*, *Bulan Ini Rp 4.820.000*, *Tarif Flat Rp 2.000*), tabel setiap motor selesai parkir (`+ Rp 2.000`), dan bar total bawah (`84 × Rp 2.000`). |
| **`Admin/Pendapatan - 7 Hari`** *(Khusus Admin)* | Rekap akumulasi pendapatan harian 7 hari terakhir | Menampilkan rincian jumlah motor selesai per hari (Minggu–Sabtu) dikalikan tarif tetap Rp 2.000 hingga total **Rp 1.512.000**. |
| **`Admin/Laporan CSV`** | Pusat ekspor data operasional & keuangan | Pemilih periode (*Harian*, *7 Hari*, *Bulanan*), pratinjau format CSV dengan kolom `fee_idr`, ringkasan total pendapatan, dan tombol **Unduh Laporan CSV**. |
| **`Admin/Overlay - Detail Motor`** | Modal inspeksi kendaraan & cabut QR | Menampilkan data STNK, nomor rangka, status token aktif, pratinjau foto barang bawaan (*Signed URL*), dan tombol merah **Nonaktifkan QR**. |
| **`Admin/Overlay - Tambah Petugas`** | Modal pendaftaran akun petugas baru | Form nama, email, shift, dan penugasan gerbang dengan proteksi peran `guard_user_role`. |
| **`Admin/Overlay - Ekspor CSV`** | Modal konfirmasi ekspor selesai | Menampilkan nama berkas CSV, jumlah sesi selesai, dan total pendapatan yang terekspor. |

---

## 4. Ringkasan Animasi & Alur Prototipe (FigCraft)

| Flow di FigCraft | Halaman & Device | Pola Transisi Modern |
|---|---|---|
| **1. Alur Pengguna (Lengkap)** | `Aplikasi Mobile` · `iPhone 14` | *Dissolve* halus (Login → Beranda), *Smart Animate* (tab bawah, filter Riwayat, toggle foto & notifikasi), *Push Spring* kiri/kanan (Detail QR), *Slide-Up Sheet Spring* (Registrasi & overlay). |
| **2. Alur Petugas (Scan Gerbang)** | `Aplikasi Mobile` · `iPhone 14` | *Smart Animate* (toggle Flash kamera), *Slide-Up Spring* (Scan → Hasil validasi & sheet Input Manual), *Spring Pop* (modal Laporan Terkirim). |
| **3. Panel Admin Web (Lengkap)** | `Panel Admin Web` · `Desktop 1440×1024` | *Smart Animate* cepat antar 7 menu sidebar & pil filter (*Semua/Nonaktif*, *Hari Ini/7 Hari*), serta *Spring Pop* untuk 3 modal Admin. |
