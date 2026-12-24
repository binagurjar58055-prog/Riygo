-- Consolidate equivalent authenticated SELECT policies without changing intended access.
-- Applicant: own recruitment application/documents; HR/Admin: all applications/documents.
-- Support: customer owns ticket; Support/Admin can review; Finance only sees reviewed refund requests.

drop policy if exists employee_application_documents_applicant_read on public.employee_application_documents;
drop policy if exists employee_application_documents_hr_read on public.employee_application_documents;
create policy employee_application_documents_applicant_or_hr_read
on public.employee_application_documents
for select
to authenticated
using (
  applicant_id = (select auth.uid())
  or (select private.can_manage_hr())
  or (select private.is_admin())
);

drop policy if exists employee_applications_applicant_read on public.employee_applications;
drop policy if exists employee_applications_hr_read on public.employee_applications;
create policy employee_applications_applicant_or_hr_read
on public.employee_applications
for select
to authenticated
using (
  applicant_id = (select auth.uid())
  or (select private.can_manage_hr())
  or (select private.is_admin())
);

drop policy if exists "finance can read reviewed refund requests" on public.support_tickets;
drop policy if exists "support ticket owner or staff read" on public.support_tickets;
create policy support_customer_staff_or_finance_read
on public.support_tickets
for select
to authenticated
using (
  customer_id = (select auth.uid())
  or (select private.current_role()) = any (array['support'::text, 'admin'::text, 'super_admin'::text])
  or (
    (select private.can_manage_finance())
    and subject like 'रिफंड अनुरोध%'
    and status = any (array['resolved'::text, 'closed'::text])
  )
);
