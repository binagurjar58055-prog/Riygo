drop policy if exists "finance can read refund requests" on public.support_tickets;
create policy "finance can read reviewed refund requests"
on public.support_tickets
for select
to authenticated
using (
  private.can_manage_finance()
  and subject like 'रिफंड अनुरोध%'
  and status in ('resolved','closed')
);

create or replace function private.guard_refund_review_transition()
returns trigger
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  ticket_customer_id uuid;
  ticket_order_id uuid;
  ticket_subject text;
  ticket_status text;
  order_customer_id uuid;
  order_total_paise bigint;
begin
  if tg_op = 'INSERT' then
    if new.created_by is distinct from auth.uid()
       or new.decision <> 'pending'
       or new.reviewed_by is not null
       or new.reviewed_at is not null
       or new.order_id is null then
      raise exception 'Invalid refund review creation';
    end if;
    select t.customer_id, t.order_id, t.subject, t.status
      into ticket_customer_id, ticket_order_id, ticket_subject, ticket_status
      from public.support_tickets t
     where t.id = new.support_ticket_id;
    if not found
       or ticket_subject not like 'रिफंड अनुरोध%'
       or ticket_status not in ('resolved','closed')
       or ticket_customer_id is distinct from new.customer_id
       or ticket_order_id is distinct from new.order_id then
      raise exception 'Refund review must match a Support-reviewed refund request';
    end if;
    select o.customer_id, o.total_paise
      into order_customer_id, order_total_paise
      from public.orders o
     where o.id = new.order_id;
    if not found
       or order_customer_id is distinct from new.customer_id
       or new.proposed_amount_paise > order_total_paise then
      raise exception 'Refund review amount or order owner is invalid';
    end if;
    return new;
  end if;
  if old.decision <> 'pending'
     or new.decision not in ('approved','rejected')
     or new.support_ticket_id is distinct from old.support_ticket_id
     or new.order_id is distinct from old.order_id
     or new.customer_id is distinct from old.customer_id
     or new.proposed_amount_paise is distinct from old.proposed_amount_paise
     or new.created_by is distinct from old.created_by
     or new.created_at is distinct from old.created_at
     or new.reviewed_by is distinct from auth.uid()
     or new.reviewed_at is null then
    raise exception 'Invalid refund review decision transition';
  end if;
  return new;
end;
$$;
