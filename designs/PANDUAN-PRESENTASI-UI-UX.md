# Panduan Presentasi UI/UX — QParkir (Gambaran Utama)

> File prototipe: [`designs/qparkir-app.figcraft`](qparkir-app.figcraft)  
> Versi PDF siap cetak / baca di HP: [`designs/PANDUAN-PRESENTASI-UI-UX.pdf`](PANDUAN-PRESENTASI-UI-UX.pdf)  
> Fokus dokumen ini: **gambaran keseluruhan dan tampilan utama** dari UI/UX QParkir yang sudah jadi — simpel, santai, pakai bahasa mahasiswa, tanpa ribet jelasin elemen kecil satu per satu.

---

## 1. Gambaran Keseluruhan & Persiapan Singkat

### Pakai Apa Aja & Konsep Umumnya
- **Desain & prototipe:** Dibuat dan dirangkai langsung di **FigCraft** (`designs/qparkir-app.figcraft`) supaya alurnya bisa dicoba klik secara interaktif sebelum lanjut ke kode.
- **Rencana implementasi:** Tampilan ini nantinya jadi acuan untuk membangun aplikasi **Flutter** (bisa jalan di HP & Web) dengan database **Supabase**.
- **Konsep tampilan:** Dibuat bersih, simpel, dan nggak ramai supaya gampang dipahami sekali lihat. Identitas utamanya pakai warna biru, ditambah warna status yang langsung kebaca — **hijau** (aman/diizinkan), **oranye** (peringatan), dan **merah** (ditolak).
- **Dibagi jadi 3 sudut pandang utama:** **Pengguna** (pemilik motor), **Petugas Gerbang**, dan **Admin Web**.

### Urutan Simpel Buka di FigCraft
1. Buka **`designs/qparkir-app.figcraft`** di **FigCraft.app**.
2. Masuk ke halaman **`Aplikasi Mobile`** → tekan **`Option + Cmd + Enter`** untuk demo tampilan **Pengguna**, lalu lanjut ke tampilan **Petugas**.
3. Tutup preview mobile → pindah ke halaman **`Panel Admin Web`** → tekan **`Option + Cmd + Enter`** untuk demo tampilan **Admin**.

### Script Pembukaan (~30 Detik)
> "Selamat pagi/siang Pak/Bu dan teman-teman semuanya. Hari ini kami mau nunjukin hasil desain dan prototipe **UI/UX QParkir** yang sudah kami bikin di **FigCraft**.
>
> Intinya, QParkir ini aplikasi parkir motor pakai QR Code buat gantiin karcis kertas yang sering hilang, bikin antre, rawan barang ketuker, dan rekap uangnya masih manual. Di sini tampilannya sudah lengkap buat **tiga peran**: **Pengguna** yang punya motor, **Petugas** yang jaga di gerbang, dan **Admin** yang mantau lewat web. Langsung kita lihat tampilan utamanya satu per satu ya."

---

## 2. Tampilan Utama 1 — Aplikasi Pengguna (Pemilik Motor)

Tampilan HP buat pemilik motor dibuat simpel dan akrab dipakai sehari-hari. Secara garis besar ada **5 tampilan utama**:

### 1. Login
> "Pertama, ini tampilan **Login**. Di satu halaman masuk ini sudah mencakup dua peran sekaligus, yaitu pemilik motor dan petugas gerbang — jadi nggak perlu bikin aplikasi terpisah."

### 2. Beranda
> "Begitu masuk, pengguna langsung ketemu tampilan **Beranda**. Dari sini langsung kelihatan motor kita lagi parkir di dalam area atau di luar. Satu akun juga bisa daftarin lebih dari satu motor, contohnya di sini ada Vario sama NMAX."

### 3. Daftar Motor
> "Kalau mau daftarin motor baru, tinggal masuk ke tampilan **Daftar Motor**. Isinya data dasar kayak plat nomor, nama di STNK, dan nomor rangka. Pengguna juga bisa sekalian lampirin foto barang bawaan kayak helm atau jaket — tapi sifatnya opsional, jadi kalau lagi buru-buru nggak upload pun tetap bisa lanjut."

### 4. Kartu QR
> "Nah, ini tampilan paling pentingnya: **Kartu QR** yang nanti ditunjukin ke petugas di gerbang. QR-nya aman karena isinya bukan data pribadi langsung, tapi kode acak. Kalau suatu saat QR-nya hilang atau difoto orang lain, pengguna bisa langsung bikin kode baru biar yang lama nggak bisa dipakai lagi."

### 5. Riwayat & Profil
> "Terakhir di sisi pengguna ada tampilan **Riwayat & Profil**. Di sini pemilik motor bisa ngecek catatan kapan aja motornya masuk atau keluar, sekaligus ngatur informasi akun dan privasinya."

---

## 3. Tampilan Utama 2 — Aplikasi Petugas Gerbang

Tampilan buat petugas dirancang supaya cepat dipakai di lapangan waktu antrean ramai. Ada **2 tampilan utama**:

### 1. Layar Scan QR
> "Sekarang kita pindah ke sisi **Petugas Gerbang**. Tampilan kameranya sengaja dibikin gelap (*dark mode*) biar mata petugas nggak silau pas jaga siang maupun malam, dan fokusnya langsung ke area scan biar cepat. Kalau sewaktu-waktu stiker QR rusak atau kamera bermasalah, sudah ada pilihan buat ketik plat nomor secara manual juga."

