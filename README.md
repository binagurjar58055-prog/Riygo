# RiyGo

**हर जरूरत, आपके पास!**  
स्थानीय दुकानों से भी अब घर बैठे खरीदारी।

RiyGo is a Jaipur-first local-shop quick-commerce web app/PWA. The current deployment is a working development build connected to Supabase; it is **not yet production-ready for public orders**.

## Implemented and connected
- Responsive Hindi-first customer storefront and installable PWA shell.
- Supabase email/password signup and login.
- Automatic customer profile creation with email.
- Server-side role assignment: public signup always creates a customer; privileged roles require Admin.
- Role-specific routing for Customer, Shopkeeper, Store Staff, Rider, Support, Accounts, HR, Manager, Admin and Super Admin.
- Public Careers portal with employee applications, private document uploads, HR review and separate Admin role activation.
- Admin shop approval and membership controls.
- Merchant product creation, inventory adjustment, product visibility, shop-order status updates and restricted product-image uploads.
- Store staff assignment and packing status updates.
- Admin rider assignment; riders can view and accept assigned delivery tasks.
- Customer order history and database-backed support tickets.
- Support staff ticket status handling and Accounts read-only order ledger.
- Secure COD order Edge Function with server-side price/stock validation and multi-shop order splitting.
- RLS policies and database audit hardening.

## Not yet live / launch blockers
- Production shops and products: database currently has no real shops or products.
- Pickup/delivery OTP generation and verification work through the authenticated in-app inbox; SMS/WhatsApp OTP delivery, customer live GPS/map tracking, background tracking and rider navigation are not connected.
- Online payments and signed payment webhooks are not connected. Refund requests and support/finance review exist, but actual refund transfers, seller payouts and bank settlements are not connected. COD reconciliation summaries are manual and are not bank reconciliation.
- Full HR employee self-service, welfare/insurance claims, recognition and payroll processing are still incomplete; the current HR portal has basic employee records, attendance, leave and recruitment review.
- AI Company Manager automation and full HQ reporting are not yet operational.
- Customer phone OTP, WhatsApp notifications and provider integrations.
- Android apps: GitHub Actions builds nine role-specific **debug APKs** as Capacitor WebView wrappers. They are for testing only, not signed production releases; role portals have separate entry URLs but still share one web application/backend.
- Product image upload/storage is connected for merchant uploads; real product photos still need to be added by shops.
- End-to-end test with real merchant, rider, customer and a test order.

## Safety
- Do not accept real payments or promise delivery times until the provider integrations and operational tests pass.
- The service-role key must remain only in Supabase Edge Function secrets. Never put it in this repository or the browser.
- Online payment is deliberately disabled; COD is the only order method accepted by the current order function.
- The database has no real shops, products, orders, delivery tasks, employees or active service zones yet; operational data must be added and verified before accepting orders.

## Deploy
GitHub Actions deploys the site to GitHub Pages on pushes to main. Check the latest Actions run before assuming a deployment is live.

## Company setup and launch plan

- Full company structure, Jaipur pilot operations, legal/tax/FSSAI/consumer/privacy compliance and go-live checklist: [docs/RIYGO_COMPANY_SETUP_MASTER.md](docs/RIYGO_COMPANY_SETUP_MASTER.md).
- Jaipur pilot shop onboarding, rider safety, order lifecycle, COD cash controls, support/refund SOP and management rhythm: [docs/RIYGO_JAIPUR_PILOT_OPERATIONS_MANUAL.md](docs/RIYGO_JAIPUR_PILOT_OPERATIONS_MANUAL.md).
- Current technical and production-readiness status: [docs/PRODUCTION_SETUP.md](docs/PRODUCTION_SETUP.md).
- Google Play publishing strategy, listing draft and release gates: [docs/PLAY_STORE_RELEASE_PLAN.md](docs/PLAY_STORE_RELEASE_PLAN.md).
- Unpublished customer, seller, rider, privacy and refund policy templates: [docs/legal/RIYGO_LEGAL_POLICY_DRAFTS.md](docs/legal/RIYGO_LEGAL_POLICY_DRAFTS.md).

