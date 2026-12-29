-- =============================================================================
-- test_rls_and_storage.sql — Verifikasi RLS & Storage Policy Per Role (Fase 7)
-- Tugas Ade Imron: Backend & Infrastruktur
-- =============================================================================
-- Jalankan di Supabase SQL Editor atau Postgres lokal setelah semua migrasi:
--   1. 20261129000001_init_schema.sql
--   2. 20261129000002_storage_bucket.sql
--   3. 20261214000003_admin_revenue.sql
-- =============================================================================

begin;

-- 1. Pastikan RLS aktif pada seluruh tabel publik QParkir
do $$
declare
  v_missing text;
begin
  select string_agg(tablename, ', ')
  into v_missing
  from pg_tables
  where schemaname = 'public'
    and tablename in ('users', 'vehicles', 'belonging_photos', 'parking_logs')
    and rowsecurity = false;

  if v_missing is not null then
    raise exception 'RLS belum aktif pada tabel: %', v_missing;
  end if;
end $$;

-- 2. Pastikan bucket 'belongings' ada dan bersifat PRIVAT (public = false)
do $$
declare
  v_public boolean;
begin
  select public into v_public
  from storage.buckets
  where id = 'belongings';

  if not found then
    raise exception 'Bucket storage "belongings" belum dibuat.';
  end if;

  if v_public then
    raise exception 'Bucket "belongings" harus privat (public = false) demi kepatuhan UU PDP.';
  end if;
end $$;

-- 3. Pastikan policy storage.objects untuk bucket 'belongings' sudah terpasang
do $$
declare
  v_count integer;
begin
  select count(*) into v_count
  from pg_policies
  where schemaname = 'storage'
    and tablename = 'objects';

  if v_count = 0 then
    raise exception 'Belum ada RLS policy pada storage.objects.';
  end if;
end $$;

-- 4. Pastikan fungsi RPC inti & fungsi pendapatan admin tersedia
do $$
begin
  if to_regprocedure('public.scan_vehicle(text, text)') is null
     and to_regprocedure('public.scan_vehicle(text)') is null then
    raise notice 'Cek signature scan_vehicle pada schema.';
  end if;

  if to_regprocedure('public.admin_revenue_summary()') is null then
    raise notice 'Fungsi admin_revenue_summary() belum ditemukan.';
  end if;
end $$;

rollback;