### 2. Layar Hasil Scan (3 Kondisi Warna)
> "Begitu QR discan, layarnya langsung berubah warna penuh biar petugas nggak perlu mikir lama waktu antrean ramai:"
> - **Hijau (Diizinkan):** Artinya motor valid dan boleh masuk atau keluar. Langsung muncul data motor beserta foto barang bawaannya (seperti helm atau jaket) buat dicocokin.
> - **Oranye (Sudah di dalam):** Ini peringatan kalau motornya sebenarnya masih tercatat di dalam area, jadi mencegah satu QR dipakai masuk dobel — dan bisa langsung diproses keluar juga.
> - **Merah (Ditolak):** Artinya QR nggak dikenal atau sudah dinonaktifkan. Sistem langsung nahan akses dan ngasih pilihan buat laporin kejadiannya ke admin.

---

## 4. Tampilan Utama 3 — Panel Admin (Web Desktop)

Tampilan desktop khusus pengelola parkiran dengan menu navigasi di sebelah kiri. Ada **4 tampilan utama**:

### 1. Dashboard Utama
> "Di sisi pengelola, ini **Dashboard Utama** versi web. Begitu dibuka langsung kelihatan rangkuman hari ini: total motor terdaftar, berapa motor yang lagi parkir, sisa kapasitas parkiran, grafik arus harian, sampai total pendapatan hari ini."

### 2. Data Motor, Pengguna & Petugas
> "Di bagian pengelolaan ini, admin bisa ngecek semua daftar motor, akun pemilik, sama daftar petugas yang jaga. Kalau ada laporan motor hilang atau QR bermasalah, admin bisa buka detail STNK sama foto barangnya, terus langsung menonaktifkan QR motor itu biar nggak bisa dipakai masuk. Admin juga bisa nambah atau ngatur petugas di sini."

### 3. Pendapatan Parkir *(Khusus Admin)*
> "Ada juga tampilan **Pendapatan Parkir** yang otomatis ngitung tarif flat **Rp 2.000 per motor selesai parkir**, lengkap dengan rekap harian dan 7 hari terakhir. Perlu dicatat, tampilan ini **khusus buat Admin aja** — nggak dimunculkan di aplikasi pengguna maupun petugas."

### 4. Riwayat Log & Laporan CSV
> "Terakhir ada **Riwayat Log & Laporan CSV**. Di sini admin bisa mantau seluruh catatan keluar-masuk dari semua gerbang dan langsung ngunduh laporannya ke format CSV atau Excel buat keperluan pembukuan."

---

## 5. Penutup, Tanya Jawab Singkat & Tips Santai

### Script Penutup (~25 Detik)
> "Jadi kurang lebih seperti itu gambaran keseluruhan tampilan **QParkir** yang sudah jadi di **FigCraft** — mulai dari sisi **Pengguna** buat daftar motor dan pegang QR, **Petugas** buat scan cepat di gerbang, sampai **Admin Web** buat mantau data, keamanan, dan rekap pendapatan. Sekian presentasi dari kami, terima kasih Pak/Bu dan teman-teman. Silakan kalau ada pertanyaan atau masukan!"

### 5 Pertanyaan yang Paling Mungkin Muncul
1. **Kenapa desainnya pakai FigCraft?**  
   > "Karena ringan, *open-source*, dan langsung bisa dirangkai jadi prototipe interaktif buat nunjukin alur lengkap aplikasi sebelum lanjut ke tahap ngoding."
2. **Kalau stiker QR rusak atau kamera petugas error gimana?**  
   > "Di layar scan petugas sudah disiapin opsi input plat manual sebagai cadangan, jadi antrean di gerbang tetap bisa jalan."
3. **Kalau QR difoto orang lain atau hilang gimana?**  
   > "Isi QR-nya kode acak (bukan data pribadi). Pemilik bisa langsung bikin QR baru dari aplikasinya, dan admin juga bisa menonaktifkan QR lama."
4. **Kenapa foto helm/jaket dibuat opsional?**  
   > "Biar nggak ribet kalau pengguna lagi buru-buru daftar motor. Yang nggak bawa barang tambahan tetap bisa langsung dapat QR, yang mau ada bukti ekstra tinggal foto."
5. **Kenapa menu Pendapatan Rp 2.000 cuma ada di Admin?**  
   > "Karena di versi awal ini belum ada pembayaran online — fitur pendapatan murni buat pencatatan internal pengelola, jadi tampilan pengguna dan petugas tetap simpel dan fokus."

### 3 Tips Santai Pas Presentasi
1. **Ceritain ngalir kayak lagi nunjukin aplikasi jadi** — nggak perlu nyebut nama tiap tombol kecil atau warna satu-satu.
2. **Klik pelan-pelan pas demo di FigCraft** — biar perpindahan antar layarnya kelihatan enak sama dosen dan teman sekelas.
3. **Pakai zoom *Fit to Screen* pas buka Panel Admin Web** — supaya tampilan desktop-nya kelihatan utuh dan nggak kepotong di proyektor.
