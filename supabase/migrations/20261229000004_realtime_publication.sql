-- =============================================================================
-- QParkir — Publikasi Supabase Realtime untuk Update Status Parkir Live
-- =============================================================================
-- Mengaktifkan `postgres_changes` pada tabel inti agar perubahan status
-- keluar/masuk, foto barang bawaan, dan peran pengguna langsung tersinkron
-- ke aplikasi (Pemilik Motor, Petugas, dan Admin) tanpa perlu menutup aplikasi.
--
-- Aman dijalankan ulang (idempotent).
-- =============================================================================

do $$
declare
  v_table text;
begin
  foreach v_table in array array[
    'vehicles',
    'parking_logs',
    'belonging_photos',
    'users'
  ] loop
    if not exists (
      select 1
      from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public'
        and tablename = v_table
    ) then
      execute format('alter publication supabase_realtime add table public.%I', v_table);
    end if;
  end loop;
end;
$$;

-- Pastikan event DELETE tetap membawa kolom pemilik/kendaraan agar lolos RLS.
alter table public.vehicles replica identity full;
alter table public.belonging_photos replica identity full;
