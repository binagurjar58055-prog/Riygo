# RiyGo Jaipur Pilot — Operations Manual

**Version:** 1.0 draft  
**Pilot geography:** Jaipur, Rajasthan; start with one verified Mansarovar service zone.  
**Operating model:** independent local shops sell goods; RiyGo company delivery staff deliver orders.  
**Payment mode at pilot:** COD only. Prepaid stays disabled until payment gateway, webhook, refund and settlement controls pass testing.  
**Approval:** Founder approval and professional review required before live use.

This manual is an operating procedure, not a substitute for legal, tax, employment, food-safety or insurance advice. Do not create fake shops, staff, orders, cash records or compliance evidence.

## 1. Pilot launch gates

A zone may be enabled only when all items are evidenced:
- [ ] Founder has approved the zone, service hours, delivery fee, minimum order (if any), cancellation and refund rules.
- [ ] Each seller has signed the current Seller Partner Agreement and passed identity, premises, bank and applicable tax/licence checks.
- [ ] Every food seller has a verified applicable FSSAI registration/licence; food listings are blocked if expired or unverified.
- [ ] Every live product has correct title, image, category, pack size/unit, price, stock, MRP and legally required packaged-commodity declarations.
- [ ] Company riders have verified engagement status, identity, driving licence, vehicle/insurance documents as applicable, training and emergency contact process.
- [ ] COD collection, rider handover, supervisor count, deposit and ledger matching have been dry-run with test cash.
- [ ] Customer care and Grievance Officer contacts are real, monitored and published after legal review.
- [ ] Terms, Privacy, Cancellation/Return/Refund and delivery disclosures are reviewed and published.
- [ ] Test orders pass from checkout through shop acceptance, packing, rider assignment, pickup OTP, delivery OTP, cash reconciliation and support.
- [ ] Founder signs the go-live approval record.

If any mandatory gate is open, keep the zone disabled and do not accept public orders.

## 2. Shop partner onboarding SOP

### Intake
1. Admin creates an application; seller supplies legal proprietor/entity name, trade name, shop address, owner/contact details, operating hours and authorised contact.
2. Collect only necessary KYC/business documents through the private KYC workflow. Never request Aadhaar/PAN/OTP in public chat or public GitHub.
3. Record seller's legal constitution accurately: individual proprietor, partnership, LLP, company or other.
4. Verify physical shop existence and address; record verification date, verifier and evidence reference.
5. Verify bank account beneficiary name against the seller's legal identity using an approved secure process. Never store internet-banking passwords, card PINs or OTPs.
6. Ask CA-approved GST status and verify GSTIN on the official portal where applicable.
7. For food, verify FSSAI number, business category, validity, premises and activity scope. Block food listing if missing/expired.
8. Obtain signed Seller Partner Agreement, agreed commission schedule, seller invoice responsibility, settlement cycle, COD handover procedure and complaint/return terms.
9. Admin approves only after checklist complete. Seller cannot approve itself or publish products directly.

### Product approval
- Seller submits name, category, description, image, unit, pack size, price, stock, MRP and required statutory declarations.
- Moderator checks photo matches actual product, unit is explicit (g/ml/kg/litre/piece/pack), no prohibited or unsafe product, price/MRP are consistent and expiry/batch data exists where applicable.
- Food and personal-care products receive category-specific checks.
- Product stays unpublished until an authorised admin approves it.
- Every price/stock edit is timestamped and attributable to a seller user.
- Immediately hide recalled, expired, damaged, counterfeit, misleading or untraceable stock.

## 3. Order lifecycle and responsibility

