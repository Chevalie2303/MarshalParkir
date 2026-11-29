-- =============================================================================
-- UJI PERILAKU MIGRASI — dijalankan di Supabase SQL Editor
-- =============================================================================
-- Tujuan: memastikan constraint, trigger, fungsi, dan RLS bekerja.
-- Aman dijalankan di proyek Supabase baru (data uji akan dibuat),
-- tetapi JANGAN dijalankan di proyek yang sudah berisi data nyata.
--
-- Cara pakai:
--   1. Buka Supabase Dashboard → SQL Editor
--   2. Tempel seluruh isi file ini → Run
--   3. Periksa output tabel. Semua kolom "hasil" harus OK.
--   4. Di akhir ada blok "BERSIHKAN" — jalankan bila ingin menghapus data uji.
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Siapkan 3 pengguna uji langsung di auth.users
-- (trigger on_auth_user_created akan membuat profilnya otomatis)
-- ---------------------------------------------------------------------------
insert into auth.users (id, email, encrypted_password, email_confirmed_at,
                        raw_user_meta_data, created_at, updated_at)
values
  ('11111111-1111-1111-1111-111111111111', 'uji-pemilik@qparkir.test', 'x', now(),
   '{"name":"Budi"}'::jsonb, now(), now()),
  ('22222222-2222-2222-2222-222222222222', 'uji-petugas@qparkir.test', 'x', now(),
   '{"name":"Sari"}'::jsonb, now(), now()),
  ('33333333-3333-3333-3333-333333333333', 'uji-admin@qparkir.test', 'x', now(),
   '{"name":"Rina"}'::jsonb, now(), now())
on conflict (id) do nothing;

-- Naikkan role (tanpa sesi pengguna → guard mengizinkan)
update public.users set role = 'officer' where id = '22222222-2222-2222-2222-222222222222';
update public.users set role = 'admin'   where id = '33333333-3333-3333-3333-333333333333';


-- ---------------------------------------------------------------------------
-- Helper: simulasikan "siapa yang sedang login" untuk menguji fungsi scan.
-- Di aplikasi, auth.uid() diisi otomatis dari JWT; di SQL Editor kita set manual.
-- ---------------------------------------------------------------------------
create or replace function pg_temp.act_as(p_uid uuid)
returns void language sql as $$
  select set_config('request.jwt.claim.sub', p_uid::text, false);
$$;

create or replace function pg_temp.logout()
returns void language sql as $$
  select set_config('request.jwt.claim.sub', '', false);
$$;

-- ---------------------------------------------------------------------------
-- UJI 1 — trigger membuat profil otomatis
-- ---------------------------------------------------------------------------
select '1. profil otomatis dari auth.users' as uji,
       case when count(*) = 3 then 'OK' else 'GAGAL' end as hasil
from public.users
where id in ('11111111-1111-1111-1111-111111111111',
             '22222222-2222-2222-2222-222222222222',
             '33333333-3333-3333-3333-333333333333');

-- ---------------------------------------------------------------------------
-- UJI 2 — normalisasi otomatis plat, rangka, nama
-- ---------------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-1111-1111-111111111111');

insert into public.vehicles (owner_id, plate_number, stnk_name, chassis_number)
values ('11111111-1111-1111-1111-111111111111', '  b 1234   xyz ', '  Budi Santoso ', ' mh1 ab-123 ')
on conflict (plate_number) do nothing;

select '2. normalisasi' as uji,
       case when plate_number = 'B 1234 XYZ'
             and chassis_number = 'MH1AB123'
             and stnk_name = 'Budi Santoso'
            then 'OK' else 'GAGAL' end as hasil
from public.vehicles
where owner_id = '11111111-1111-1111-1111-111111111111';

-- ---------------------------------------------------------------------------
-- UJI 3 — keunikan plat & nomor rangka
-- ---------------------------------------------------------------------------
do $$
begin
  insert into public.vehicles (owner_id, plate_number, stnk_name, chassis_number)
  values ('11111111-1111-1111-1111-111111111111', 'B 1234 XYZ', 'Duplikat', 'ZZZ999');
  raise notice 'UJI 3 plat duplikat: GAGAL (seharusnya ditolak)';
exception when unique_violation then
  raise notice 'UJI 3 plat duplikat: OK (ditolak)';
end $$;

do $$
begin
  insert into public.vehicles (owner_id, plate_number, stnk_name, chassis_number)
  values ('11111111-1111-1111-1111-111111111111', 'B 9999 QQ', 'Duplikat', 'MH1AB123');
  raise notice 'UJI 3 rangka duplikat: GAGAL (seharusnya ditolak)';
exception when unique_violation then
  raise notice 'UJI 3 rangka duplikat: OK (ditolak)';
end $$;

-- ---------------------------------------------------------------------------
-- UJI 4 — alur scan: masuk → keluar → masuk
-- ---------------------------------------------------------------------------
create temp table if not exists uji_token as
  select qr_token, id from public.vehicles
  where owner_id = '11111111-1111-1111-1111-111111111111' limit 1;

