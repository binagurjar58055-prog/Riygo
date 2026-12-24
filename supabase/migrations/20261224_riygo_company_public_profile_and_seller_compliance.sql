-- Public company disclosures are intentionally separate from private company data.
-- The singleton row is public-read; only the authenticated Super Admin can insert/update it.
-- No legal identity or contact values are fabricated: only the RiyGo brand and current website are prefilled.

create table if not exists public.company_public_profile (
  id smallint primary key default 1 check (id = 1),
  brand_name text not null default 'RiyGo' check (char_length(brand_name) between 1 and 100),
  legal_name text,
  registered_office_address text,
  headquarters_address text,
  branch_addresses jsonb not null default '[]'::jsonb check (jsonb_typeof(branch_addresses) = 'array'),
  website_url text not null default 'https://binagurjar58055-prog.github.io/Riygo/',
  customer_care_email text,
  customer_care_phone text,
  customer_care_hours text,
  grievance_officer_name text,
  grievance_officer_email text,
  grievance_officer_phone text,
  cin text,
  gstin text,
  fssai_central_license_number text,
  terms_url text,
  privacy_url text,
  returns_refunds_url text,
  delivery_policy_url text,
  seller_policy_url text,
  ranking_disclosure text,
  dark_pattern_audit_completed_on date,
  dark_pattern_audit_certificate_url text,
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now(),
  constraint company_profile_legal_name_length check (legal_name is null or char_length(legal_name) <= 200),
  constraint company_profile_address_length check (registered_office_address is null or char_length(registered_office_address) <= 1000),
  constraint company_profile_headquarters_length check (headquarters_address is null or char_length(headquarters_address) <= 1000)
);

alter table public.company_public_profile enable row level security;
revoke all on table public.company_public_profile from public, anon, authenticated;
grant select on table public.company_public_profile to anon, authenticated;
grant insert, update on table public.company_public_profile to authenticated;

create policy company_public_profile_public_read
on public.company_public_profile for select
to anon, authenticated
using (true);

create policy company_public_profile_super_admin_insert
on public.company_public_profile for insert
to authenticated
with check ((select private.current_role()) = 'super_admin');

create policy company_public_profile_super_admin_update
on public.company_public_profile for update
to authenticated
using ((select private.current_role()) = 'super_admin')
with check ((select private.current_role()) = 'super_admin');

insert into public.company_public_profile (id, brand_name, website_url)
values (1, 'RiyGo', 'https://binagurjar58055-prog.github.io/Riygo/')
on conflict (id) do nothing;

alter table public.shops
  add column if not exists seller_legal_name text,
  add column if not exists seller_email text,
  add column if not exists seller_website text,
  add column if not exists business_registration_status text not null default 'pending_verification'
    check (business_registration_status in ('pending_verification','registered','unregistered','verified','rejected')),
  add column if not exists gstin text,
  add column if not exists udyam_registration_number text,
  add column if not exists fssai_license_number text,
  add column if not exists fssai_license_expiry date;
