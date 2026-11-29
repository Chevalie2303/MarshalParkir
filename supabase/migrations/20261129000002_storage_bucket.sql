-- =============================================================================
-- QParkir — Perbaikan: bucket Storage "belongings"
-- =============================================================================
-- Jalankan HANYA bila bucket belum ada. Cara paling mudah lewat Dashboard:
--   Storage → New bucket → Name: belongings → Public: OFF → Save
--   lalu jalankan bagian POLICY di bawah.
--
-- File ini disediakan sebagai alternatif, atau bila migrasi utama gagal
-- di bagian storage karena izin.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Buat bucket privat
-- -----------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'belongings',
  'belongings',
  false,                    -- WAJIB false: foto hanya lewat signed URL
  2097152,                  -- 2 MB
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public             = excluded.public,
      file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;


-- -----------------------------------------------------------------------------
-- 2. Policy akses objek
-- Path: "<vehicle_id>/<uuid>.jpg" → (storage.foldername(name))[1] = vehicle_id
-- -----------------------------------------------------------------------------

-- Lihat: pemilik motor, petugas, admin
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

-- Unggah: hanya pemilik motor
drop policy if exists belongings_obj_insert on storage.objects;
create policy belongings_obj_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'belongings'
    and (storage.foldername(name))[1] in (
      select id::text from public.vehicles where owner_id = auth.uid()
    )
  );

-- Hapus: pemilik atau admin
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
-- Verifikasi: select * from storage.buckets where id = 'belongings';
-- =============================================================================
