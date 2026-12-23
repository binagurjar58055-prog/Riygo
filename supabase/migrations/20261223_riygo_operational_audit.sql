-- RiyGo operational hardening applied to the live Supabase project.
-- Safe to run once after the initial RiyGo schema. No data is deleted.
alter table public.profiles add column if not exists email text;

create or replace function private.handle_new_user()
returns trigger language plpgsql security definer
set search_path = ''
as $function$
begin
  insert into public.profiles (id,full_name,email,phone,role,active)
  values (new.id,coalesce(new.raw_user_meta_data->>'full_name',''),new.email,nullif(new.phone,''),'customer',true)
  on conflict (id) do update set
    email=excluded.email,
    full_name=case when public.profiles.full_name='' then excluded.full_name else public.profiles.full_name end;
  return new;
end;
$function$;

create or replace function public.protect_profile_privileges()
returns trigger language plpgsql security definer
set search_path to 'public','private','pg_temp'
as $function$
begin
  if auth.uid() is not null then
    if not private.is_admin() then
      new.role := old.role;
      new.active := old.active;
    elsif private.current_role() <> 'super_admin' then
      if new.role = 'super_admin' or old.role = 'super_admin' then
        new.role := old.role;
        new.active := old.active;
      end if;
    end if;
  end if;
  new.updated_at := now();
  return new;
end;
$function$;

create or replace function public.protect_shop_approval()
returns trigger language plpgsql security definer
set search_path to 'public','private','pg_temp'
as $function$
begin
  if auth.uid() is not null and not private.is_admin() then
    new.approved := old.approved;
    new.membership_active := old.membership_active;
  end if;
  return new;
end;
$function$;

create index if not exists audit_logs_actor_id_idx on public.audit_logs(actor_id);
create index if not exists delivery_tasks_order_id_idx on public.delivery_tasks(order_id);
create index if not exists favorites_shop_id_idx on public.favorites(shop_id);
create index if not exists order_items_product_id_idx on public.order_items(product_id);
create index if not exists order_items_shop_order_id_idx on public.order_items(shop_order_id);
create index if not exists products_category_id_idx on public.products(category_id);
create index if not exists shop_staff_user_id_idx on public.shop_staff(user_id);
create index if not exists shops_owner_id_idx on public.shops(owner_id);
create index if not exists support_tickets_assigned_to_idx on public.support_tickets(assigned_to);
create index if not exists support_tickets_customer_id_idx on public.support_tickets(customer_id);
create index if not exists support_tickets_order_id_idx on public.support_tickets(order_id);

drop policy if exists "shop team or admin updates shop orders" on public.shop_orders;
create policy "shop team or admin updates shop orders" on public.shop_orders
for update to authenticated using (private.owns_shop(shop_id) or private.is_admin())
with check (private.owns_shop(shop_id) or private.is_admin());

drop policy if exists "assigned rider or admin updates delivery tasks" on public.delivery_tasks;
create policy "assigned rider or admin updates delivery tasks" on public.delivery_tasks
for update to authenticated using (rider_id=(select auth.uid()) or private.is_admin())
with check (rider_id=(select auth.uid()) or private.is_admin());

drop policy if exists "support staff or admin updates tickets" on public.support_tickets;
create policy "support staff or admin updates tickets" on public.support_tickets
for update to authenticated using (private.current_role()='support' or private.is_admin())
with check (private.current_role()='support' or private.is_admin());

drop policy if exists "finance staff read order ledgers" on public.orders;
drop policy if exists "finance staff read shop order ledgers" on public.shop_orders;
drop policy if exists "customer or admin orders read" on public.orders;
create policy "customer or finance or admin orders read" on public.orders
for select to authenticated using (
  customer_id=(select auth.uid()) or private.is_admin() or private.current_role()='accounts'
  or exists(select 1 from public.delivery_tasks d where d.order_id=orders.id and d.rider_id=(select auth.uid()))
);

