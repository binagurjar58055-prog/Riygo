create or replace function private.can_manage_finance()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select coalesce(private.current_role() in ('accounts','finance','admin','super_admin'), false)
$$;

drop policy if exists orders_scoped_read on public.orders;
create policy orders_scoped_read
on public.orders
for select
to authenticated
using (
  customer_id = (select auth.uid())
  or private.is_admin()
  or private.can_manage_finance()
  or private.is_order_rider(id)
  or private.can_view_order_area(id)
);

drop policy if exists shop_orders_scoped_read on public.shop_orders;
create policy shop_orders_scoped_read
on public.shop_orders
for select
to authenticated
using (
  private.owns_shop(shop_id)
  or private.is_admin()
  or private.can_manage_finance()
  or private.is_order_customer(order_id)
  or private.is_order_rider(order_id)
  or private.can_view_shop_area(shop_id)
);
