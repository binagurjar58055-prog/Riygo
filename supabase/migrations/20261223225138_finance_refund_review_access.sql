create policy "finance can read refund requests"
on public.support_tickets
for select
to authenticated
using (
  private.can_manage_finance()
  and subject like 'रिफंड अनुरोध%'
);

create unique index if not exists finance_ledger_support_ticket_refund_unique
on public.finance_ledger (external_reference)
where external_reference like 'support_ticket:%';