drop policy if exists "shop team or admin shop orders read" on public.shop_orders;
create policy "shop team customer finance or admin shop orders read" on public.shop_orders
for select to authenticated using (
  private.owns_shop(shop_id) or private.is_admin() or private.current_role()='accounts'
  or exists(select 1 from public.orders o where o.id=shop_orders.order_id and o.customer_id=(select auth.uid()))
  or exists(select 1 from public.delivery_tasks d where d.order_id=shop_orders.order_id and d.rider_id=(select auth.uid()))
);

drop policy if exists "shop owner or admin manages staff" on public.shop_staff;
create policy "shop owner or admin adds staff" on public.shop_staff
for insert to authenticated with check (private.is_admin() or exists(select 1 from public.shops s where s.id=shop_staff.shop_id and s.owner_id=(select auth.uid())));
create policy "shop owner or admin updates staff" on public.shop_staff
for update to authenticated using (private.is_admin() or exists(select 1 from public.shops s where s.id=shop_staff.shop_id and s.owner_id=(select auth.uid())))
with check (private.is_admin() or exists(select 1 from public.shops s where s.id=shop_staff.shop_id and s.owner_id=(select auth.uid())));
create policy "shop owner or admin removes staff" on public.shop_staff
for delete to authenticated using (private.is_admin() or exists(select 1 from public.shops s where s.id=shop_staff.shop_id and s.owner_id=(select auth.uid())));

