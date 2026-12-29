-- =============================================================================
-- QParkir — Schema Awal
-- Sistem Parkir Motor Berbasis QR
-- =============================================================================
-- Cara pakai (pilih salah satu):
--
--   A. Supabase Dashboard → SQL Editor → tempel isi file ini → Run
--
--   B. Supabase CLI:
--        supabase link --project-ref <project-ref>
--        supabase db push
--
-- Urutan: ekstensi → tabel → indeks → trigger → fungsi → RLS → storage
-- Semua idempotent (aman dijalankan ulang) kecuali yang ditandai.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 0. Ekstensi
-- -----------------------------------------------------------------------------
create extension if not exists "pgcrypto";      -- gen_random_uuid()


-- =============================================================================
-- 1. TABEL
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1.1 users — profil publik, terhubung ke auth.users
-- -----------------------------------------------------------------------------
create table if not exists public.users (
  id          uuid primary key references auth.users (id) on delete cascade,
  name        text not null default '',
  email       text,
  phone       text,
  role        text not null default 'user'
                check (role in ('user', 'officer', 'admin')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),

  constraint users_contact_present
    check (email is not null or phone is not null)
);

comment on table  public.users is 'Profil pengguna; id sama dengan auth.users.id';
comment on column public.users.role is 'user | officer | admin';


-- -----------------------------------------------------------------------------
-- 1.2 vehicles — motor terdaftar, memegang QR token
-- -----------------------------------------------------------------------------
create table if not exists public.vehicles (
  id              uuid primary key default gen_random_uuid(),
  owner_id        uuid not null references public.users (id) on delete cascade,

  -- Dinormalisasi oleh aplikasi: HURUF BESAR, spasi tunggal (mis. "B 1234 XYZ")
  plate_number    text not null,
  stnk_name       text not null,
  -- Dinormalisasi: huruf besar tanpa pemisah
  chassis_number  text not null,

  -- Token acak untuk QR. Hanya berisi token — tanpa data pribadi.
  qr_token        text not null default encode(gen_random_bytes(32), 'hex'),

  qr_active       boolean not null default true,
  inside_now      boolean not null default false,

  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),

  constraint vehicles_plate_unique   unique (plate_number),
  constraint vehicles_chassis_unique unique (chassis_number),
  constraint vehicles_qr_token_unique unique (qr_token),

  constraint vehicles_plate_not_empty   check (length(btrim(plate_number)) > 0),
  constraint vehicles_stnk_name_present check (length(btrim(stnk_name)) > 0),
  constraint vehicles_chassis_not_empty check (length(btrim(chassis_number)) > 0)
);

comment on table  public.vehicles is 'Kendaraan terdaftar; satu baris = satu QR aktif';
comment on column public.vehicles.qr_token is 'Token acak untuk QR; jangan pernah memuat data pribadi';
comment on column public.vehicles.inside_now is 'true = sedang parkir (sesi aktif)';

create index if not exists vehicles_owner_idx        on public.vehicles (owner_id);
create index if not exists vehicles_plate_idx        on public.vehicles (plate_number);
create index if not exists vehicles_qr_token_idx     on public.vehicles (qr_token);
create index if not exists vehicles_inside_idx       on public.vehicles (inside_now) where inside_now;


-- -----------------------------------------------------------------------------
-- 1.3 belonging_photos — foto barang bawaan (OPSIONAL, maks 5 per motor)
-- -----------------------------------------------------------------------------
create table if not exists public.belonging_photos (
  id            uuid primary key default gen_random_uuid(),
  vehicle_id    uuid not null references public.vehicles (id) on delete cascade,

  -- Path di bucket Storage "belongings", mis. "<vehicle_id>/<uuid>.jpg"
  storage_path  text not null,

  created_at    timestamptz not null default now(),

  constraint belonging_photos_path_unique unique (storage_path),
  constraint belonging_photos_path_not_empty check (length(btrim(storage_path)) > 0)
);

create index if not exists belonging_photos_vehicle_idx
  on public.belonging_photos (vehicle_id);


-- -----------------------------------------------------------------------------
-- 1.4 parking_logs — log masuk/keluar
-- -----------------------------------------------------------------------------
create table if not exists public.parking_logs (
  id            uuid primary key default gen_random_uuid(),
  vehicle_id    uuid not null references public.vehicles (id) on delete cascade,

  -- Salinan untuk laporan, agar tetap terbaca walau data motor berubah
  plate_number  text not null,

  type          text not null check (type in ('in', 'out')),
  officer_id    uuid references public.users (id) on delete set null,

  created_at    timestamptz not null default now()
);

comment on table public.parking_logs is 'Jejak audit setiap scan masuk/keluar';

