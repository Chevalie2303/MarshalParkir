# ARCHITECTURE.md

## 1. Gambaran Arsitektur
```
Flutter App (mobile + web)
   ├─ presentation (UI, Riverpod providers)
   ├─ domain (entity, use case, interface repository)
   └─ data (repository impl, data source Supabase)
            │
            ▼
Supabase: Postgres · Auth · Storage · RLS
```

Flutter mengakses Supabase langsung lewat `supabase_flutter` (anon key). Keamanan dijaga oleh **RLS** di database dan **Storage policy**, bukan oleh lapisan backend terpisah.

## 2. Struktur Folder (feature-first)
```
lib/
├─ main.dart
├─ app/
│  ├─ app.dart                 # MaterialApp.router
│  ├─ router.dart              # go_router + guard per role
│  └─ theme.dart
├─ core/
│  ├─ constants/               # teks, breakpoint
│  ├─ utils/                   # normalisasi plat, validator
│  ├─ widgets/                 # widget reusable
│  └─ errors/
├─ features/
│  ├─ auth/                    # login, daftar, role
│  ├─ vehicle/                 # registrasi motor, daftar motor
│  ├─ belongings/              # foto barang bawaan (opsional)
│  ├─ qr/                      # generate & tampil QR
│  ├─ scan/                    # scan masuk/keluar (petugas)
│  ├─ history/                 # riwayat parkir
│  └─ admin/                   # panel admin (web)
└─ l10n/ (opsional)
supabase/
├─ migrations/                 # SQL schema (dipakai Supabase CLI)
└─ seed.sql
test/
```
Tiap fitur: `data/`, `domain/`, `presentation/`.

## 3. Model Data (Postgres)

> 📄 Schema lengkap: [`supabase/migrations/20261129000001_init_schema.sql`](supabase/migrations/20261129000001_init_schema.sql)
> 🧪 Skrip uji: [`supabase/tests/test_schema.sql`](supabase/tests/test_schema.sql) (11 skenario, semua lolos)

### Tabel `users`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | uuid | PK, = `auth.uid()` |
| name | text | |
| email / phone | text | salah satu wajib |
| role | text | `user` \| `officer` \| `admin`, default `user` |
| created_at | timestamptz | default `now()` |

> Profil disimpan di `public.users`, terhubung ke `auth.users` lewat trigger `on auth.user created`.

### Tabel `vehicles`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | uuid | PK, default `gen_random_uuid()` |
| owner_id | uuid | FK → `users.id` |
| plate_number | text | **UNIQUE**, dinormalisasi |
| stnk_name | text | nama di STNK |
| chassis_number | text | **UNIQUE** |
| qr_token | text | **UNIQUE**, token acak (`gen_random_uuid()` / 32 byte) |
| qr_active | boolean | default `true` |
| inside_now | boolean | status sesi aktif, default `false` |
| created_at | timestamptz | default `now()` |

> Keunikan no polisi & nomor rangka dijamin langsung oleh constraint `UNIQUE` — tidak perlu koleksi kunci terpisah. Pelanggaran ditangkap sebagai error `23505` dan ditampilkan ke pengguna sebagai "Nomor polisi sudah terdaftar".

> Normalisasi plat & nomor rangka dilakukan **dua lapis**: di aplikasi (`PlateUtils`/`ChassisUtils`) dan di database (trigger `vehicles_normalize`), agar data yang masuk lewat jalur mana pun tetap konsisten.

### Tabel `belonging_photos`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | uuid | PK |
| vehicle_id | uuid | FK → `vehicles.id`, `ON DELETE CASCADE` |
| storage_path | text | path di bucket Storage |
| created_at | timestamptz | |

> Batas 5 foto per motor ditegakkan lewat trigger `before insert` (count) dan validasi di client.

### Tabel `parking_logs`
| Kolom | Tipe | Catatan |
|---|---|---|
| id | uuid | PK |
| vehicle_id | uuid | FK → `vehicles.id` |
| plate_number | text | salinan untuk laporan |
| type | text | `in` \| `out` (CHECK) |
| fee_idr | integer | default `0`; otomatis `2000` saat `type = 'out'` (khusus rekap Admin) |
| officer_id | uuid | FK → `users.id` |
| created_at | timestamptz | default `now()` |

### Fungsi RPC `scan_vehicle(p_qr_token text)`
Logika masuk/keluar dijalankan **atomik di database** (setara transaksi), bukan di client.

Implementasi lengkap ada di migrasi. Ringkasnya:

