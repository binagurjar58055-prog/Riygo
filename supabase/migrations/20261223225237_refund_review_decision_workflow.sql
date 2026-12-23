create table if not exists public.refund_reviews (
  id uuid primary key default gen_random_uuid(),
  support_ticket_id uuid not null unique references public.support_tickets(id) on delete restrict,
  order_id uuid references public.orders(id) on delete set null,
  customer_id uuid references public.profiles(id) on delete set null,
  proposed_amount_paise bigint not null check (proposed_amount_paise > 0),
  decision text not null default 'pending' check (decision in ('pending','approved','rejected')),
  decision_note text not null default '' check (char_length(decision_note) <= 1000),
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  reviewed_by uuid references public.profiles(id),
  reviewed_at timestamptz
);

alter table public.refund_reviews enable row level security;
revoke all on table public.refund_reviews from anon, authenticated;
grant select, insert, update on table public.refund_reviews to authenticated;

create policy "finance reads refund reviews"
on public.refund_reviews for select to authenticated
using (private.can_manage_finance());

create policy "finance creates refund reviews"
on public.refund_reviews for insert to authenticated
with check (
  private.can_manage_finance()
  and created_by = (select auth.uid())
  and decision = 'pending'
  and reviewed_by is null
  and reviewed_at is null
);

create policy "finance decides pending refund reviews"
on public.refund_reviews for update to authenticated
using (private.can_manage_finance() and decision = 'pending')
with check (
  private.can_manage_finance()
  and decision in ('approved','rejected')
  and reviewed_by = (select auth.uid())
  and reviewed_at is not null
);

create or replace function private.guard_refund_review_transition()
returns trigger
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
begin
  if tg_op = 'INSERT' then
    if new.created_by is distinct from auth.uid()
       or new.decision <> 'pending'
       or new.reviewed_by is not null
       or new.reviewed_at is not null then
      raise exception 'Invalid refund review creation';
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

create trigger guard_refund_review_transition
before insert or update on public.refund_reviews
for each row execute function private.guard_refund_review_transition();

create index if not exists refund_reviews_decision_created_idx
on public.refund_reviews (decision, created_at desc);

drop index if exists public.finance_ledger_support_ticket_refund_unique;