create index if not exists parking_logs_vehicle_idx  on public.parking_logs (vehicle_id, created_at desc);
create index if not exists parking_logs_created_idx  on public.parking_logs (created_at desc);
create index if not exists parking_logs_plate_idx    on public.parking_logs (plate_number);
create index if not exists parking_logs_officer_idx  on public.parking_logs (officer_id);


-- =============================================================================
-- 2. TRIGGER
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 2.1 updated_at otomatis
-- -----------------------------------------------------------------------------
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists users_touch_updated_at on public.users;
create trigger users_touch_updated_at
  before update on public.users
  for each row execute function public.touch_updated_at();

-- Kolom role tidak boleh diubah oleh pengguna biasa.
-- Admin tetap boleh mengubah lewat policy users_admin_all.
create or replace function public.guard_user_role()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_actor_role text;
begin
  -- Tanpa sesi pengguna (SQL Editor, service_role, script admin) → izinkan.
  if auth.uid() is null then
    return new;
  end if;

  select role into v_actor_role from public.users where id = auth.uid();

  if new.role is distinct from old.role and coalesce(v_actor_role, '') <> 'admin' then
    raise exception 'Hanya admin yang boleh mengubah role pengguna.'
      using errcode = 'insufficient_privilege';
  end if;

  return new;
end;
$$;

drop trigger if exists users_guard_role on public.users;
create trigger users_guard_role
  before update on public.users
  for each row execute function public.guard_user_role();

drop trigger if exists vehicles_touch_updated_at on public.vehicles;
create trigger vehicles_touch_updated_at
  before update on public.vehicles
  for each row execute function public.touch_updated_at();


-- -----------------------------------------------------------------------------
-- 2.2 Buat profil otomatis saat pengguna mendaftar (auth.users → public.users)
-- -----------------------------------------------------------------------------
create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, name, email, phone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'name', ''),
    new.email,
    coalesce(new.phone, nullif(btrim(new.raw_user_meta_data ->> 'phone'), ''))
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_auth_user();


-- -----------------------------------------------------------------------------
-- 2.3 Normalisasi + validasi ringan di database (lapis kedua setelah aplikasi)
-- -----------------------------------------------------------------------------
create or replace function public.normalize_vehicle_fields()
returns trigger
language plpgsql
as $$
begin
  -- "b 1234  xyz " → "B 1234 XYZ"
  new.plate_number   := btrim(regexp_replace(upper(new.plate_number), '\s+', ' ', 'g'));
  -- " mh1 ab-123 " → "MH1AB123"
  new.chassis_number := regexp_replace(upper(new.chassis_number), '[\s-]', '', 'g');
  new.stnk_name      := btrim(new.stnk_name);
  return new;
end;
$$;

drop trigger if exists vehicles_normalize on public.vehicles;
create trigger vehicles_normalize
  before insert or update on public.vehicles
  for each row execute function public.normalize_vehicle_fields();


-- -----------------------------------------------------------------------------
-- 2.4 Batas maksimal 5 foto per motor
-- -----------------------------------------------------------------------------
create or replace function public.enforce_belonging_photo_limit()
returns trigger
language plpgsql
as $$
declare
  v_count integer;
begin
  select count(*) into v_count
  from public.belonging_photos
  where vehicle_id = new.vehicle_id;

  if v_count >= 5 then
    raise exception 'Batas maksimal 5 foto barang bawaan per motor sudah tercapai.'
      using errcode = 'check_violation';
  end if;

  return new;
end;
$$;

drop trigger if exists belonging_photos_limit on public.belonging_photos;
create trigger belonging_photos_limit
  before insert on public.belonging_photos
  for each row execute function public.enforce_belonging_photo_limit();


-- =============================================================================
-- 3. FUNGSI BISNIS
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 3.1 Helper: role pengguna saat ini
-- -----------------------------------------------------------------------------
create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select role from public.users where id = auth.uid();
$$;

comment on function public.current_user_role is
  'Role pengguna yang sedang login; null bila belum login / profil belum ada.';


