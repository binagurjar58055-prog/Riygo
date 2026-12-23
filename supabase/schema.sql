-- LEGACY RiyGo bootstrap snapshot for reference only.
-- The live project is managed by Supabase migrations; do not rerun this file on the existing database.
-- It predates the private-schema hardening and supplemental operational policies. Never commit service-role keys.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  phone text unique,
  role text not null default 'customer' check (role in ('customer','merchant','store_staff','rider','support','accounts','hr','area_manager','city_manager','admin','super_admin')),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.shops (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id),
  name text not null,
  description text not null default '',
  phone text,
  address text not null,
  city text not null default 'Jaipur',
  area text not null default 'Mansarovar',
  latitude double precision,
  longitude double precision,
  approved boolean not null default false,
  membership_active boolean not null default false,
  is_open boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.shop_staff (
  shop_id uuid not null references public.shops(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  staff_role text not null check (staff_role in ('manager','catalog','packer','accountant')),
  active boolean not null default true,
  primary key (shop_id,user_id)
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  image_url text,
  sort_order int not null default 0,
  active boolean not null default true
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  category_id uuid references public.categories(id),
  name text not null,
  description text not null default '',
  image_url text,
  unit_label text not null default 'piece',
  quantity_value numeric(12,3) not null default 1 check (quantity_value > 0),
  price_paise bigint not null check (price_paise >= 0),
  mrp_paise bigint check (mrp_paise is null or mrp_paise >= price_paise),
  stock_qty numeric(12,3) not null default 0 check (stock_qty >= 0),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.favorites (
  customer_id uuid not null references public.profiles(id) on delete cascade,
  shop_id uuid not null references public.shops(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (customer_id,shop_id)
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id),
  delivery_address jsonb not null,
  payment_method text not null check (payment_method in ('cod','online')),
  payment_status text not null default 'pending' check (payment_status in ('pending','authorized','paid','failed','refunded')),
  order_status text not null default 'placed' check (order_status in ('placed','accepted','packing','ready','picked_up','out_for_delivery','delivered','cancelled','refund_pending','refunded')),
  subtotal_paise bigint not null default 0 check (subtotal_paise >= 0),
  delivery_fee_paise bigint not null default 0 check (delivery_fee_paise >= 0),
  discount_paise bigint not null default 0 check (discount_paise >= 0),
  total_paise bigint not null check (total_paise >= 0),
  created_at timestamptz not null default now()
);

create table if not exists public.shop_orders (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  shop_id uuid not null references public.shops(id),
  status text not null default 'placed' check (status in ('placed','accepted','packing','ready','picked_up','delivered','cancelled')),
  subtotal_paise bigint not null default 0 check (subtotal_paise >= 0),
  unique(order_id,shop_id)
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  shop_order_id uuid not null references public.shop_orders(id) on delete cascade,
  product_id uuid not null references public.products(id),
  product_name_snapshot text not null,
  unit_snapshot text not null,
  quantity numeric(12,3) not null check (quantity > 0),
  unit_price_paise bigint not null check (unit_price_paise >= 0),
  line_total_paise bigint not null check (line_total_paise >= 0)
);

create table if not exists public.delivery_tasks (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  rider_id uuid references public.profiles(id),
  status text not null default 'unassigned' check (status in ('unassigned','assigned','accepted','picked_up','delivered','cancelled')),
  pickup_otp_hash text,
  delivery_otp_hash text,
  assigned_at timestamptz,
  delivered_at timestamptz
);

create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.profiles(id),
  order_id uuid references public.orders(id),
  subject text not null,
  message text not null,
  status text not null default 'open' check (status in ('open','in_progress','resolved','closed')),
  assigned_to uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references public.profiles(id),
  action text not null,
  entity_type text not null,
  entity_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists products_shop_active_idx on public.products(shop_id,active);
create index if not exists shops_area_approved_idx on public.shops(city,area,approved);
create index if not exists orders_customer_created_idx on public.orders(customer_id,created_at desc);
create index if not exists shop_orders_shop_status_idx on public.shop_orders(shop_id,status);
create index if not exists delivery_tasks_rider_status_idx on public.delivery_tasks(rider_id,status);

create or replace function public.current_role()
returns text language sql stable security definer set search_path = public
as $$ select role from public.profiles where id = auth.uid() and active = true $$;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select coalesce(public.current_role() in ('admin','super_admin'),false) $$;

create or replace function public.owns_shop(target_shop uuid)
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.shops s where s.id=target_shop and s.owner_id=auth.uid())
   or exists(select 1 from public.shop_staff ss where ss.shop_id=target_shop and ss.user_id=auth.uid() and ss.active) $$;

alter table public.profiles enable row level security;
alter table public.shops enable row level security;
alter table public.shop_staff enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.favorites enable row level security;
alter table public.orders enable row level security;
alter table public.shop_orders enable row level security;
alter table public.order_items enable row level security;
alter table public.delivery_tasks enable row level security;
alter table public.support_tickets enable row level security;
alter table public.audit_logs enable row level security;

create policy "profile self or admin read" on public.profiles for select using (id=auth.uid() or public.is_admin());
create policy "profile self update limited by app" on public.profiles for update using (id=auth.uid() or public.is_admin()) with check (id=auth.uid() or public.is_admin());
create policy "approved shops public read" on public.shops for select using (approved=true or owner_id=auth.uid() or public.owns_shop(id) or public.is_admin());
create policy "shop owner create application" on public.shops for insert with check (owner_id=auth.uid() and approved=false and membership_active=false);
create policy "shop owner or admin update" on public.shops for update using (owner_id=auth.uid() or public.is_admin()) with check (owner_id=auth.uid() or public.is_admin());
create policy "staff self or shop owner read" on public.shop_staff for select using (user_id=auth.uid() or public.owns_shop(shop_id) or public.is_admin());
create policy "categories public read" on public.categories for select using (active=true or public.is_admin());
create policy "products public approved shops read" on public.products for select using (active=true and exists(select 1 from public.shops s where s.id=shop_id and s.approved=true) or public.owns_shop(shop_id) or public.is_admin());
create policy "shop team manages products" on public.products for all using (public.owns_shop(shop_id) or public.is_admin()) with check (public.owns_shop(shop_id) or public.is_admin());
create policy "favorites owner access" on public.favorites for all using (customer_id=auth.uid() or public.is_admin()) with check (customer_id=auth.uid() or public.is_admin());
create policy "customer or admin orders read" on public.orders for select using (customer_id=auth.uid() or public.is_admin() or exists(select 1 from public.delivery_tasks d where d.order_id=id and d.rider_id=auth.uid()));
create policy "customer creates own order" on public.orders for insert with check (customer_id=auth.uid() and payment_status='pending' and order_status='placed');
create policy "shop team or admin shop orders read" on public.shop_orders for select using (public.owns_shop(shop_id) or public.is_admin() or exists(select 1 from public.orders o where o.id=order_id and o.customer_id=auth.uid()) or exists(select 1 from public.delivery_tasks d where d.order_id=shop_orders.order_id and d.rider_id=auth.uid()));
create policy "shop team order items read" on public.order_items for select using (exists(select 1 from public.shop_orders so where so.id=shop_order_id and (public.owns_shop(so.shop_id) or public.is_admin() or exists(select 1 from public.orders o where o.id=so.order_id and o.customer_id=auth.uid()))));
create policy "rider or admin delivery read" on public.delivery_tasks for select using (rider_id=auth.uid() or public.is_admin() or exists(select 1 from public.orders o where o.id=order_id and o.customer_id=auth.uid()));
create policy "support ticket owner or staff read" on public.support_tickets for select using (customer_id=auth.uid() or public.current_role() in ('support','admin','super_admin'));
create policy "customer creates ticket" on public.support_tickets for insert with check (customer_id=auth.uid());
create policy "audit admin read only" on public.audit_logs for select using (public.is_admin());

-- IMPORTANT: create orders, decrement inventory, split multi-shop orders, calculate fees,
-- and initiate payment only through a trusted server-side Edge Function/transaction.
-- Do not expose service-role keys or allow clients to set paid/refunded statuses.


-- Hardening: profile creation and protected platform-controlled fields.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, phone, role, active)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name',''),
    nullif(new.phone,''),
    'customer',
    true
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.protect_profile_privileges()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    new.role := old.role;
    new.active := old.active;
  end if;
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists protect_profile_privileges on public.profiles;
create trigger protect_profile_privileges
before update on public.profiles
for each row execute procedure public.protect_profile_privileges();

create or replace function public.protect_shop_approval()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    new.approved := old.approved;
    new.membership_active := old.membership_active;
  end if;
  return new;
end;
$$;

drop trigger if exists protect_shop_approval on public.shops;
create trigger protect_shop_approval
before update on public.shops
for each row execute procedure public.protect_shop_approval();

-- A browser must never create arbitrary totals or mark orders paid.
-- Only trusted server-side order functions (service role) may create orders.
drop policy if exists "customer creates own order" on public.orders;

-- The service-role key bypasses RLS and must exist only in server-side secrets.
-- Never put it in app.js, index.html, or any public repository file.
