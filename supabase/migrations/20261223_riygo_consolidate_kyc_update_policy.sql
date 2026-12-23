drop policy if exists "admin reviews kyc" on public.kyc_records;
drop policy if exists "users update own pending kyc" on public.kyc_records;
create policy "owner pending or admin reviews kyc" on public.kyc_records
for update to authenticated
using (
  private.is_admin()
  or (user_id = (select auth.uid()) and status in ('pending','rejected'))
)
with check (
  private.is_admin()
  or (user_id = (select auth.uid()) and status in ('pending','rejected') and reviewed_at is null)
);