-- -----------------------------------------------------------------------------
-- 3.2 scan_vehicle — inti logika masuk/keluar (ATOMIK)
-- -----------------------------------------------------------------------------
-- Mengembalikan JSON:
--   { status: 'ok',       type: 'in'|'out', plate, name, vehicle_id, log_id }
--   { status: 'rejected', reason: 'not_found' | 'inactive' }
--   { status: 'forbidden' }
--
-- 'FOR UPDATE' mengunci baris sehingga dua petugas yang scan bersamaan
-- tidak bisa menghasilkan double entry.
-- -----------------------------------------------------------------------------
create or replace function public.scan_vehicle(p_qr_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role      text;
  v_vehicle   public.vehicles;
  v_type      text;
  v_log_id    uuid;
begin
  -- 1. Hanya petugas/admin yang boleh scan
  select role into v_role from public.users where id = auth.uid();
  if v_role is null or v_role not in ('officer', 'admin') then
    return jsonb_build_object('status', 'forbidden');
  end if;

  -- 2. Cari kendaraan berdasarkan token, kunci barisnya
  select * into v_vehicle
  from public.vehicles
  where qr_token = p_qr_token
  for update;

  if not found then
    return jsonb_build_object('status', 'rejected', 'reason', 'not_found');
  end if;

  if not v_vehicle.qr_active then
    return jsonb_build_object('status', 'rejected', 'reason', 'inactive');
  end if;

  -- 3. Tentukan arah: di dalam → keluar, di luar → masuk
  v_type := case when v_vehicle.inside_now then 'out' else 'in' end;

  insert into public.parking_logs (vehicle_id, plate_number, type, officer_id)
  values (v_vehicle.id, v_vehicle.plate_number, v_type, auth.uid())
  returning id into v_log_id;

  update public.vehicles
     set inside_now = (v_type = 'in')
   where id = v_vehicle.id;

  return jsonb_build_object(
    'status',     'ok',
    'type',       v_type,
    'plate',      v_vehicle.plate_number,
    'name',       v_vehicle.stnk_name,
    'vehicle_id', v_vehicle.id,
    'log_id',     v_log_id
  );
end;
$$;

comment on function public.scan_vehicle(text) is
  'Catat masuk/keluar berdasarkan token QR. Atomik, dengan row lock anti double-entry.';


-- -----------------------------------------------------------------------------
-- 3.3 scan_by_plate — fallback web bila kamera tidak tersedia
-- -----------------------------------------------------------------------------
create or replace function public.scan_by_plate(p_plate text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_plate   text;
  v_token   text;
begin
  v_plate := btrim(regexp_replace(upper(p_plate), '\s+', ' ', 'g'));

  select qr_token into v_token
  from public.vehicles
  where plate_number = v_plate;

  if v_token is null then
    return jsonb_build_object('status', 'rejected', 'reason', 'not_found');
  end if;

  return public.scan_vehicle(v_token);
end;
$$;

comment on function public.scan_by_plate(text) is
  'Cadangan scan manual memakai nomor polisi (fallback web).';


-- -----------------------------------------------------------------------------
-- 3.4 regenerate_qr_token — buat ulang token (QR bocor/hilang)
-- -----------------------------------------------------------------------------
create or replace function public.regenerate_qr_token(p_vehicle_id uuid)
returns text
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  v_role   text;
  v_owner  uuid;
  v_token  text;
begin
  select role into v_role from public.users where id = auth.uid();
  select owner_id into v_owner from public.vehicles where id = p_vehicle_id;

  if v_owner is null then
    raise exception 'Kendaraan tidak ditemukan.' using errcode = 'no_data_found';
  end if;

  -- Pemilik boleh membuat ulang QR miliknya; admin boleh semua
  if v_owner <> auth.uid() and coalesce(v_role, '') <> 'admin' then
    raise exception 'Tidak berwenang.' using errcode = 'insufficient_privilege';
  end if;

  v_token := encode(gen_random_bytes(32), 'hex');

  update public.vehicles
     set qr_token  = v_token,
         qr_active = true,
         inside_now = false
   where id = p_vehicle_id;

  return v_token;
end;
$$;


-- =============================================================================
-- 4. ROW LEVEL SECURITY
-- =============================================================================

alter table public.users            enable row level security;
alter table public.vehicles         enable row level security;
alter table public.belonging_photos enable row level security;
alter table public.parking_logs     enable row level security;

-- -----------------------------------------------------------------------------
-- 4.1 users
-- -----------------------------------------------------------------------------
drop policy if exists users_select on public.users;
create policy users_select on public.users
  for select to authenticated
  using (
    id = auth.uid()
    or public.current_user_role() in ('officer', 'admin')
  );

-- Profil sendiri boleh diubah, tetapi kolom role/created_at tidak ikut berubah:
-- nilai lama dipulihkan oleh trigger di bawah. Tidak ada subquery di dalam
-- USING/WITH CHECK agar tidak kena "infinite recursion detected".
drop policy if exists users_update_self on public.users;
create policy users_update_self on public.users
  for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

drop policy if exists users_admin_all on public.users;
create policy users_admin_all on public.users
  for all to authenticated
  using (public.current_user_role() = 'admin')
  with check (public.current_user_role() = 'admin');


-- -----------------------------------------------------------------------------
-- 4.2 vehicles
-- -----------------------------------------------------------------------------
drop policy if exists vehicles_select on public.vehicles;
create policy vehicles_select on public.vehicles
  for select to authenticated
  using (
    owner_id = auth.uid()
    or public.current_user_role() in ('officer', 'admin')
  );

drop policy if exists vehicles_insert_own on public.vehicles;
create policy vehicles_insert_own on public.vehicles
  for insert to authenticated
  with check (owner_id = auth.uid());

drop policy if exists vehicles_update_owner_or_admin on public.vehicles;
create policy vehicles_update_owner_or_admin on public.vehicles
  for update to authenticated
  using (
    owner_id = auth.uid()
    or public.current_user_role() = 'admin'
  )
  with check (
    owner_id = auth.uid()
    or public.current_user_role() = 'admin'
  );

drop policy if exists vehicles_delete_owner_or_admin on public.vehicles;
create policy vehicles_delete_owner_or_admin on public.vehicles
  for delete to authenticated
  using (
    owner_id = auth.uid()
    or public.current_user_role() = 'admin'
  );


-- -----------------------------------------------------------------------------
-- 4.3 belonging_photos
-- -----------------------------------------------------------------------------
drop policy if exists belonging_photos_select on public.belonging_photos;
create policy belonging_photos_select on public.belonging_photos
  for select to authenticated
  using (
    vehicle_id in (select id from public.vehicles where owner_id = auth.uid())
    or public.current_user_role() in ('officer', 'admin')
  );

drop policy if exists belonging_photos_insert_own on public.belonging_photos;
create policy belonging_photos_insert_own on public.belonging_photos
  for insert to authenticated
  with check (
    vehicle_id in (select id from public.vehicles where owner_id = auth.uid())
  );

drop policy if exists belonging_photos_delete_own on public.belonging_photos;
create policy belonging_photos_delete_own on public.belonging_photos
  for delete to authenticated
  using (
    vehicle_id in (select id from public.vehicles where owner_id = auth.uid())
    or public.current_user_role() = 'admin'
  );


-- -----------------------------------------------------------------------------
-- 4.4 parking_logs
-- -----------------------------------------------------------------------------
-- Pengguna hanya melihat log motor miliknya; petugas/admin melihat semua.
-- Penulisan log HANYA lewat fungsi scan_vehicle (security definer),
-- sehingga tidak ada policy insert untuk client.
drop policy if exists parking_logs_select on public.parking_logs;
create policy parking_logs_select on public.parking_logs
  for select to authenticated
  using (
    public.current_user_role() in ('officer', 'admin')
    or vehicle_id in (select id from public.vehicles where owner_id = auth.uid())
  );


-- =============================================================================
-- 5. STORAGE — bucket privat untuk foto barang bawaan
-- =============================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'belongings',
  'belongings',
  false,                     -- privat: akses lewat signed URL
  2097152,                   -- maks 2 MB per file (aplikasi kompres ke ±1 MB)
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public             = excluded.public,
      file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Path: "<vehicle_id>/<uuid>.jpg" → folder pertama = id kendaraan
drop policy if exists belongings_obj_select on storage.objects;
create policy belongings_obj_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'belongings'
    and (
      public.current_user_role() in ('officer', 'admin')
      or (storage.foldername(name))[1] in (
        select id::text from public.vehicles where owner_id = auth.uid()
      )
    )
  );

drop policy if exists belongings_obj_insert on storage.objects;
create policy belongings_obj_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'belongings'
    and (storage.foldername(name))[1] in (
      select id::text from public.vehicles where owner_id = auth.uid()
    )
  );

