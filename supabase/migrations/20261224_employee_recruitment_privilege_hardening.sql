-- Tighten employee workflow privileges to immutable ownership and review-only updates.
revoke update on public.employee_applications from authenticated;
grant update (status, review_note, reviewed_by, reviewed_at, updated_at) on public.employee_applications to authenticated;
revoke update on public.employee_application_documents from authenticated;
grant update (status, review_note, reviewed_by, reviewed_at) on public.employee_application_documents to authenticated;

drop policy if exists employee_application_documents_applicant_insert on public.employee_application_documents;
create policy employee_application_documents_applicant_insert on public.employee_application_documents
for insert to authenticated with check (
  applicant_id = (select auth.uid())
  and storage_path like (select auth.uid())::text || '/' || application_id::text || '/%'
  and exists (
    select 1 from public.employee_applications a
    where a.id = application_id and a.applicant_id = (select auth.uid())
      and a.status in ('submitted','documents_required')
  )
  and status = 'pending' and reviewed_by is null and reviewed_at is null and review_note = ''
);

drop policy if exists employee_documents_applicant_delete on storage.objects;
create policy employee_documents_applicant_delete on storage.objects
for delete to authenticated using (
  bucket_id = 'employee-documents'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (
    select 1 from public.employee_applications a
    where a.id::text = (storage.foldername(name))[2]
      and a.applicant_id = (select auth.uid())
      and a.status in ('submitted','documents_required')
  )
);
