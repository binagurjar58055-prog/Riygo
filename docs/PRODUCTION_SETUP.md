# RiyGo — production readiness and verification

## Current deployment
- Public web/PWA: https://binagurjar58055-prog.github.io/Riygo/
- GitHub repository: binagurjar58055-prog/Riygo
- Supabase project: RiyGo, Mumbai region.
- The latest successful GitHub Pages workflow is required before using the newest frontend.
- This repository currently deploys a responsive web app/PWA. It does not contain a signed native Android APK.

## Verified backend foundation
- Supabase Auth email/password signup and login are connected.
- New users are assigned the customer role by the Auth database trigger. Users cannot self-select elevated roles.
- Profile privilege trigger protects role and active flags; non-Super-Admin admins cannot create or modify a Super Admin.
- Active Super Admin profile exists.
- Tables: profiles, shops, shop_staff, categories, products, favorites, orders, shop_orders, order_items, delivery_tasks, support_tickets, audit_logs.
- RLS is enabled on the public business tables.
- Secure create-order Edge Function is ACTIVE and requires JWT.
- COD order RPC validates product IDs, quantities, active/open approved shops, stock and server-side prices; creates parent and per-shop orders; reserves stock; creates an unassigned delivery task.
- Online payment is rejected by the current Edge Function.
- Shop approval guard, signup profile email trigger and operational RLS policies were corrected.
- Foreign-key indexes were added; multiple permissive policy warnings were consolidated.

## Verified frontend workflows
- Customer account routes to customer storefront.
- Admin/Super Admin routes to Admin workspace.
- Admin shop review and role management are connected to Supabase.
- Merchant product creation, inventory controls and shop-restricted product image uploads to public product-images storage are connected.
- Merchant/store staff shop-order status updates are connected.
- Admin can assign a rider to a delivery task.
- Rider can view and accept assigned tasks.
- Customer order history and support ticket creation are connected.
- Support can view and update tickets.
- Accounts role can read order ledgers.

## Live data state at last verification
| Data | Count |
|---|---:|
| Profiles | 1 |
| Shops | 0 |
| Products | 0 |
| Orders | 0 |
| Delivery tasks | 0 |
| Support tickets | 0 |
| Categories | 11 |

The only profile is the project owner Super Admin. No real merchant, rider, customer order or shop data exists yet. Therefore successful end-to-end checkout, fulfillment and support flows cannot be proven with live business data.

## Known launch blockers
1. **Leaked password protection** is reported disabled by Supabase security checks. Enable it in Supabase Dashboard → Authentication → Settings/Password Security (wording may vary).
2. Email confirmation policy must be reviewed for public signup. The owner's account was individually confirmed; global confirmation settings were not disabled.
3. Add real shops, owner accounts, verified shop addresses, approved inventory, accurate prices and product images.
4. Add a secure delivery OTP service: generate and hash pickup/delivery OTPs server-side, send via an SMS provider, verify server-side, and only then allow delivery completion.
5. Configure a Maps/GPS provider and test rider location updates, route/ETA, background location permissions and customer tracking.
6. Select and configure a payment provider before enabling prepaid; implement signature-verified webhooks, idempotency, refunds and reconciliation.
7. Define and approve commission, membership fee, delivery fee, tax, cancellation, refund and settlement rules.
8. Build HR employee/attendance/payroll data workflows and full HQ/AI management. Current placeholders must not be treated as operational systems.
9. Ask each merchant to upload accurate product photos; the secure product-images bucket is ready. Do not invent branded packshots.
10. Build/sign/test the native Android package if a Play Store APK/AAB is required.
11. Test customer → multi-shop COD order → merchant acceptance/packing → admin rider assignment → rider pickup → OTP-verified delivery → support/refund/accounting on a controlled test dataset.
12. Enable monitoring, backups, rate limits, abuse controls, privacy/terms/refund policies and operational incident response.

## Security notes
- Never place Supabase service-role keys, payment secrets, SMS keys or webhook secrets in index.html, app.js, or GitHub.
- Keep all privileged operations behind RLS and server-side Edge Functions.
- Do not switch online payments on until the provider and webhook tests pass.
- Do not advertise 10–30 minute delivery until live rider capacity and serviceability have been proven in Mansarovar.

