# RiyGo production setup

## What is in this repository
The current web interface is a browser-based demo. Demo data is stored locally in the browser and is not shared between customers, shops, staff, riders, or admins. The role switch is a demo selector, not authentication or access control.

## Database foundation
1. Create a Supabase project in the owner's account.
2. Open SQL Editor and run `supabase/schema.sql`.
3. Configure Auth providers and phone OTP only after the owner selects and funds a provider.
4. Create the first Super Admin securely from the project dashboard. Never allow a public signup to choose an elevated role.
5. Add server-side Edge Functions for merchant approval, order creation, multi-shop splitting, inventory reservation/decrement, rider assignment, OTP verification, payment webhooks, refunds, settlements and audit logging.
6. Add automated tests for role boundaries and order/payment state transitions before production use.

## Required production secrets (never commit these)
- Supabase project URL and anon key: public client configuration.
- Supabase service-role key: server/Edge Function secret only.
- Payment gateway keys and webhook secret: server-side secrets only.
- Maps/GPS and SMS/WhatsApp provider credentials: server-side secrets only.

## Business rules to implement server-side
- Launch geography: Jaipur, beginning with Mansarovar.
- Only Admin-approved shops are discoverable. Membership status is controlled by Admin.
- Customer home can prioritize membership shops; nearby and favorites are separate views.
- RiyGo company riders deliver orders; shops do not self-deliver.
- Multi-shop cart creates one parent order and one shop suborder per shop.
- COD and prepaid are supported only after the real order/payment workflow is configured. Until then, checkout is demo-only.
- Commission, membership charges, delivery charges, settlement cycles, refund policy and taxes must be configured by the owner; do not assume rates.
- GPS, ETA, OTP, SMS, WhatsApp, payments and AI are inactive until a provider is selected, credentials are securely configured, and end-to-end tests pass.

## GitHub Pages
The current Pages workflow failed at **Configure Pages**. GitHub Pages must first be enabled for this repository by its owner in repository Settings → Pages, with the source set to GitHub Actions. Then rerun the workflow from Actions. The deployment is not live until the run reports success and a Pages URL is shown.

## Production readiness checklist
- [ ] Supabase project created and owner-controlled
- [ ] SQL schema applied and policies reviewed
- [ ] Secure server-side order/payment functions implemented and tested
- [ ] Real authentication and role provisioning tested
- [ ] Admin approval and audit trail tested
- [ ] Multi-shop order split and inventory concurrency tested
- [ ] Rider app, assignment, OTP and live location integrated
- [ ] Payment gateway, webhook, COD reconciliation and refunds integrated
- [ ] Privacy policy, terms, cancellation/refund policy and support process published
- [ ] Monitoring, backups, rate limits, abuse protection and incident response configured
- [ ] Android app package built, signed and tested on devices

Do not use this demo to accept real customer payments or promise live deliveries.