| Stage | Owner | Required control |
|---|---|---|
| Order placed | Customer / system | Service zone active; price and stock validated server-side |
| Shop accepted | Shopkeeper | Confirm stock and preparation estimate |
| Packing | Shopkeeper / store staff | Match item, unit, quantity, substitutions prohibited unless customer consent flow exists |
| Ready | Shopkeeper | Seal/identify order; rider handover ready |
| Rider assigned | Admin / dispatch | Only verified active rider; assignment logged |
| Pickup | Rider + shop | Verify pickup OTP in app; count bags; record discrepancy before leaving |
| Out for delivery | Rider | Customer address/contact used only for this order |
| Delivered | Rider | Verify delivery OTP; capture completion status |
| COD handover | Rider + supervisor/accounts | Count, receipt and reconcile cash against delivered COD order IDs |
| Complaint/refund | Support then Finance | Support investigates; authorised Finance role separately approves and records money movement |

Never mark an order delivered solely because a rider says it is done; use the authorised delivery verification workflow. Never share OTP in a public group or ask customers to send it to an unrelated phone number.

## 4. COD cash control SOP

### At collection
- App displays COD amount and order identifier.
- Rider collects only the displayed amount; no unapproved extra fee or personal UPI transfer.
- Rider records collection against the correct order and retains cash securely.
- If customer cannot pay exact amount, rider follows the published change/failed-delivery process; no off-system settlement.

### At handover
- At shift end or approved cash cut-off, rider and supervisor count cash together.
- Reconciliation sheet includes date, rider ID, order IDs, amount per order, total expected, total received, variance, explanation, supervisor and rider acknowledgement.
- Supervisor issues a numbered receipt or secure in-app acknowledgement.
- Cash is deposited to the designated business account/cash office under the approved procedure; deposit proof is attached to the reconciliation record.
- Accounts matches order-wise expected cash, rider handover and deposit. A mismatch remains open until investigated.
- Never change a database order to “paid” without evidence and authorised reconciliation approval.
- No rider or supervisor can approve their own cash variance.

### Daily close
- Accounts produces: COD delivered not collected; collected but not handed over; handed over but not deposited; deposit unmatched; refunds/returns pending; and variance aging.
- Escalate any unexplained shortage immediately to Admin and founder.
- Keep records according to CA-approved retention schedule.

## 5. Rider safety and service SOP

Before shift:
- Check rider account active, assigned shift, phone battery, vehicle condition and required licence/insurance.
- Confirm emergency contact, helmet/protective equipment and safe route.
- Do not dispatch a rider who is unwell, unlicensed for the vehicle or operating an unsafe vehicle.

During delivery:
- Follow traffic laws; never use the phone while driving.
- Do not carry unauthorised passengers or combine orders contrary to dispatch rules.
- Keep goods upright and separated where needed; preserve food safety and temperature requirements.
- Contact customer only for delivery coordination; do not reuse numbers for marketing.
- Do not photograph people/inside homes unless strictly necessary and authorised.
- Report accident, threat, damaged goods, cash discrepancy or customer safety concern immediately.

After delivery:
- Verify delivery OTP; record failed attempt with reason and support escalation.
- Return undelivered goods to the designated shop/warehouse and obtain handover acknowledgement.
- Complete COD handover and shift close.

## 6. Customer support and refund SOP

1. Ticket gets a unique ID and timestamp.
2. Support verifies customer/order ownership and categorises: missing, wrong, damaged, expired, late, payment/COD, rider conduct, privacy/safety or other.
3. Acknowledge complaint promptly and within legal timelines; keep a written status history.
4. Gather minimum necessary evidence from seller/rider/customer without exposing unrelated personal data.
5. Support may investigate and recommend an outcome but cannot issue money or mark a refund paid.
6. Finance/authorised approver checks policy, order, amount, COD/payment evidence and duplicate-refund risk.
7. Refund execution must use the lawful original payment route or an approved documented COD refund process. Never promise a refund before approval.
8. Record decision, approver, amount, payment reference, timestamp and customer notice.
9. Escalate safety, food contamination, injury, fraud, privacy incident or legal notice immediately to Admin/founder and relevant professional authority.

## 7. Staff access and separation of duties

