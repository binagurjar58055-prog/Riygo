# RiyGo — Production readiness and company setup

## Current deployment and services
- Public web/PWA: https://binagurjar58055-prog.github.io/Riygo/
- Repository: https://github.com/binagurjar58055-prog/Riygo
- Backend: Supabase project RiyGo, Mumbai region, status ACTIVE_HEALTHY.
- GitHub Pages deployment verified successful on 24 Dec 2026; the latest release workflow is tracked in GitHub Actions. The role-portal HTML files were refreshed to load the current `app.js?v=20261224-23` and `sw.js?v=20261224-05` bundles, and release smoke tests now assert this for all nine role portals.
- Database migrations include the company role workflows, recruitment, refund-review controls and consolidated SELECT policies.
- Supabase security/performance/health checks last returned only the Pro-tier leaked-password-protection warning; multiple-permissive-policy warnings were removed by the 2026-12-24 policy consolidation migration.

## Implemented foundation
- Supabase email/password authentication; public signups receive customer role only.
- Separate role entry URLs for Customer, Shopkeeper, Delivery, Admin, Super Admin, Accounts, Support, HR, Manager and Careers.
- Server-side role checks, RLS and private document storage.
- Admin shop approval, product publication controls and merchant inventory.
- Seller compliance application fields, private supporting-document uploads, owner status view and Admin evidence review (not yet field-tested with a real seller).
- Secure COD order creation, multi-shop order split, stock reservation and service-zone checks.
- Customer order timeline, support tickets, refund/return request submission.
- Support review queue and Finance access only to reviewed refund requests.
- Pickup and delivery OTP hashes in private schema; JWT-protected Rider verification; customer receives OTP in in-app inbox.
- Recruitment applications, private employee documents, HR review, employee self-service, attendance and leave.
- Finance pending ledger entries, manual reconciliation and payroll drafts only.

## Company compliance data foundation
- `company_public_profile` is a public-read, Super-Admin-write singleton table for legal identity, office addresses, customer-care/Grievance Officer details, CIN/GSTIN/FSSAI identifiers, policy URLs, ranking disclosure and annual dark-pattern audit evidence.
- Only the RiyGo brand and current website URL are prefilled. Legal name, registered address, phone/email, grievance officer and registrations remain blank until owner-supplied details are verified.
- Shop records include seller legal name/contact/website, seller-declared business-registration type, Admin-verified compliance status, GSTIN, Udyam and FSSAI licence/expiry fields. The seller application forms now collect these details and allow one supporting PDF/JPG/PNG/WebP document up to 5 MB. Documents are stored in a private `seller-compliance-documents` bucket; `seller_compliance_documents` has owner/admin RLS, Admin-only review updates, short-lived signed links, and indexed shop/owner/reviewer references. The Shopkeeper application view shows review status and permits additional/corrected evidence uploads until the shop compliance status is verified. Admin/Super Admin have a seller compliance review panel to view documents, mark evidence verified/rejected, and explicitly verify the shop compliance status after at least one document is verified. Self-declaration does not automatically verify a seller. This workflow is implemented but has not yet been exercised with a real seller account/document.

## Actual data state
At the latest operational data check on 24 Dec 2026, the database had 2 profiles and 11 reference categories, but 0 shops, products, orders, delivery tasks, employees or seller compliance documents, and 0 active service zones. The project therefore has no operating marketplace data or active checkout zone yet. A successful code deployment does not prove the end-to-end business process.

