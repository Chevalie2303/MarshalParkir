-- =============================================================================
-- QParkir — Pencatatan Pendapatan Parkir (Khusus Admin, Tarif Tetap Rp 2.000)
-- =============================================================================
-- Setiap kali motor tercatat selesai parkir (type = 'out'), sistem otomatis
-- mencatat tarif tetap Rp 2.000 pada kolom `parking_logs.fee_idr`.
-- Rekap & detail pendapatan hanya bisa diakses oleh role `admin`.
-- Idempotent: aman dijalankan ulang.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Tambah kolom fee_idr di parking_logs
-- -----------------------------------------------------------------------------
alter table public.parking_logs
  add column if not exists fee_idr integer not null default 0
    check (fee_idr >= 0);

comment on column public.parking_logs.fee_idr is
  'Tarif parkir dalam Rupiah: 2000 otomatis saat type = ''out'', 0 saat type = ''in''.';

-- Backfill log keluar lama yang sudah ada agar konsisten
update public.parking_logs
   set fee_idr = 2000
 where type = 'out'
   and fee_idr = 0;

create index if not exists parking_logs_out_created_idx
  on public.parking_logs (created_at desc)
  where type = 'out';


-- -----------------------------------------------------------------------------
-- 2. Perbarui scan_vehicle agar otomatis mencatat fee_idr = 2000 saat keluar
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
  v_fee_idr   integer;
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

  -- 3. Tentukan arah: di dalam → keluar (Rp 2.000), di luar → masuk (Rp 0)
  v_type    := case when v_vehicle.inside_now then 'out' else 'in' end;
  v_fee_idr := case when v_type = 'out' then 2000 else 0 end;

  insert into public.parking_logs (vehicle_id, plate_number, type, fee_idr, officer_id)
  values (v_vehicle.id, v_vehicle.plate_number, v_type, v_fee_idr, auth.uid())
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


-- -----------------------------------------------------------------------------
-- 3. RPC Khusus Admin: Ringkasan Pendapatan Parkir (Tarif Flat Rp 2.000)
-- -----------------------------------------------------------------------------
create or replace function public.admin_revenue_summary()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_today_count  integer;
  v_today_total  bigint;
  v_week_count   integer;
  v_week_total   bigint;
  v_month_count  integer;
  v_month_total  bigint;
begin
  if coalesce(public.current_user_role(), '') <> 'admin' then
    raise exception 'Hanya admin yang berwenang melihat rekap pendapatan.'
      using errcode = 'insufficient_privilege';
  end if;

  select count(*), coalesce(sum(fee_idr), 0)
    into v_today_count, v_today_total
    from public.parking_logs
   where type = 'out'
     and created_at >= date_trunc('day', now());

  select count(*), coalesce(sum(fee_idr), 0)
    into v_week_count, v_week_total
    from public.parking_logs
   where type = 'out'
     and created_at >= date_trunc('day', now()) - interval '6 days';

  select count(*), coalesce(sum(fee_idr), 0)
    into v_month_count, v_month_total
    from public.parking_logs
   where type = 'out'
     and created_at >= date_trunc('month', now());

  return jsonb_build_object(
    'flat_fee_idr',      2000,
    'today_count',       v_today_count,
    'today_revenue_idr', v_today_total,
    'week_count',        v_week_count,
    'week_revenue_idr',  v_week_total,
    'month_count',       v_month_count,
    'month_revenue_idr', v_month_total
  );
end;
$$;

comment on function public.admin_revenue_summary() is
  'Rekap jumlah motor selesai parkir & total pendapatan (Rp 2.000 flat) khusus Admin.';


-- -----------------------------------------------------------------------------
-- 4. RPC Khusus Admin: Daftar Catatan Pendapatan per Motor Selesai Parkir
-- -----------------------------------------------------------------------------
create or replace function public.admin_revenue_records(
  p_days  integer default 1,
  p_limit integer default 100
)
returns table (
  log_id       uuid,
  exited_at    timestamptz,
  plate_number text,
  stnk_name    text,
  officer_name text,
  fee_idr      integer
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if coalesce(public.current_user_role(), '') <> 'admin' then
    raise exception 'Hanya admin yang berwenang melihat catatan pendapatan.'
      using errcode = 'insufficient_privilege';
  end if;

  return query
  select
    l.id            as log_id,
    l.created_at    as exited_at,
    l.plate_number  as plate_number,
    v.stnk_name     as stnk_name,
    coalesce(u.name, '-') as officer_name,
    l.fee_idr       as fee_idr
  from public.parking_logs l
  join public.vehicles v on v.id = l.vehicle_id
  left join public.users u on u.id = l.officer_id
  where l.type = 'out'
    and l.created_at >= date_trunc('day', now()) - make_interval(days => greatest(p_days - 1, 0))
  order by l.created_at desc
  limit greatest(least(p_limit, 500), 1);
end;
$$;

comment on function public.admin_revenue_records(integer, integer) is
  'Daftar catatan pendapatan per motor selesai parkir (Rp 2.000) khusus Admin.';


-- -----------------------------------------------------------------------------
-- 5. Hak Eksekusi
-- -----------------------------------------------------------------------------
revoke all on function public.admin_revenue_summary()                  from public, anon;
revoke all on function public.admin_revenue_records(integer, integer)  from public, anon;

grant execute on function public.admin_revenue_summary()                 to authenticated;
grant execute on function public.admin_revenue_records(integer, integer) to authenticated;
