# RiyGo — Separate Android app builds

The Android workflow creates eight separately named Android debug APKs:

- Customer — `in.riygo.customer`
- Shopkeeper — `in.riygo.shopkeeper`
- Delivery — `in.riygo.delivery`
- Admin — `in.riygo.admin`
- Accounts — `in.riygo.accounts`
- Support — `in.riygo.support`
- HR — `in.riygo.hr`
- Manager — `in.riygo.manager`

Each APK is a separate Capacitor Android package with its own application ID and launcher name. They open the RiyGo hosted application with a role-specific app marker. The signed-in Supabase profile remains the authority for the actual role and data access; the app marker is not an authorization mechanism. Database RLS and backend checks remain the security boundary.

Builds use GitHub Actions and the existing Capacitor dependencies. No paid build provider or automatic paid upgrade is configured. GitHub Actions usage limits still apply to the repository/account.

These are debug/testing APKs, not Play Store release builds. They load the hosted RiyGo site and therefore need an internet connection. The eight separate app packages do not yet mean eight independent feature implementations: some operational panels (HR, Accounts settlement, Manager) remain incomplete as documented in the production setup.
