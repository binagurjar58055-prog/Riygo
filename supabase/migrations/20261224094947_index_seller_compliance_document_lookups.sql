create index if not exists seller_compliance_documents_shop_created_idx on public.seller_compliance_documents (shop_id, created_at desc);
create index if not exists seller_compliance_documents_owner_idx on public.seller_compliance_documents (owner_id);
create index if not exists seller_compliance_documents_reviewed_by_idx on public.seller_compliance_documents (reviewed_by) where reviewed_by is not null;
