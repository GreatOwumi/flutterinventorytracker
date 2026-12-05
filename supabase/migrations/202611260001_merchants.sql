begin;

create table public.merchants (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id),
  name text not null check (length(trim(name)) > 0),
  address text not null check (length(trim(address)) > 0),
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180)
);
create index merchants_owner_name_idx on public.merchants(owner_id, name, id);

alter table public.merchants enable row level security;
revoke all on public.merchants from public, anon, authenticated;
grant select on public.merchants to authenticated;
grant insert (id, name, address, latitude, longitude) on public.merchants to authenticated;

create policy own_merchants_select on public.merchants for select to authenticated
  using ((select auth.uid()) = owner_id);
create policy own_merchants_insert on public.merchants for insert to authenticated
  with check ((select auth.uid()) = owner_id);

commit;
