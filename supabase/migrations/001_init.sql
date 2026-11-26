-- KosFinder: tabel kos + Row Level Security
-- Jalankan sekali di Supabase Dashboard > SQL Editor. Tidak memakai service_role di aplikasi.

create extension if not exists pgcrypto;

create table if not exists public.kos (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null references auth.users (id) on delete cascade,
  name        text not null check (char_length(trim(name)) > 0),
  area        text not null check (char_length(trim(area)) > 0),
  address     text not null default '',
  price       integer not null check (price > 0),
  description text not null default '',
  rooms       integer not null default 1 check (rooms >= 0),
  created_at  timestamptz not null default now()
);

create index if not exists kos_area_idx on public.kos using btree (area);
create index if not exists kos_price_idx on public.kos using btree (price);

alter table public.kos enable row level security;

-- Semua orang (termasuk pencari belum login) boleh melihat.
drop policy if exists "kos_public_read" on public.kos;
create policy "kos_public_read"
  on public.kos for select
  to anon, authenticated
  using (true);

-- Hanya user login yang boleh menambah, dan owner_id wajib dirinya sendiri.
drop policy if exists "kos_owner_insert" on public.kos;
create policy "kos_owner_insert"
  on public.kos for insert
  to authenticated
  with check (owner_id = auth.uid());

-- Pemilik hanya dapat mengubah barisnya sendiri; tidak bisa memindahkan ke owner lain.
drop policy if exists "kos_owner_update" on public.kos;
create policy "kos_owner_update"
  on public.kos for update
  to authenticated
  using (owner_id = auth.uid())
  with check (owner_id = auth.uid());

drop policy if exists "kos_owner_delete" on public.kos;
create policy "kos_owner_delete"
  on public.kos for delete
  to authenticated
  using (owner_id = auth.uid());

grant select on public.kos to anon, authenticated;
grant insert, update, delete on public.kos to authenticated;

-- Query verifikasi (dijalankan manual setelah data contoh ada):
-- select id, name, area, price, rooms from public.kos order by created_at desc;
-- select policyname, cmd from pg_policies where schemaname = 'public' and tablename = 'kos';