## Current limitations / launch blockers
1. The role portals are separate entry URLs and separate Android package builds, but the web UI still shares one application shell and backend. Role access is checked against the signed-in Supabase profile and backend RLS; this is not yet nine independently developed web applications.
2. Android Actions successfully built nine role-specific debug APKs in [run 51559636600](https://github.com/binagurjar58055-prog/Riygo/actions/runs/51559636600): Customer, Shopkeeper, Delivery, Support, Accounts, HR, Manager, Admin and Super Admin. They are Capacitor WebView wrappers pointing to the hosted RiyGo website, require internet, and are not signed production releases. Do not publish debug APKs as production APKs. A fresh build for the refreshed portal bundle is triggered by the latest source commit and must pass before distributing these artifacts.
3. The customer storefront still needs final production UX, real seller catalogue, approved product photos and inventory.
4. Only COD is enabled. No payment gateway or signed payment webhook is connected. Refund requests and support/finance review exist, but no actual refund transfer, seller payout or bank settlement is performed.
5. Pickup/delivery OTP generation and verification are implemented; OTP is shown in the customer's authenticated in-app inbox. SMS/WhatsApp delivery and web push are not connected.
6. Rider location is foreground-only while the app remains open; background tracking, route navigation and customer live-map tracking are not available.
7. Finance is a draft/manual ledger workflow; HR/payroll and Manager/HQ automation are partial. No bank payout or salary transfer is performed.
8. No real customer → merchant → company rider → OTP delivery → support/refund → finance end-to-end trial has been completed. COD reconciliation summaries exist, but they are not bank settlement or proof of cash reconciliation.
9. The Supabase leaked-password-protection advisor remains warning-level because the feature is Pro-tier. No paid upgrade was made; local password screening is best-effort and is not a server-side replacement.
10. No legal entity registration, GST/FSSAI approvals, seller licences, bank account, statutory appointments or public legal disclosures have been confirmed in this project.

## Company and legal setup
Read [RIYGO_COMPANY_SETUP_MASTER.md](RIYGO_COMPANY_SETUP_MASTER.md) for the Jaipur pilot operating model, company departments, marketplace tax and compliance checklist, privacy/security controls and launch gates.

The founder has confirmed single ownership, no business partner and no available/willing OPC nominee. Accordingly, OPC incorporation is on hold; do not invent a nominee or submit an OPC application without prior written consent. The current route to evaluate with a practising CA is sole proprietorship (one owner, but not a separate incorporated company and with personal liability). Before filing, validate the marketplace's GST/ECO/TCS, invoicing, seller settlement, Rajasthan local registrations, FSSAI and Legal Metrology obligations. Udyam/MSME registration, if eligible, is free on the official government portal but does not replace incorporation or sector registrations. The software cannot complete government filings, open a bank account or obtain GSTIN/FSSAI/trademark approval without verified owner choices, documents, signatures/OTP, fees and official processing. No such legal registrations have been filed or verified for RiyGo.

Important date: the Consumer Protection (E-Commerce) Amendment Rules, 2026 are notified to commence on 1 January 2027. RiyGo must update its legal disclosures, seller details, sponsored listing labels, prior-price disclosures, invoice seller name, ranking explanation and annual dark-pattern self-audit before that date.

## Free-first / no-spend guardrail
- GitHub Pages and GitHub Actions are used for hosting/build automation.
- Existing Supabase Free project is used; monitor quotas and never auto-upgrade.
- No payment, SMS, maps, AI or paid storage provider is enabled.
- Do not incur any charge, upgrade a plan, or activate a paid integration without explicit owner approval.

## Security
- Never place Supabase service-role/secret keys, payment credentials, SMTP passwords, SMS keys, VAPID private keys or Android signing keys in browser code or public GitHub.
- Privileged database operations remain behind RLS or authenticated Edge Functions.
- KYC and employee documents stay in private storage with role checks.
- Keep production secrets in provider secret stores only.
- Test backup restoration and incident response before accepting real customer data.

## Launch gate checklist
- [ ] Entity/name/ownership and registered office approved; incorporation and PAN/TAN verified if a company is chosen.
- [ ] Business bank account and authorised signatories verified.
- [ ] CA-approved GST/ECO/TCS/invoice and seller settlement process.
- [ ] FSSAI platform/seller applicability and seller licences verified for food items.
- [ ] Legal Metrology product declarations, MRP, unit price, expiry and recall workflow.
- [ ] Terms, privacy, delivery, cancellation, return/refund, seller and grievance policies published with real contact details.
- [ ] Grievance Officer appointed; 48-hour acknowledgement and one-month resolution monitored.
- [ ] 2027 E-Commerce Amendment Rules implemented before 1 January 2027.
- [ ] Real shops, owners, approved products, service zones, staff and company riders onboarded.
- [ ] COD cash collection, rider handover, seller payable and daily reconciliation tested.
- [ ] Refund authorisation and actual payment route tested.
- [ ] End-to-end pilot passed in Mansarovar with real controlled test orders.
- [ ] Android artifacts, signing, privacy policy and Play Store requirements completed if distribution is approved.
- [ ] Security review, backups, monitoring, rate limits, privacy review and incident plan passed.
- [ ] Founder approves go-live after reviewing risks and costs.


## Deployment retry note — 24 Dec 2026
The retry of Pages run `51556695834` passed JavaScript validation and release smoke tests and uploaded the site artifact, but GitHub Pages deployment then failed because retrying the same workflow run left two artifacts named `github-pages` in that run. This is a GitHub Actions artifact-selection issue, not an application syntax or smoke-test failure. A fresh workflow run from a new commit was created as run [51557258904](https://github.com/binagurjar58055-prog/Riygo/actions/runs/51557258904), commit `ccf48fe1f6505dcfe8192589ad61d6538cb1a1ae`. It passed all JavaScript checks and release smoke tests, found exactly one Pages artifact, and GitHub reported the deployment successful on 24 Dec 2026. The public deployment is now updated to this commit.


## Verified status — 26 Dec 2026
- Source commit: `384263ecbd2b527bf2432cf51f749a01c775e42e`.
- GitHub Pages run [51853809367](https://github.com/binagurjar58055-prog/Riygo/actions/runs/51853809367) completed successfully.
- Android build run [51853809385](https://github.com/binagurjar58055-prog/Riygo/actions/runs/51853809385) completed successfully; all nine role APK jobs passed.
- The nine APKs are GitHub Actions artifacts, not signed production releases. They expire on 24–25 Jan 2027; download and test them before expiry.
- Read-only database verification on 26 Dec 2026: 3 profiles; 0 shops, products, orders, delivery tasks, employees, service zones, support tickets, finance entries and employee applications. Do not enable public ordering until real operations are onboarded and end-to-end tested.
- Remaining blockers are unchanged: distinct independently developed web frontends (current portals still share `app.js` and one backend), signed release APKs, real seller/staff onboarding, payment gateway/prepaid, external messaging/push, background location, real finance settlement/payroll transfer, legal registrations and owner-approved launch.