select pg_temp.act_as('22222222-2222-2222-2222-222222222222');

select '4a. scan masuk' as uji,
       case when (public.scan_vehicle((select qr_token from uji_token)) ->> 'type') = 'in'
            then 'OK' else 'GAGAL' end as hasil;

select '4b. scan keluar' as uji,
       case when (public.scan_vehicle((select qr_token from uji_token)) ->> 'type') = 'out'
            then 'OK' else 'GAGAL' end as hasil;

-- ---------------------------------------------------------------------------
-- UJI 5 — token / QR tidak valid
-- ---------------------------------------------------------------------------
select '5. token tidak dikenal' as uji,
       case when (public.scan_vehicle('token-palsu') ->> 'status') = 'rejected'
            then 'OK' else 'GAGAL' end as hasil;

-- ---------------------------------------------------------------------------
-- UJI 6 — QR nonaktif
-- ---------------------------------------------------------------------------
update public.vehicles set qr_active = false
where id = (select id from uji_token);

select pg_temp.act_as('22222222-2222-2222-2222-222222222222');

select '6. QR nonaktif' as uji,
       case when (public.scan_vehicle((select qr_token from uji_token)) ->> 'status') = 'rejected'
            then 'OK' else 'GAGAL' end as hasil;

update public.vehicles set qr_active = true
where id = (select id from uji_token);

-- ---------------------------------------------------------------------------
-- UJI 7 — log tercatat
-- ---------------------------------------------------------------------------
select '7. log masuk/keluar tercatat' as uji,
       case when count(*) >= 2 then 'OK' else 'GAGAL' end as hasil
from public.parking_logs
where vehicle_id = (select id from uji_token);

-- ---------------------------------------------------------------------------
-- UJI 8 — batas 5 foto barang bawaan
-- ---------------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-1111-1111-111111111111');

do $$
declare v_id uuid; i int;
begin
  select id into v_id from public.vehicles
  where owner_id = '11111111-1111-1111-1111-111111111111' limit 1;

  delete from public.belonging_photos where vehicle_id = v_id;

  for i in 1..5 loop
    insert into public.belonging_photos (vehicle_id, storage_path)
    values (v_id, v_id::text || '/uji-' || i || '.jpg');
  end loop;

  begin
    insert into public.belonging_photos (vehicle_id, storage_path)
    values (v_id, v_id::text || '/uji-6.jpg');
    raise notice 'UJI 8 batas foto: GAGAL (foto ke-6 diterima)';
  exception when check_violation then
    raise notice 'UJI 8 batas foto: OK (foto ke-6 ditolak)';
  end;
end $$;

-- ---------------------------------------------------------------------------
-- UJI 9 — regenerate token QR
-- ---------------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-1111-1111-111111111111');

select '9. token QR bisa dibuat ulang' as uji,
       case when public.regenerate_qr_token((select id from uji_token))
                 <> (select qr_token from uji_token)
            then 'OK' else 'GAGAL' end as hasil;

-- ---------------------------------------------------------------------------
-- UJI 10 — fallback scan manual memakai nomor polisi
-- ---------------------------------------------------------------------------
select pg_temp.act_as('22222222-2222-2222-2222-222222222222');

select '10. scan manual via plat' as uji,
       case when (public.scan_by_plate('b 1234 xyz') ->> 'status') = 'ok'
            then 'OK' else 'GAGAL' end as hasil;

-- ---------------------------------------------------------------------------
-- UJI 11 — pengguna biasa TIDAK boleh scan
-- ---------------------------------------------------------------------------
select pg_temp.act_as('11111111-1111-1111-1111-111111111111');

select '11. user biasa ditolak scan' as uji,
       case when (public.scan_vehicle((select qr_token from uji_token)) ->> 'status') = 'forbidden'
            then 'OK' else 'GAGAL' end as hasil;

select pg_temp.logout();

-- =============================================================================
-- BERSIHKAN — hapus semua data uji di atas
-- =============================================================================
-- delete from public.parking_logs
--  where vehicle_id in (select id from public.vehicles
--                       where owner_id in ('11111111-1111-1111-1111-111111111111',
--                                          '22222222-2222-2222-2222-222222222222',
--                                          '33333333-3333-3333-3333-333333333333'));
-- delete from public.vehicles where owner_id in ('11111111-1111-1111-1111-111111111111',
--                                               '22222222-2222-2222-2222-222222222222',
--                                               '33333333-3333-3333-3333-333333333333');
-- delete from public.users    where id        in ('11111111-1111-1111-1111-111111111111',
--                                               '22222222-2222-2222-2222-222222222222',
--                                               '33333333-3333-3333-3333-333333333333');
-- delete from auth.users      where id        in ('11111111-1111-1111-1111-111111111111',
--                                               '22222222-2222-2222-2222-222222222222',
--                                               '33333333-3333-3333-3333-333333333333');
