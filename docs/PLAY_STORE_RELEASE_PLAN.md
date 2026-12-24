# RiyGo Google Play release preparation

**Status: NOT READY FOR PRODUCTION SUBMISSION.** This document is a preparation plan, not evidence of Play Console approval or a published app.

## Recommended publishing strategy

Publish one public customer app first: **RiyGo – Local Shopping**. Keep Shopkeeper, Delivery, Support, Accounts, HR, Manager, Admin and Super Admin as authenticated operational portals for now. Do not submit nine thin role wrappers as nine public consumer apps.

Why: the current Android builds are Capacitor WebView wrappers around the same hosted RiyGo web app/backend. Google Play's Repetitive Content policy warns against multiple apps with highly similar functionality/content/UX, and its functionality policy requires stable, meaningful app utility. A web wrapper must also offer a genuinely useful, reliable app experience; a wrapper alone does not guarantee approval. See the official policy links below.

## Current verified engineering state

- Repository: https://github.com/binagurjar58055-prog/Riygo
- Customer web entry: https://binagurjar58055-prog.github.io/Riygo/
- Android workflow: `.github/workflows/android-apps.yml`
- Current workflow run inspected: https://github.com/binagurjar58055-prog/Riygo/actions/runs/51568208522
- In that run, Customer, Shopkeeper, Delivery, Support, Accounts, HR, Admin and Super Admin debug APK jobs succeeded. Manager initially failed because Maven Central returned HTTP 429 rate limits; a retry was queued. A retry is not a signed production build.
- These APKs are debug/test artifacts, not Play Store-ready signed Android App Bundles (AABs).
- Current live backend has no real shops, products, orders, employees or active service zones. Real customer checkout/delivery is therefore not ready.
- Prepaid payments, real SMS/WhatsApp OTP and push notifications are not connected.
- No production signing keystore or Play Console publishing setup has been confirmed.

## Customer app store-listing draft (do not publish until product is launch-ready)

**App name:** RiyGo – Local Shopping

**Short description (draft):** Shop from nearby local stores in Jaipur and get everyday essentials delivered to your home.

**Full description (draft; publish only after the described features are actually available):**

RiyGo brings neighbourhood shopping together in one place. Discover products from participating local shops in your service area, place an order, and follow its progress from your account.

- Browse participating nearby stores and their available products.
- Search everyday essentials by product or category.
- Review item prices and availability before checkout.
- Choose from payment methods actually enabled in your service area.
- View your order history and order status.
- Contact RiyGo support for help with an order.

RiyGo is launching in selected Jaipur service areas first. Store availability, product selection, delivery coverage and delivery times depend on participating shops and your address.

**Important:** Do not claim 10–30 minute delivery, online payment, live GPS, SMS OTP, refunds, or broad Jaipur coverage until those capabilities are connected and proven in production. Do not upload screenshots containing demo data or screens that are not functional.

## Release gates

### Product and operations
- [ ] Customer storefront is complete, polished and usable on supported Android devices.
- [ ] At least one real shop is approved, with real products, prices, stock, images and seller compliance evidence.
- [ ] Real service-zone boundaries and operating hours are configured and tested.
- [ ] End-to-end test: customer signup → browse → COD order → shop acceptance/packing → rider assignment → pickup OTP → delivery OTP → order completion.
- [ ] Cancellation, refund request, support escalation, COD cash handover and stock rollback are tested.
- [ ] No test/demo records or misleading sample metrics appear to customers.

### Android engineering
- [ ] Build a release AAB (not debug APK) for the chosen customer package.
- [ ] Confirm unique, permanent applicationId/package name and incrementing versionCode.
- [ ] Confirm current Google Play target API requirement at submission time.
- [ ] Configure Play App Signing and a protected upload key. Never commit a keystore or passwords to Git.
- [ ] Test release build on multiple physical Android devices and network conditions.
- [ ] Validate app startup, back navigation, external links, permissions, privacy controls and crash-free behaviour.
- [ ] Add Digital Asset Links only if using a Trusted Web Activity; decide whether a full Capacitor native app or TWA is the better supported architecture.

### Store and policy
- [ ] Play Console developer account verified and app created by the account owner.
- [ ] Unique package name; accurate app name, description, icon, feature graphic and screenshots.
- [ ] Public privacy policy URL and accurate Data safety declaration.
- [ ] Complete app access instructions and reviewer credentials if login is required.
- [ ] Complete content rating, target audience, ads, permissions and financial-feature declarations as applicable.
- [ ] Ensure all listing claims match the actual released build.
- [ ] Review Google Play repetitive-content, minimum-functionality, webview and user-data policies before submission.
- [ ] Complete the required testing track and production-access process for the developer-account type.

## Google Play account testing note

For personal developer accounts created after 13 November 2023, Google currently requires a closed test with at least 12 testers opted in continuously for at least 14 days before applying for production access. Other account types may have different requirements. Check the Play Console dashboard and current Help Center rules for the actual account.

## Official Google references

- [Create and set up an app](https://support.google.com/googleplay/android-developer/answer/9859152)
- [New personal account testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Developer Program Policy – repetitive content, webviews and functionality](https://support.google.com/googleplay/android-developer/answer/18977446)
- [Prepare and roll out a release](https://support.google.com/googleplay/android-developer/answer/9859348)
- [Best practices for white-label developers](https://support.google.com/googleplay/android-developer/answer/15884185)

## Owner-only steps (do not automate without the owner's action)

- Create/verify the Play Console developer account and complete identity/payment steps.
- Keep the upload signing key in a secure owner-controlled location and configure GitHub secrets only after reviewing the exact workflow.
- Provide real reviewer test accounts through Play Console's secure app-access section; never send passwords or OTPs in chat.
- Review the final listing, declarations, privacy policy and rollout countries, then personally submit and approve publication.

**No app has been submitted or published by this preparation document.**
