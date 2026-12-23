# RiyGo — Free-first external services

RiyGo follows the owner's instruction: use free/local options first, never enable a paid service or automatic upgrade without explicit approval.

| Area | Current / free-first choice | What is still needed |
|---|---|---|
| Hosting | GitHub Pages (public repository) | Free hosted build quotas and availability apply. |
| Android build | GitHub Actions + Capacitor; debug APK artifact | Complete the first build; Play Store release signing and Google Play developer registration are separate. |
| Backend / database | Existing Supabase Free project | Free tier has limits and may pause after inactivity. Monitor quota; never auto-upgrade. |
| Login | Supabase email/password and email verification | Default email delivery has limits; custom SMTP needs a provider account and secret. |
| Password breach screening | Browser-side Have I Been Pwned range API (free k-anonymity) + 12-character complexity rule | Best-effort client check only; cannot replace Supabase's server-side Pro-only leaked-password protection. |
| OTP | Pickup/delivery OTP in the customer's in-app inbox | SMS/WhatsApp OTP needs an external provider and is not active. |
| Payment | COD only | Prepaid gateway, refunds and settlements remain off until a provider account, keys, webhook verification and explicit go-live approval exist. |
| Maps / rider GPS | Browser geolocation while rider app stays open; external map links | No paid Maps SDK. Background tracking and live customer map are not active. |
| Product / KYC files | Existing Supabase Storage buckets | Free storage and bandwidth limits apply; compress photos and do not upload oversized files. |
| Notifications | In-app notification inbox | Web push needs VAPID keys and a tested delivery endpoint; SMS/push provider is not connected. |
| AI | Local role-based FAQ rules | Not generative AI. No paid model/API is connected. |
| Images | Merchant uploads real product images to existing storage | No paid image CDN or AI image-generation API is connected. |

## Free-tier limits and stop behavior

- Supabase Free currently includes 500 MB database, 1 GB file storage, 50,000 monthly active users and 5 GB egress; inactive projects may pause. Verify the live pricing page before launch because quotas can change.
- If any free quota is reached, stop the affected feature or use a safe fallback. Do not upgrade, bill a card, or switch to a paid provider automatically.
- Third-party free tiers can change, impose rate limits, require account verification or restrict commercial use. Check their terms and limits before connecting.
- Never paste service-role keys, payment secrets, SMTP passwords, signing keystores or private VAPID keys into source code or public GitHub files.

## Android APK scope

The GitHub workflow creates a debug APK that opens the live RiyGo website in an Android wrapper. It needs an internet connection and does not make the entire application native or fully offline. The first workflow must finish successfully and upload the APK artifact before it can be installed. A Play Store release requires a protected release-signing process and Google Play developer account; no such paid registration or release has been made.
