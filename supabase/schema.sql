-- ===== TABLAS =====
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null,
  role text not null default 'consumidor'
    check (role in ('consumidor', 'cazador')),
  created_at timestamptz not null default now()
);

create table public.stores (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  type text not null check (type in ('fisica', 'digital')),
  address_or_url text,
  logo_url text,
  created_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  icon text,
  created_at timestamptz not null default now()
);

create table public.deals (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(trim(title)) >= 5),
  description text,
  original_price numeric(12,2) not null check (original_price > 0),
  deal_price numeric(12,2) not null check (deal_price >= 0),
  discount_percent numeric(5,2) not null
    check (discount_percent >= 0 and discount_percent <= 100),
  deal_url text,
  expires_at timestamptz not null,
  status text not null default 'active'
    check (status in ('active', 'expired')),
  store_id uuid not null references public.stores(id),
  category_id uuid not null references public.categories(id),
  user_id uuid not null default auth.uid()
    references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint deals_price_lower check (deal_price < original_price)
);

create index deals_store_idx    on public.deals(store_id);
create index deals_category_idx on public.deals(category_id);
create index deals_user_idx     on public.deals(user_id);
create index deals_expires_idx  on public.deals(expires_at);

-- ===== TRIGGER: crea el perfil al registrarse =====
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, username, role)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data->>'username'), ''),
             split_part(new.email, '@', 1)),
    case when new.raw_user_meta_data->>'role' in ('consumidor', 'cazador')
         then new.raw_user_meta_data->>'role'
         else 'consumidor' end
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ===== RLS =====
alter table public.profiles   enable row level security;
alter table public.stores     enable row level security;
alter table public.categories enable row level security;
alter table public.deals      enable row level security;

create policy profiles_select on public.profiles
  for select to authenticated using (true);
create policy profiles_update_own on public.profiles
  for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

create policy stores_select on public.stores
  for select to authenticated using (true);
create policy categories_select on public.categories
  for select to authenticated using (true);

create policy deals_select on public.deals
  for select to authenticated using (true);
create policy deals_insert on public.deals
  for insert to authenticated with check (user_id = auth.uid());
create policy deals_update_own on public.deals
  for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy deals_delete_own on public.deals
  for delete to authenticated using (user_id = auth.uid());

-- ===== RPC opcional: reportar oferta como expirada =====
create or replace function public.report_expired(p_deal_id uuid)
returns void
language sql
security definer
set search_path = public
as $$
  update public.deals set status = 'expired' where id = p_deal_id;
$$;

revoke all on function public.report_expired(uuid) from public, anon;
grant execute on function public.report_expired(uuid) to authenticated;