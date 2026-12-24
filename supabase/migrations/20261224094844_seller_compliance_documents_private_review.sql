create table if not exists public.seller_compliance_documents (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  owner_id uuid not null references auth.users(id) on delete cascade,
  document_type text not null check (document_type in ('business_registration','gstin','udyam','fssai','shop_licence','other')),
  storage_path text not null unique,
  status text not null default 'pending' check (status in ('pending','verified','rejected')),
  review_note text,
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);
alter table public.seller_compliance_documents enable row level security;
revoke all on public.seller_compliance_documents from anon, public;
grant select, insert on public.seller_compliance_documents to authenticated;
drop policy if exists seller_compliance_docs_owner_or_admin_read on public.seller_compliance_documents;
create policy seller_compliance_docs_owner_or_admin_read on public.seller_compliance_documents
for select to authenticated using (owner_id = (select auth.uid()) or private.is_admin());
drop policy if exists seller_compliance_docs_owner_insert_pending on public.seller_compliance_documents;
create policy seller_compliance_docs_owner_insert_pending on public.seller_compliance_documents
for insert to authenticated with check (owner_id = (select auth.uid()) and status = 'pending' and reviewed_by is null and reviewed_at is null and private.owns_shop(shop_id));
drop policy if exists seller_compliance_docs_admin_update on public.seller_compliance_documents;
create policy seller_compliance_docs_admin_update on public.seller_compliance_documents
for update to authenticated using (private.is_admin()) with check (private.is_admin());
grant update on public.seller_compliance_documents to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('seller-compliance-documents','seller-compliance-documents',false,5242880,array['application/pdf','image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=false,file_size_limit=5242880,allowed_mime_types=excluded.allowed_mime_types;

-- These initial policies are tightened to explicitly reference storage.objects.name in the follow-up fix migration.
drop policy if exists seller_compliance_docs_storage_read on storage.objects;
create policy seller_compliance_docs_storage_read on storage.objects for select to authenticated
using (bucket_id='seller-compliance-documents' and (private.is_admin() or exists (select 1 from public.shops s where s.id=((storage.foldername(objects.name))[1])::uuid and s.owner_id=(select auth.uid()))));
drop policy if exists seller_compliance_docs_storage_insert on storage.objects;
create policy seller_compliance_docs_storage_insert on storage.objects for insert to authenticated
with check (bucket_id='seller-compliance-documents' and exists (select 1 from public.shops s where s.id=((storage.foldername(objects.name))[1])::uuid and s.owner_id=(select auth.uid())));
drop policy if exists seller_compliance_docs_storage_delete on storage.objects;
create policy seller_compliance_docs_storage_delete on storage.objects for delete to authenticated
using (bucket_id='seller-compliance-documents' and (private.is_admin() or exists (select 1 from public.shops s where s.id=((storage.foldername(objects.name))[1])::uuid and s.owner_id=(select auth.uid()))));