drop policy if exists belongings_obj_delete on storage.objects;
create policy belongings_obj_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'belongings'
    and (
      public.current_user_role() = 'admin'
      or (storage.foldername(name))[1] in (
        select id::text from public.vehicles where owner_id = auth.uid()
      )
    )
  );


-- =============================================================================
-- 6. HAK EKSEKUSI
-- =============================================================================

revoke all on function public.scan_vehicle(text)          from public, anon;
revoke all on function public.scan_by_plate(text)         from public, anon;
revoke all on function public.regenerate_qr_token(uuid)   from public, anon;
revoke all on function public.current_user_role()         from public, anon;

grant execute on function public.scan_vehicle(text)        to authenticated;
grant execute on function public.scan_by_plate(text)       to authenticated;
grant execute on function public.regenerate_qr_token(uuid) to authenticated;
grant execute on function public.current_user_role()       to authenticated;


-- =============================================================================
-- SELESAI
-- =============================================================================
-- Langkah manual setelah migrasi ini:
--   1. Daftar satu pengguna lewat aplikasi / Auth → Users.
--   2. Jadikan dirimu admin:
--        update public.users set role = 'admin' where email = 'emailmu@contoh.com';
--   3. Buat pengguna petugas, lalu set role = 'officer'.
-- =============================================================================