```sql
create or replace function public.scan_vehicle(p_qr_token text)
returns jsonb language plpgsql security definer as $$
declare v_vehicle public.vehicles; v_type text; v_log_id uuid;
begin
  -- hanya officer/admin
  if public.current_user_role() not in ('officer','admin') then
    return jsonb_build_object('status','forbidden');
  end if;

  select * into v_vehicle from public.vehicles
   where qr_token = p_qr_token for update;          -- kunci baris

  if not found then
    return jsonb_build_object('status','rejected','reason','not_found');
  end if;
  if not v_vehicle.qr_active then
    return jsonb_build_object('status','rejected','reason','inactive');
  end if;

  v_type := case when v_vehicle.inside_now then 'out' else 'in' end;

  insert into public.parking_logs (vehicle_id, plate_number, type, officer_id)
  values (v_vehicle.id, v_vehicle.plate_number, v_type, auth.uid())
  returning id into v_log_id;

  update public.vehicles set inside_now = (v_type = 'in') where id = v_vehicle.id;

  return jsonb_build_object('status','ok','type',v_type,
                            'plate',v_vehicle.plate_number,
                            'name',v_vehicle.stnk_name,
                            'vehicle_id',v_vehicle.id,
                            'log_id',v_log_id);
end $$;
```

`for update` mengunci baris sehingga dua petugas yang scan bersamaan tidak
menghasilkan *double entry*.

### Fungsi RPC pendukung
| Fungsi | Kegunaan |
|---|---|
| `scan_vehicle(qr_token)` | Scan utama lewat token QR (otomatis catat `fee_idr = 2000` saat `out`) |
| `scan_by_plate(plat)` | Fallback web bila kamera tidak tersedia |
| `regenerate_qr_token(vehicle_id)` | Buat ulang token bila QR bocor/hilang |
| `admin_revenue_summary()` | **Khusus Admin:** ringkasan jumlah selesai parkir & total Rp 2.000 (hari ini, 7 hari, bulan ini) |
| `admin_revenue_records(days, limit)` | **Khusus Admin:** daftar catatan pendapatan per motor selesai parkir |
| `current_user_role()` | Helper RLS: role pengguna aktif |

## 4. Storage
```
belongings/{vehicleId}/{timestamp}.jpg
```
Bucket **privat** `belongings`. Kompres ke maks ±1 MB sebelum upload; batas 5 foto per motor. Akses foto lewat **signed URL** (berlaku singkat), bukan URL publik.

## 5. Alur Scan
```
Petugas scan QR
   → ambil qrToken
   → panggil RPC scan_vehicle(qrToken)
   → tidak ada / qrActive=false  → TOLAK
   → insideNow=false             → catat 'in'  + set insideNow=true
   → insideNow=true              → catat 'out' + set insideNow=false
```
Update status + tulis log terjadi dalam satu fungsi database (atomik).

## 6. Hak Akses (ringkas) — ditegakkan via RLS
| Aksi | user | officer | admin |
|---|---|---|---|
| Daftar/lihat motor sendiri | ✅ | ✅ | ✅ |
| Lihat semua motor | ❌ | ✅ (baca) | ✅ |
| Scan masuk/keluar | ❌ | ✅ | ✅ |
| Nonaktifkan QR / kelola user | ❌ | ❌ | ✅ |
| Lihat log semua | ❌ | ✅ | ✅ |

Policy `users`:
```sql
-- users: baca profil sendiri; admin baca semua
create policy users_select on users for select
  using (id = auth.uid() or (select role from users where id = auth.uid()) = 'admin');

-- vehicles: pemilik lihat miliknya; officer/admin lihat semua
create policy vehicles_select on vehicles for select
  using (owner_id = auth.uid()
         or (select role from users where id = auth.uid()) in ('officer','admin'));

create policy vehicles_insert on vehicles for insert
  with check (owner_id = auth.uid());

create policy vehicles_update on vehicles for update
  using (owner_id = auth.uid()
         or (select role from users where id = auth.uid()) = 'admin');

-- parking_logs: hanya officer/admin yang menulis; user hanya membaca milik motornya
create policy logs_select on parking_logs for select
  using ((select role from users where id = auth.uid()) in ('officer','admin')
         or vehicle_id in (select id from vehicles where owner_id = auth.uid()));
```
Policy `storage.objects` (bucket `belongings`): hanya pemilik motor, officer, dan admin yang boleh `select`; hanya pemilik yang boleh `insert`/`delete`.

## 7. Catatan Platform
- **Mobile:** `mobile_scanner` untuk scan; `image_picker` untuk kamera/galeri.
- **Web:** `mobile_scanner` mendukung web (butuh HTTPS + izin kamera); sediakan input manual no polisi sebagai cadangan.
- Layout adaptif: bottom nav di mobile, side rail di desktop.
- Login web & mobile memakai Supabase Auth yang sama; sesi disimpan otomatis (`supabase_flutter`).

## 8. Migrasi & Environment
- Schema dikelola lewat **Supabase CLI**: `supabase migration new <nama>` lalu `supabase db push`.
- Environment: `<project>.supabase.co`, `SUPABASE_ANON_KEY` disimpan di `.env` / `--dart-define` (jangan di-commit).
- `service_role_key` **hanya** untuk script admin lokal, tidak pernah masuk aplikasi Flutter.