## Migrations
The live database was created through Supabase migrations. supabase/schema.sql is the original bootstrap snapshot and is not a safe rerun script for the already-live project. The supplemental SQL in supabase/migrations/20261223_riygo_operational_audit.sql records the additional operational hardening applied during the audit.


## Account isolation hardening (2026-12-23)
- The public Data API no longer grants the `anon` role table, sequence, or function privileges in the public schema. Sign-up/sign-in still uses Supabase Auth; all business data requests require an authenticated session.
- The frontend serializes account-state writes to avoid out-of-order cart snapshots, ignores stale overlapping session/profile loads, and removes duplicate initial session hydration.
- Admin workspace includes a private KYC review queue. KYC documents are exposed only through short-lived signed links after the Admin's authenticated storage policy check.
- Shop approval and privileged staff-role assignment now require a verified KYC record.
- Finance placeholder no longer displays misleading local demo totals.
- Service-worker cache is versioned to refresh the current account-gated application code.

 
## Admin product publication control (2026-12-23)
- New merchant product submissions are stored as inactive and do not appear in the customer catalog.
- A database trigger prevents a shop owner/staff member from publishing or moving another shop's product.
- Admin/Super Admin can review products and explicitly publish or unpublish them.
- Merchant product inventory updates remain separate from publication approval.
- HR/payroll, Area/City Manager and generative AI company-management panels are not yet operational; the UI now identifies these as unavailable rather than displaying demo figures.
- Signed-out page now hides storefront search, location and cart controls and keeps the account panel as the primary screen.

 
## Zero-start role operations (2026-12-23)
- All business and operations tables are created empty; no demo orders, shops, products, employees, attendance, payroll, ledger entries, service zones, or manager assignments are seeded.
- The existing Super Admin login remains intact. Master categories are reference data, not business activity counts.
- Added role-scoped tables and RLS for employee directory, attendance, leave requests, payroll drafts/items, finance ledger, service zones, manager area assignments, support ticket messages, notification inbox, and rider availability.
- Added Admin controls for manager area assignments and inactive-by-default service zones.
- HR can create employee records, activate/deactivate them, record attendance, review leave, and see payroll drafts. Finance can create pending ledger entries, manually reconcile them, and create payroll drafts/line items. No bank payout or salary transfer is represented as completed.
- Support can reply to tickets; customers can reply in their own ticket threads.
- Riders can toggle availability; location is requested only when they choose to become available. OTP-gated pickup/delivery completion remains disabled until a secure OTP provider/workflow is configured.
- Customer checkout reads active Jaipur service zones from the database. Checkout is blocked until a zone is explicitly activated and real approved shops/products are available. COD only; online payments remain disabled.
- Company and manager summaries use live database counts. Unavailable integrations are not simulated.
- Generative AI, SMS OTP, online payment gateway, live delivery tracking, bank payouts, biometric attendance, and Play Store packaging are not connected. Free local FAQ helper remains non-generative.

 
## Free in-app delivery OTP and rider location (2026-12-23)
- When Admin assigns a Rider, the database generates a cryptographically random six-digit pickup OTP. Only a SHA-256 hash is stored in a private, non-API schema; the plaintext is placed in the customer's authenticated in-app notification inbox.
- After pickup OTP verification, the backend generates a separate delivery OTP and notifies the customer in-app. Delivery completion requires the second OTP.
- OTPs expire after 30 minutes and allow at most five attempts per stage. Only the authenticated assigned Rider can submit verification through the JWT-protected Edge Function; its database RPC is executable only by service_role.
- SMS/email delivery OTP is not connected. The zero-cost fallback is the authenticated in-app notification inbox; customer must be able to open RiyGo to view the code.
- Rider location uses browser geolocation only while the Rider has explicitly enabled availability and keeps the app open. It is not background tracking and may stop when the browser/device suspends the page.
- No map SDK or paid location service is used. Do not describe foreground browser location as guaranteed real-time background tracking.

- Admin Operations shows each Rider's last browser-reported coordinates as a Google Maps link when the Rider is available and has granted location permission. This is a last-known foreground location, not continuous background tracking.