- Customer: own profile, cart, addresses, orders, tickets and notifications only.
- Shopkeeper: own shop, own products, own shop orders and necessary customer delivery details only.
- Rider: assigned tasks, necessary order details, OTP workflow and own attendance only.
- Support: tickets and communications; no bank payout/refund execution.
- Accounts: finance and reconciliation records; no self-approval of own entries.
- HR: employee records, attendance, leave and recruitment; KYC access only when required and authorised.
- Manager: assigned territory/operational reporting only.
- Admin: shop/product/rider operational approvals and assignments within policy.
- Super Admin: privileged configuration, access review and company-level approval; every sensitive action audited.

Use named accounts, least privilege, MFA where available and immediate access removal on exit. Never share accounts or service-role secrets.

## 8. Daily, weekly and monthly management rhythm

### Daily
- Open-zone staffing and seller availability check.
- Order acceptance, cancellation and fulfilment exceptions.
- Rider safety/availability and unresolved delivery tasks.
- COD collection/handover/deposit reconciliation.
- Support backlog and urgent safety/food complaints.
- Failed login/security alerts and privileged changes.

### Weekly
- Seller stock/price accuracy and licence expiry review.
- Delivery time and failed-attempt analysis by zone.
- Rider incidents, training and cash variances.
- Refund/return aging and repeat complaint analysis.
- Product moderation and customer feedback.
- Backup and role access review exceptions.

### Monthly
- CA-led GST/TCS and books review; match platform statements, seller invoices, returns and COD records.
- Payroll/employee statutory compliance review where applicable.
- Seller settlement statements and unresolved balances.
- Licence/insurance renewal calendar.
- Security access review, incident register and policy version review.
- Founder reviews margin, delivery cost, cancellation, repeat usage and cash variance before expanding zones.

## 9. Starter forms (store privately; do not commit personal data to GitHub)

### Seller approval record
- Application ID:
- Seller legal name / trade name:
- Shop address and map verification date:
- Owner/contact verified by:
- GST status and verification reference:
- FSSAI status / validity (if food):
- Bank beneficiary verification status:
- Signed agreement date:
- Commission/settlement schedule version:
- Approved categories:
- Reviewer / approver / timestamp:
- Open conditions:

### Rider shift and cash close
- Date / shift:
- Rider ID:
- Assigned orders:
- Delivered COD order IDs and total:
- Cash physically counted:
- Cash handed to supervisor:
- Variance and incident reference:
- Deposit reference:
- Rider acknowledgement / supervisor acknowledgement / Accounts approval:

### Pilot incident record
- Incident ID / date / time:
- Type: safety / food / cash / privacy / fraud / service / other
- Order or account reference (minimum necessary):
- Immediate containment:
- Who was notified and when:
- Evidence location (private vault):
- Investigation owner:
- Corrective action and due date:
- Closure approver:

## 10. Pilot metrics and expansion rule

Track actual database-backed values only:
- Orders placed, accepted, fulfilled, cancelled and returned.
- Median and 90th percentile delivery time.
- Shop acceptance and preparation time.
- Rider utilisation and failed delivery rate.
- COD variance and days to deposit.
- Refund/complaint rate and resolution time.
- Product stock accuracy and out-of-stock cancellations.
- Contribution margin per order after delivery and support costs.

Do not create fake dashboard values. Expand from Mansarovar to another Jaipur zone only after the founder reviews a sustained real pilot, seller capacity, rider safety, cash reconciliation and customer support performance.

## 11. Founder approval record

- Pilot zone approved:
- Operating hours:
- Delivery promise:
- Delivery fee / minimum order:
- Seller commission schedule:
- COD cut-off and deposit procedure:
- Support and Grievance Officer:
- CA/legal review references:
- Required licence evidence:
- Founder name/signature/date:
- Go-live decision: HOLD / APPROVED

A “HOLD” decision means the service zone remains disabled and public ordering stays off.