## Project files
- index.html, styles.css, app.js: web/PWA client.
- supabase/schema.sql: original bootstrap snapshot; do not rerun against the live database.
- supabase/migrations/20261223_riygo_operational_audit.sql: supplemental hardening/operations migration already applied to the live project.
- docs/PRODUCTION_SETUP.md: current status and remaining launch checklist.

## Account security and persistence

- RiyGo is account-first: customer, shop, staff, rider, support and admin work areas remain locked until a permanent Supabase account is signed in.
- New accounts use a required name, email and password. Email confirmation is required before first sign-in; the same email/password is used for later logins. Duplicate email identities are handled by Supabase Auth.
- Signing out does not delete the account, profile, orders, support tickets, favorites, KYC record or uploaded KYC document.
- Each signed-in user has a private `account_state` row for cart and delivery address. RLS restricts it to that account.
- KYC records are stored in `kyc_records`; document files are in the private `kyc-documents` Storage bucket (5 MB max). The account owner and authorized administrators can access the records/documents.
- Password reset is available from the login screen.
- Phone number is saved as profile/KYC information. SMS/phone OTP verification is not active until an SMS provider is configured.
- Never put a Supabase service-role key in the browser. The site uses only the publishable key.

## Free local-first Smart Sahayak

- A role-aware in-app help panel answers common customer, merchant, rider and admin workflow questions using local rules/FAQ content.
- It makes no external AI/API calls and has no model subscription or token cost. It is a guided help assistant, **not a generative AI model**; unknown questions are directed to support.
- A future hosted/free-tier AI model can be evaluated separately after checking provider limits, privacy, reliability and any upgrade charges. No paid provider is enabled.

## Product moderation and role panel status
- New merchant products require Admin/Super Admin publication approval before appearing in the customer catalog.
- Merchant accounts cannot self-publish products; a database trigger enforces this server-side.
- HR/payroll, Area/City Manager and generative AI company-management modules remain clearly marked as not operational; no demo metrics are presented as live data.
- Signed-out users see the account-first screen.

## Operations modules
RiyGo starts with empty operational records. Customer, merchant, store staff, rider, support, finance, HR, manager and admin dashboards use role-scoped database records. No demo business data is seeded. COD checkout is guarded by an explicitly active service zone and real approved products/shops. Online payments, SMS OTP, bank payouts and generative AI are not enabled.

Delivery operations now include separate pickup and delivery OTPs delivered through the customer's in-app notification inbox. OTP hashes are stored in a private schema; verification runs through a JWT-protected Edge Function. Rider geolocation updates only while availability is enabled and the app remains open.

## Free Android APK build

- GitHub Actions workflow `.github/workflows/android-apps.yml` builds nine installable Android **debug APKs** (Customer, Shopkeeper, Delivery, Support, Accounts, HR, Manager, Admin and Super Admin) using pinned Capacitor packages and the free GitHub-hosted runner.
- Run it from GitHub Actions → Build RiyGo Android APK → Run workflow. Download `RiyGo-Android-debug-APK` from the completed run's Artifacts.
- The APK is a lightweight Android wrapper that opens the live RiyGo PWA at the GitHub Pages URL. Internet is required; it is not an offline-native rewrite.
- A debug APK can be installed for testing. A Play Store release still needs a properly protected signing key, Digital Asset Links / TWA decision, store listing and Google Play developer registration (which is paid by Google). Do not publish the debug APK as a production release.

## Free leaked-password screening

- Signup now checks password strength locally (12+ characters with lowercase, uppercase, digit and symbol) and checks the password against the free Have I Been Pwned Pwned Passwords range API using k-anonymity: only the first five SHA-1 hash characters are sent, never the password itself.
- This is a best-effort browser-side screening step. If that free service is unreachable, signup continues with a warning; users must still choose a unique password. This does **not** replace Supabase server-side leaked-password protection or prevent a modified client from bypassing the check.
- Supabase documents leaked-password protection as Pro+ only. No paid upgrade was made.

## Customer storefront availability cues

- Customer product cards now clearly label items with zero or unavailable stock and disable their add-to-cart control. The checkout stock recheck remains in place, so the storefront cue is not treated as a substitute for the server-side stock validation.
- Order detail labels for shop progress and COD payment states are localized in Hindi. Live GPS tracking is still not claimed or displayed.