-- Public product image bucket; uploads are restricted to the owning shop team.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('product-images','product-images',true,5242880,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true,file_size_limit=5242880,allowed_mime_types=array['image/jpeg','image/png','image/webp'];

drop policy if exists "shop teams upload product images" on storage.objects;
create policy "shop teams upload product images" on storage.objects
for insert to authenticated with check (
  bucket_id='product-images' and (private.is_admin() or private.owns_shop(((storage.foldername(name))[1])::uuid))
);
drop policy if exists "shop teams update product images" on storage.objects;
create policy "shop teams update product images" on storage.objects
for update to authenticated using (
  bucket_id='product-images' and (private.is_admin() or private.owns_shop(((storage.foldername(name))[1])::uuid))
) with check (
  bucket_id='product-images' and (private.is_admin() or private.owns_shop(((storage.foldername(name))[1])::uuid))
);
drop policy if exists "shop teams delete product images" on storage.objects;
create policy "shop teams delete product images" on storage.objects
for delete to authenticated using (
  bucket_id='product-images' and (private.is_admin() or private.owns_shop(((storage.foldername(name))[1])::uuid))
);

-- Protect workflow state fields from client-side tampering.
create or replace function public.protect_shop_order_workflow()
returns trigger language plpgsql security definer
set search_path to 'public','private','pg_temp'
as $function$
begin
  if auth.uid() is not null and not private.is_admin() then
    if not private.owns_shop(old.shop_id) then raise exception 'Not allowed to update this shop order'; end if;
    new.id:=old.id; new.order_id:=old.order_id; new.shop_id:=old.shop_id; new.subtotal_paise:=old.subtotal_paise;
    if new.status is distinct from old.status then
      if old.status='placed' and new.status<>'accepted' then raise exception 'Shop order must be accepted first';
      elsif old.status='accepted' and new.status<>'packing' then raise exception 'Shop order must enter packing next';
      elsif old.status='packing' and new.status<>'ready' then raise exception 'Shop order must be marked ready next';
      elsif old.status not in ('placed','accepted','packing') then raise exception 'This shop order status is controlled by delivery operations';
      end if;
    end if;
  end if;
  return new;
end;
$function$;
drop trigger if exists protect_shop_order_workflow on public.shop_orders;
create trigger protect_shop_order_workflow before update on public.shop_orders
for each row execute function public.protect_shop_order_workflow();

create or replace function public.protect_delivery_task_workflow()
returns trigger language plpgsql security definer
set search_path to 'public','private','pg_temp'
as $function$
begin
  if auth.uid() is not null and not private.is_admin() then
    if old.rider_id is distinct from auth.uid() then raise exception 'Only the assigned rider can update this delivery task'; end if;
    new.id:=old.id; new.order_id:=old.order_id; new.rider_id:=old.rider_id;
    new.pickup_otp_hash:=old.pickup_otp_hash; new.delivery_otp_hash:=old.delivery_otp_hash;
    new.assigned_at:=old.assigned_at; new.delivered_at:=old.delivered_at;
    if new.status is distinct from old.status and not (old.status='assigned' and new.status='accepted') then
      raise exception 'Rider can only accept an assigned task until OTP verification is configured';
    end if;
  end if;
  return new;
end;
$function$;
drop trigger if exists protect_delivery_task_workflow on public.delivery_tasks;
create trigger protect_delivery_task_workflow before update on public.delivery_tasks
for each row execute function public.protect_delivery_task_workflow();

create or replace function public.protect_support_ticket_workflow()
returns trigger language plpgsql security definer
set search_path to 'public','private','pg_temp'
as $function$
begin
  if auth.uid() is not null and not private.is_admin() then
    if private.current_role()<>'support' then raise exception 'Only support staff can update support tickets'; end if;
    new.id:=old.id; new.customer_id:=old.customer_id; new.order_id:=old.order_id;
    new.subject:=old.subject; new.message:=old.message; new.created_at:=old.created_at;
    new.assigned_to:=auth.uid();
    if new.status not in ('in_progress','resolved','closed') then raise exception 'Invalid support ticket status'; end if;
  end if;
  return new;
end;
$function$;
drop trigger if exists protect_support_ticket_workflow on public.support_tickets;
create trigger protect_support_ticket_workflow before update on public.support_tickets
for each row execute function public.protect_support_ticket_workflow();

-- Keep the customer-visible parent order status synchronized with shop suborders and delivery tasks.
create or replace function public.sync_parent_order_from_shop_orders()
returns trigger language plpgsql security definer
set search_path to 'public','pg_temp'
as $function$
declare v_all_accepted boolean; v_all_packing boolean; v_all_ready boolean; v_all_done boolean; v_any_delivered boolean; v_any_packing boolean;
begin
  select bool_and(status in ('accepted','packing','ready','picked_up','delivered','cancelled')),
         bool_and(status in ('packing','ready','picked_up','delivered','cancelled')),
         bool_and(status in ('ready','picked_up','delivered','cancelled')),
         bool_and(status in ('delivered','cancelled')),
         bool_or(status='delivered'), bool_or(status='packing')
  into v_all_accepted,v_all_packing,v_all_ready,v_all_done,v_any_delivered,v_any_packing
  from public.shop_orders where order_id=new.order_id;
  update public.orders set order_status=case
    when v_all_done and v_any_delivered then 'delivered'
    when v_all_done then 'cancelled'
    when v_all_ready then 'ready'
    when v_any_packing then 'packing'
    when v_all_accepted then 'accepted'
    else 'placed' end
  where id=new.order_id;
  return new;
end;
$function$;
drop trigger if exists sync_parent_order_from_shop_orders on public.shop_orders;
create trigger sync_parent_order_from_shop_orders after insert or update of status on public.shop_orders
for each row execute function public.sync_parent_order_from_shop_orders();

create or replace function public.sync_parent_order_from_delivery_task()
returns trigger language plpgsql security definer
set search_path to 'public','pg_temp'
as $function$
begin
  if new.status='picked_up' then update public.orders set order_status='out_for_delivery' where id=new.order_id;
  elsif new.status='delivered' then update public.orders set order_status='delivered' where id=new.order_id;
  elsif new.status='cancelled' then update public.orders set order_status='cancelled' where id=new.order_id;
  end if;
  return new;
end;
$function$;
drop trigger if exists sync_parent_order_from_delivery_task on public.delivery_tasks;
create trigger sync_parent_order_from_delivery_task after update of status on public.delivery_tasks
for each row execute function public.sync_parent_order_from_delivery_task();

-- Trigger-only SECURITY DEFINER functions are not exposed as callable RPC endpoints.
revoke all on function public.protect_shop_order_workflow() from public, anon, authenticated;
revoke all on function public.protect_delivery_task_workflow() from public, anon, authenticated;
revoke all on function public.protect_support_ticket_workflow() from public, anon, authenticated;
revoke all on function public.sync_parent_order_from_shop_orders() from public, anon, authenticated;
revoke all on function public.sync_parent_order_from_delivery_task() from public, anon, authenticated;
