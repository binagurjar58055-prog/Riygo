drop policy if exists seller_compliance_docs_storage_read on storage.objects;
create policy seller_compliance_docs_storage_read on storage.objects
for select to authenticated
using (bucket_id='seller-compliance-documents' and (private.is_admin() or exists (
  select 1 from public.shops s
  where s.id=((storage.foldername(objects.name))[1])::uuid
    and s.owner_id=(select auth.uid())
)));
drop policy if exists seller_compliance_docs_storage_insert on storage.objects;
create policy seller_compliance_docs_storage_insert on storage.objects
for insert to authenticated
with check (bucket_id='seller-compliance-documents' and exists (
  select 1 from public.shops s
  where s.id=((storage.foldername(objects.name))[1])::uuid
    and s.owner_id=(select auth.uid())
));
drop policy if exists seller_compliance_docs_storage_delete on storage.objects;
create policy seller_compliance_docs_storage_delete on storage.objects
for delete to authenticated
using (bucket_id='seller-compliance-documents' and (private.is_admin() or exists (
  select 1 from public.shops s
  where s.id=((storage.foldername(objects.name))[1])::uuid
    and s.owner_id=(select auth.uid())
)));
