-- RiyGo employee recruitment and document verification workflow.
-- Applicant records are private; HR reviews, Admin activates approved staff roles.
create table if not exists public.employee_applications (
  id uuid primary key default gen_random_uuid(),
  applicant_id uuid not null references public.profiles(id) on delete cascade,
  full_name text not null check (length(trim(full_name)) between 2 and 120),
  email text not null,
  phone text not null check (length(trim(phone)) between 7 and 20),
  city text not null default 'Jaipur',
  area text not null,
  desired_role text not null check (desired_role in ('rider','store_staff','support','accounts','hr','area_manager','city_manager')),
  department text not null,
  experience_years numeric(4,1) not null default 0 check (experience_years between 0 and 50),
  skills text not null default '',
  availability text not null check (availability in ('full_time','part_time','shift')),
  note text not null default '',
  status text not null default 'submitted' check (status in ('submitted','under_review','documents_required','approved','rejected','withdrawn')),
  review_note text not null default '',
  reviewed_by uuid references public.profiles(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists employee_applications_applicant_created_idx on public.employee_applications(applicant_id, created_at desc);
create index if not exists employee_applications_status_created_idx on public.employee_applications(status, created_at desc);
alter table public.employee_applications enable row level security;
revoke all on public.employee_applications from anon, public;
grant select, insert, update on public.employee_applications to authenticated;
drop policy if exists employee_applications_applicant_read on public.employee_applications;
create policy employee_applications_applicant_read on public.employee_applications for select to authenticated using (applicant_id = (select auth.uid()));
drop policy if exists employee_applications_applicant_insert on public.employee_applications;
create policy employee_applications_applicant_insert on public.employee_applications for insert to authenticated with check (applicant_id = (select auth.uid()) and status = 'submitted' and reviewed_by is null and reviewed_at is null and review_note = '');
drop policy if exists employee_applications_hr_read on public.employee_applications;
create policy employee_applications_hr_read on public.employee_applications for select to authenticated using (private.can_manage_hr() or private.is_admin());
drop policy if exists employee_applications_hr_update on public.employee_applications;
create policy employee_applications_hr_update on public.employee_applications for update to authenticated using (private.can_manage_hr() or private.is_admin()) with check (private.can_manage_hr() or private.is_admin());

create table if not exists public.employee_application_documents (
  id uuid primary key default gen_random_uuid(),
  application_id uuid not null references public.employee_applications(id) on delete cascade,
  applicant_id uuid not null references public.profiles(id) on delete cascade,
  document_type text not null check (document_type in ('identity','address','education','experience','photo','other')),
  storage_path text not null unique,
  status text not null default 'pending' check (status in ('pending','verified','rejected')),
  review_note text not null default '',
  reviewed_by uuid references public.profiles(id),
  reviewed_at timestamptz,
  uploaded_at timestamptz not null default now()
);
create index if not exists employee_application_documents_application_idx on public.employee_application_documents(application_id, uploaded_at desc);
alter table public.employee_application_documents enable row level security;
revoke all on public.employee_application_documents from anon, public;
grant select, insert, update on public.employee_application_documents to authenticated;
drop policy if exists employee_application_documents_applicant_read on public.employee_application_documents;
create policy employee_application_documents_applicant_read on public.employee_application_documents for select to authenticated using (applicant_id = (select auth.uid()));
drop policy if exists employee_application_documents_applicant_insert on public.employee_application_documents;
create policy employee_application_documents_applicant_insert on public.employee_application_documents for insert to authenticated with check (applicant_id = (select auth.uid()) and exists (select 1 from public.employee_applications a where a.id = application_id and a.applicant_id = (select auth.uid()) and a.status in ('submitted','documents_required')) and status = 'pending' and reviewed_by is null and reviewed_at is null and review_note = '');
drop policy if exists employee_application_documents_hr_read on public.employee_application_documents;
create policy employee_application_documents_hr_read on public.employee_application_documents for select to authenticated using (private.can_manage_hr() or private.is_admin());
drop policy if exists employee_application_documents_hr_update on public.employee_application_documents;
create policy employee_application_documents_hr_update on public.employee_application_documents for update to authenticated using (private.can_manage_hr() or private.is_admin()) with check (private.can_manage_hr() or private.is_admin());

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('employee-documents','employee-documents',false,5242880,array['image/jpeg','image/png','image/webp','application/pdf'])
on conflict (id) do update set public=false,file_size_limit=5242880,allowed_mime_types=array['image/jpeg','image/png','image/webp','application/pdf'];
drop policy if exists employee_documents_applicant_upload on storage.objects;
create policy employee_documents_applicant_upload on storage.objects for insert to authenticated with check (bucket_id='employee-documents' and (storage.foldername(name))[1]=(select auth.uid())::text and exists (select 1 from public.employee_applications a where a.id::text=(storage.foldername(name))[2] and a.applicant_id=(select auth.uid()) and a.status in ('submitted','documents_required')));
drop policy if exists employee_documents_applicant_or_hr_read on storage.objects;
create policy employee_documents_applicant_or_hr_read on storage.objects for select to authenticated using (bucket_id='employee-documents' and ((storage.foldername(name))[1]=(select auth.uid())::text or private.can_manage_hr() or private.is_admin()));
drop policy if exists employee_documents_applicant_delete on storage.objects;
create policy employee_documents_applicant_delete on storage.objects for delete to authenticated using (bucket_id='employee-documents' and (storage.foldername(name))[1]=(select auth.uid())::text);
