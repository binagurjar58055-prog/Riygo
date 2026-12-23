-- Durable per-user app state and private KYC documents.
create table if not exists public.account_state (
  user_id uuid primary key references auth.users(id) on delete cascade,
  cart jsonb not null default '[]'::jsonb,
  delivery_address text not null default '',
  updated_at timestamptz not null default now(),
  constraint account_state_cart_array check (jsonb_typeof(cart) = 'array')
);
alter table public.account_state enable row level security;
revoke all on public.account_state from anon, public;
grant select, insert, update on public.account_state to authenticated;
drop policy if exists "users manage own account state" on public.account_state;
create policy "users manage own account state" on public.account_state
for all to authenticated using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create table if not exists public.kyc_records (
  user_id uuid primary key references auth.users(id) on delete cascade,
  legal_name text not null,
  phone text not null,
  address text not null,
  document_type text not null check (document_type in ('aadhaar','voter_id','driving_license','passport','shop_license','other')),
  document_path text,
  status text not null default 'pending' check (status in ('pending','under_review','verified','rejected')),
  review_note text,
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz
);
alter table public.kyc_records enable row level security;
revoke all on public.kyc_records from anon, public;
grant select, insert, update on public.kyc_records to authenticated;
drop policy if exists "users read own kyc or admin" on public.kyc_records;
create policy "users read own kyc or admin" on public.kyc_records for select to authenticated
using (user_id = (select auth.uid()) or private.is_admin());
drop policy if exists "users submit own kyc" on public.kyc_records;
create policy "users submit own kyc" on public.kyc_records for insert to authenticated
with check (user_id = (select auth.uid()) and status = 'pending' and reviewed_at is null);
drop policy if exists "users update own pending kyc" on public.kyc_records;
create policy "users update own pending kyc" on public.kyc_records for update to authenticated
using (user_id = (select auth.uid()) and status in ('pending','rejected'))
with check (user_id = (select auth.uid()) and status in ('pending','rejected') and reviewed_at is null);
drop policy if exists "admin reviews kyc" on public.kyc_records;
create policy "admin reviews kyc" on public.kyc_records for update to authenticated
using (private.is_admin()) with check (private.is_admin());

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('kyc-documents','kyc-documents',false,5242880,array['image/jpeg','image/png','image/webp','application/pdf'])
on conflict (id) do update set public=false,file_size_limit=5242880,allowed_mime_types=excluded.allowed_mime_types;
drop policy if exists "users upload own kyc documents" on storage.objects;
create policy "users upload own kyc documents" on storage.objects for insert to authenticated
with check (bucket_id='kyc-documents' and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists "users read own kyc documents or admin" on storage.objects;
create policy "users read own kyc documents or admin" on storage.objects for select to authenticated
using (bucket_id='kyc-documents' and ((storage.foldername(name))[1]=(select auth.uid())::text or private.is_admin()));
drop policy if exists "users update own kyc documents" on storage.objects;
create policy "users update own kyc documents" on storage.objects for update to authenticated
using (bucket_id='kyc-documents' and (storage.foldername(name))[1]=(select auth.uid())::text)
with check (bucket_id='kyc-documents' and (storage.foldername(name))[1]=(select auth.uid())::text);
drop policy if exists "users delete own kyc documents" on storage.objects;
create policy "users delete own kyc documents" on storage.objects for delete to authenticated
using (bucket_id='kyc-documents' and (storage.foldername(name))[1]=(select auth.uid())::text);
