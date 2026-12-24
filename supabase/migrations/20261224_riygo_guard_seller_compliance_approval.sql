-- Separate seller self-declared registration type from platform verification.
-- Only Admin/Super Admin (or trusted service role) can set seller_compliance_status.

alter table public.shops
  drop column if exists business_registration_status,
  add column if not exists seller_business_registration_type text not null default 'unknown'
    check (seller_business_registration_type in ('unknown','registered','unregistered')),
  add column if not exists seller_compliance_status text not null default 'pending_verification'
    check (seller_compliance_status in ('pending_verification','verified','rejected'));

create or replace function private.guard_shop_seller_compliance()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is not null and not private.is_admin() then
    if tg_op = 'INSERT' then
      new.seller_compliance_status := 'pending_verification';
    else
      new.seller_compliance_status := old.seller_compliance_status;
    end if;
  end if;
  return new;
end;
$$;

revoke all on function private.guard_shop_seller_compliance() from public, anon, authenticated;
drop trigger if exists guard_shop_seller_compliance on public.shops;
create trigger guard_shop_seller_compliance
before insert or update on public.shops
for each row execute function private.guard_shop_seller_compliance();
