const fs = require('node:fs');
const assert = require('node:assert/strict');

const app = fs.readFileSync('app.js', 'utf8');
const html = fs.readFileSync('index.html', 'utf8');
const workflow = fs.readFileSync('.github/workflows/android-apps.yml', 'utf8');
const schema = fs.readFileSync('supabase/schema.sql', 'utf8');
const roles = ['customer','shopkeeper','delivery','admin','superadmin','accounts','support','hr','manager'];
const portalPaths = {
  customer: 'customer',
  shopkeeper: 'shopkeeper',
  delivery: 'delivery',
  admin: 'admin',
  superadmin: 'super-admin',
  accounts: 'accounts',
  support: 'support',
  hr: 'hr',
  manager: 'manager'
};

// Every role portal is a standalone page with its own role marker and shared secured app shell.
for (const role of roles) {
  const portalPath = 'portals/' + portalPaths[role] + '/index.html';
  assert.ok(fs.existsSync(portalPath), 'Missing portal entry: ' + portalPath);
  const portal = fs.readFileSync(portalPath, 'utf8');
  assert.match(portal, /<base href="\.\.\/\.\.\/">/, 'Portal must resolve shared app assets from the site root: ' + role);
  assert.ok(portal.includes('p.set("riygoApp","' + role + '")'), 'Portal must activate only its intended role: ' + role);
  assert.match(portal, /id="accountPanel"/, 'Portal must contain its own login shell: ' + role);
  assert.match(portal, /id="workspace"/, 'Portal must contain its own role workspace mount: ' + role);
  assert.doesNotMatch(portal, /<iframe/, 'Role portal must not be an iframe wrapper: ' + role);
  assert.match(workflow, new RegExp('id: ' + role + '\\b'), 'APK workflow missing ' + role);
  assert.ok(app.includes(role + ':'), 'Role access mapping missing ' + role);
}

assert.match(app, /get\('riygoApp'\)\|\|'customer'/, 'Main RiyGo website must default to the Customer app and reject staff roles');

// The app marker is only a routing hint; the authenticated profile role is the authority.
assert.match(app, /function appRoleAllowed\(role\)/, 'Authenticated role gate missing');
assert.match(app, /const portalStaffLogin=!!requestedAppRole&&requestedAppRole!=='customer'/, 'Staff portals must require an existing authorized staff login');
assert.match(app, /riygo-role-portal-style/, 'Staff portal must hide customer shopping UI');
assert.match(app, /#customerArea,body\[data-portal-role\]:not\(\[data-portal-role=shopkeeper\]\) #kycArea/, 'Staff portals must hide customer shopping while Shopkeeper applicants retain KYC access');
assert.match(app, /पोर्टल लॉगिन/, 'Staff portals must display a role-specific login title');
assert.match(app, /shopkeeperApplicantPortal/, 'Shopkeeper portal must allow controlled applicant onboarding');
assert.match(schema, /create policy "shop owner create application" on public\.shops for insert with check \(owner_id=auth\.uid\(\) and approved=false and membership_active=false\)/, 'Shopkeeper application must rely on pending-only owner RLS policy');
assert.match(app, /approved:false,membership_active:false,is_open:false/, 'Shopkeeper self-application must never self-approve or activate membership');
assert.match(app, /shopkeeper:\['merchant','customer'\]/, 'Shopkeeper portal must allow customer-role applicants before approval');
assert.match(app, /function applyAuthFormMode\(\)/, 'Login-first and explicit registration mode must be present');
assert.match(app, /if\(\$\('authSwitch'\)\)\$\('authSwitch'\)\.hidden=portalStaffLogin&&!canApply/, 'Only customer, Shopkeeper applicant, and Careers applicant portals may switch to registration');
assert.match(app, /authFormMode='login';applyAuthFormMode\(\)/, 'Returning users must see login first');
assert.match(app, /if\(\$\('authReset'\)\)\$\('authReset'\)\.hidden=false/, 'Staff users must retain password recovery');
assert.match(app, /केवल पहले से स्वीकृत और अधिकृत अकाउंट से लॉगिन करें/, 'Staff login must explain approval-only access');
assert.match(app, /admin:\['admin'\]/, 'Admin app must not admit Super Admin');
assert.match(app, /superadmin:\['super_admin'\]/, 'Super Admin app must require super_admin');
assert.match(app, /if\(role==='area_manager'\|\|role==='city_manager'\)\{host\.innerHTML=[\s\S]*?return\}const results=/, 'Area/City managers must not receive unfiltered company-wide counts or service zones');
assert.match(app, /if\(!appRoleAllowed\(profile\.role\|\|'customer'\)\)/, 'Profile-role authorization check missing');
assert.match(app, /renderRole\(\);loadMyNotifications\(\);if\(authRole!=='customer'\)loadMyWorkforcePanel\(\)/, 'Every signed-in role must receive its own inbox, and staff roles must receive employee self-service');
assert.match(app, /function setupStaffNavigation\(role\)/, 'Role-specific staff navigation missing');
assert.match(app, /else setupStaffNavigation\(r\)/, 'Non-admin staff portals must initialize their own menu');
assert.match(app, /merchant:\[\['overview'/, 'Shopkeeper menu must include store overview');
assert.match(app, /rider:\[\['tasks'/, 'Delivery menu must include assigned tasks');
assert.match(app, /support:\[\['tickets'/, 'Support menu must include tickets');
assert.match(app, /accounts:\[\['ledger'/, 'Accounts menu must include finance ledger');
assert.match(app, /hr:\[\['overview'/, 'HR menu must include workforce dashboard');
assert.match(app, /area_manager:\[\['operations'/, 'Manager menu must include area operations');
const authStart = app.indexOf('async function showAuth(user){');
const roleCheckStart = app.indexOf("const {data:profile,error:profileError}=await sb.from('profiles')", authStart);
const dashboardUnlock = app.indexOf("if(main)main.classList.remove('auth-locked')", authStart);
assert.ok(authStart >= 0 && roleCheckStart > authStart, 'Auth handler and profile role lookup must exist');
assert.ok(app.indexOf("$('workspace').classList.add('hide')", authStart) < roleCheckStart, 'Previous dashboard must be hidden before loading a new account role');
assert.ok(app.indexOf("out.textContent='आपकी भूमिका और अनुमति जाँची जा रही है…'", authStart) < roleCheckStart, 'Role verification state must be shown before profile lookup');
assert.ok(app.indexOf('activeUserId=user.id;authRole=profile.role', authStart) > roleCheckStart, 'Active user context must be assigned only after profile verification');
assert.ok(dashboardUnlock > roleCheckStart, 'Dashboard may unlock only after profile and account state checks');
const inactiveAccountBranch = app.match(/if\(profile\.active===false\)\{([\s\S]*?)return\}/)?.[1] || '';
assert.match(inactiveAccountBranch, /authSignup.*hidden=true/, 'Inactive accounts must not be able to sign up from an authenticated session');
assert.match(inactiveAccountBranch, /authLogin.*hidden=true/, 'Inactive accounts must not see the login form while their session is active');
assert.match(inactiveAccountBranch, /authLogout.*hidden=false/, 'Inactive accounts must retain a visible logout action');
assert.match(app, /async function checkout\(\)[\s\S]*?if\(!sb\)/, 'Checkout must require backend');
assert.match(app, /if\(db\.cart\.some\(x=>!x\.live\)\)/, 'Demo/local products must never be submitted as real orders');
assert.match(app, /create-order/, 'Secure order Edge Function call missing');
assert.match(app, /verify-delivery-otp/, 'Delivery OTP verification integration missing');
assert.match(app, /रिफंड \/ वापसी समीक्षा/, 'Support must have a dedicated refund and return review queue');
assert.match(app, /Finance भुगतान स्वीकृति अलग प्रक्रिया है/, 'Support resolution must not imply refund payment approval');
assert.match(app, /\.in\('status',\['open','in_progress'\]\)/, 'Support ticket review must only update open or in-progress tickets');
assert.match(app, /current\.id!==activeUserId/, 'Support actions must verify the active account session');
assert.match(app, /data-refund-order/, 'Delivered customer orders must expose a refund/return request action');
assert.match(app, /रिफंड अनुरोध · ऑर्डर /, 'Refund request must be routed into the support ticket workflow');
assert.match(app, /पहले से दर्ज है/, 'Duplicate refund requests for the same order must be blocked');
assert.match(app, /यह केवल अनुरोध है; जाँच और अधिकृत स्वीकृति के बिना कोई रिफंड या भुगतान नहीं होगा।/, 'Refund request must not imply an automatic refund or payout');
assert.match(app, /class="stockAdjustForm"/, 'Merchant exact stock adjustment form missing');
assert.match(app, /Number.isFinite\(stock\).*stock<0/, 'Merchant stock must reject invalid or negative quantities');
assert.match(app, /function productCard\(p\)[\s\S]*?मात्रा: '\+esc\(p\.unit\)/, 'Customer product cards must show the database sale unit');
assert.match(app, /const available=Number\.isFinite\(Number\(p\.stock\)\)&&Number\(p\.stock\)>0/, 'Product card must identify in-stock products');
assert.match(app, /अभी उपलब्ध नहीं · मात्रा:/, 'Out-of-stock products must be clearly labelled');
assert.match(app, /स्टॉक खत्म/, 'Out-of-stock add button must be disabled and labelled');
assert.doesNotMatch(app, /function productCard\(p\)[\s\S]*?<select id="unit-/, 'Do not offer unsupported weight or volume variants at the base product price');
assert.match(app, /function add\(id\)[\s\S]*?let unit=p\.unit/, 'Cart quantity must use the actual product sale unit');
assert.match(app, /riygoApp/, 'Role-specific app routing missing');

for (const fn of ['loadCustomerOrders','loadMerchantDashboard','loadStaffOrders','loadRiderDashboard','loadSupportDashboard','loadFinanceDashboard','loadHRDashboard','loadManagerDashboard','loadAdminOperations','loadAdminKyc']) {
  assert.ok(app.includes('function ' + fn + '(') || app.includes('async function ' + fn + '('), 'Dashboard workflow missing: ' + fn);
}

assert.match(html, /authSignup/, 'Signup UI missing');
assert.match(html, /authLogin/, 'Login UI missing');
assert.match(html, /authLogout/, 'Logout UI missing');
assert.doesNotMatch(html, /id="kycArea"|id="kycForm"/, 'Customer storefront must not contain customer KYC fields');
for (const role of roles) {
  const portal = fs.readFileSync('portals/' + portalPaths[role] + '/index.html', 'utf8');
  if (role === 'shopkeeper') assert.match(portal, /id="kycArea"/, 'Shopkeeper applicants must retain KYC');
  else assert.doesNotMatch(portal, /id="kycArea"|id="kycForm"/, role + ' portal must not contain a customer KYC form');
}
assert.doesNotMatch(fs.readFileSync('portals/careers/index.html', 'utf8'), /id="kycArea"|id="kycForm"/, 'Careers applicants must not be asked for customer KYC');
assert.match(fs.readFileSync('portals/shopkeeper/index.html', 'utf8'), /id="kycArea"/, 'Shopkeeper applicant KYC must remain available');
assert.match(html, /sb_publishable_/, 'Expected publishable Supabase key not found');
assert.doesNotMatch(html, /service_role|SUPABASE_SERVICE_ROLE/i, 'Service-role secret must never be shipped to the client');
assert.match(workflow, /APP_ROLE:\s*\$\{\{ matrix\.id \}\}/, 'APK build must set its role marker');
assert.match(workflow, /assembleDebug/, 'Android debug APK build step missing');

const recruitmentMigration = fs.readFileSync('supabase/migrations/20261223222847_employee_recruitment_applications.sql', 'utf8');
const recruitmentHardening = fs.readFileSync('supabase/migrations/20261223223021_employee_recruitment_privilege_hardening.sql', 'utf8');
assert.ok(fs.existsSync('portals/careers/index.html'), 'Separate Careers portal entry missing');
assert.match(html, /portals\/careers\//, 'Customer site must expose public Careers entry');
assert.match(fs.readFileSync('portals/careers/index.html', 'utf8'), /p\.set\("riygoApp","careers"\)/, 'Careers portal route missing');
assert.match(app, /if\(!shopkeeperApplicantPortal\)\{if\(\$\('kycArea'\)\)\$\('kycArea'\)\.remove\(\)/, 'Customer and non-Shopkeeper portals must not show KYC');
assert.match(app, /shopkeeperApplicantPortal&&authRole==='customer'\)loadKycRecord\(\)/, 'Only Shopkeeper applicants may load KYC');
assert.match(app, /\$\('kycForm'\)&&shopkeeperApplicantPortal/, 'Only Shopkeeper applicants may submit KYC');
assert.match(app, /careers:\['customer'\]/, 'Careers portal must allow applicants with customer-role accounts');
assert.match(app, /async function loadEmployeeApplicationPortal\(/, 'Employee application workflow missing');
assert.match(app, /async function loadHRApplications\(/, 'HR application review workflow missing');
assert.match(app, /async function loadAdminApprovedApplications\(/, 'Admin employee activation workflow missing');
assert.match(app, /employee_application_documents/, 'Employee document upload and review workflow missing');
assert.match(recruitmentMigration, /alter table public\.employee_applications enable row level security/i, 'Employee applications must have RLS enabled');
assert.match(recruitmentMigration, /alter table public\.employee_application_documents enable row level security/i, 'Employee documents must have RLS enabled');
assert.match(recruitmentMigration, /public\.employee_documents_applicant_or_hr_read|employee_documents_applicant_or_hr_read/, 'Employee documents need private applicant/HR access policy');
assert.match(recruitmentMigration, /values \('employee-documents','employee-documents',false,5242880/, 'Employee documents bucket must be private and size-limited');
assert.match(recruitmentHardening, /revoke update on public\.employee_applications from authenticated/i, 'Applicants must not edit their own HR review status');
assert.match(recruitmentHardening, /grant update \(status, review_note, reviewed_by, reviewed_at, updated_at\)/i, 'HR must have only review-column updates');
assert.match(recruitmentHardening, /storage_path like .*application_id/i, 'Uploaded documents must be bound to the applicant and application folder');

const financePanel = app.slice(app.indexOf('async function loadFinanceDashboard(){'), app.indexOf('async function loadAdminOperations(){'));
assert.match(financePanel, /Number\.isFinite\(amount\)/, 'Finance entries must reject invalid amounts');
assert.match(financePanel, /description\.slice\(0,300\)/, 'Finance descriptions must be bounded');
assert.match(financePanel, /user\.id!==activeUserId/, 'Finance actions must verify the active account session');
assert.match(financePanel, /\.eq\('status','pending'\)/, 'Ledger confirmation must only transition pending entries');
assert.match(financePanel, /d\.period_end<d\.period_start/, 'Payroll periods must reject reversed dates');
assert.match(financePanel, /यह Payroll अवधि पहले से मौजूद है/, 'Duplicate payroll periods must be blocked');
assert.match(financePanel, /हाल के 200 ऑर्डर का GMV/, 'Limited order samples must be clearly labelled');
assert.match(financePanel, /codDeliveredUncollected/, 'Finance must flag delivered COD orders not marked paid');
assert.match(financePanel, /payment_method==='cod'&&o\.payment_status==='paid'/, 'COD collection totals must include only database-paid COD orders');
assert.match(financePanel, /डिलीवर COD · भुगतान अभी Paid नहीं/, 'COD outstanding amount must be clearly labelled as not yet paid');
const payrollPanel = app.slice(app.indexOf('async function loadPayrollItemsPanel(){'), app.indexOf('async function loadManagerDashboard'));
assert.match(payrollPanel, /Number\.isFinite/, 'Payroll must reject non-finite amounts');
assert.match(payrollPanel, /\.eq\('status','draft'\)/, 'Payroll totals may only update draft runs');
assert.match(payrollPanel, /इस कर्मचारी की इस अवधि में Payroll मद पहले से मौजूद है/, 'Payroll must prevent duplicate employee period entries');
assert.match(payrollPanel, /केवल सक्रिय कर्मचारी चुना जा सकता है/, 'Payroll must restrict entries to active employees');
assert.match(payrollPanel, /कटौती कुल वेतन से अधिक नहीं हो सकती/, 'Payroll deductions cannot exceed gross pay');
const hrPanel = app.slice(app.indexOf('async function loadHRDashboard(){'), app.indexOf('async function loadPayrollItemsPanel(){'));
assert.match(hrPanel, /d\.ends_on<d\.starts_on/, 'HR leave form must reject reversed date ranges');
assert.match(hrPanel, /\.eq\('status','pending'\)/, 'HR leave review must only transition pending requests');
assert.match(hrPanel, /user\.id!==activeUserId/, 'HR leave actions must verify the active session');
const workforcePanel = app.slice(app.indexOf('async function loadMyWorkforcePanel(){'), app.indexOf('async function loadMyNotifications(){'));
assert.match(workforcePanel, /const userId=activeUserId/, 'Self-service must bind queries to the authenticated user snapshot');
assert.match(workforcePanel, /activeUserId!==userId\|\|!p\.isConnected/, 'Stale employee requests must not render into another session');
assert.match(workforcePanel, /d\.ends_on<d\.starts_on/, 'Leave requests must reject reversed date ranges');
assert.match(workforcePanel, /name="starts_on" type="date" min=/, 'Leave date inputs must block past dates');
assert.match(workforcePanel, /attendanceButton\.disabled=true/, 'Attendance submission must prevent duplicate clicks');
assert.match(app, /function riygoToday\(\)[\s\S]*?timeZone:'Asia\/Kolkata'/, 'Attendance dates must use Jaipur local calendar date');
assert.doesNotMatch(app, /attendance_date:new Date\(\)\.toISOString\(\)\.slice\(0,10\)/, 'Attendance must not use UTC date at Jaipur midnight');

assert.match(financePanel, /support_tickets/, 'Finance must load refund requests from Support');
assert.match(financePanel, /data-refund-review/, 'Finance must offer a review record action for each refund ticket');
assert.match(financePanel, /support_ticket_id:ticket\.id/, 'Finance review records must link back to their support ticket');
assert.match(financePanel, /status:'pending'/, 'Refund review records must remain pending');
assert.match(financePanel, /इससे ग्राहक को पैसा वापस नहीं जाता/, 'Finance approval must not imply that a refund was paid');
assert.match(financePanel, /Number\.isFinite\(amount\)/, 'Finance refund amount must be validated');
const refundMigration = fs.readFileSync('supabase/migrations/20261223225237_refund_review_decision_workflow.sql', 'utf8');
assert.match(refundMigration, /enable row level security/i, 'Refund review records must have RLS enabled');
assert.match(refundMigration, /finance creates refund reviews/i, 'Only Finance may create refund review records');
assert.match(refundMigration, /finance decides pending refund reviews/i, 'Only Finance may decide pending refund reviews');
assert.match(refundMigration, /old\.decision <> 'pending'/, 'Refund decisions must be one-way from pending');
assert.match(refundMigration, /new\.proposed_amount_paise is distinct from old\.proposed_amount_paise/, 'Approved refund amount cannot be changed after review creation');
assert.match(refundMigration, /drop index if exists public\.finance_ledger_support_ticket_refund_unique/i, 'Legacy duplicate guard must be removed after moving to dedicated review table');
assert.match(financePanel, /refund_reviews/, 'Finance UI must use the dedicated refund review workflow');
assert.match(financePanel, /data-refund-decision/, 'Finance must be able to record approve or reject decisions');
assert.match(financePanel, /reviewed_by:user\.id/, 'Finance decisions must record the reviewing user');
assert.match(financePanel, /आंतरिक Finance स्वीकृति दर्ज हुई; भुगतान नहीं हुआ/, 'Finance approval must clearly not imply payout');
assert.match(html, /id="customerBottomNav"/, 'Customer app must include its own bottom navigation');
assert.match(html, /id="categorySection"/, 'Customer navigation must have a category destination');
assert.match(app, /data-customer-nav/, 'Customer bottom navigation actions must be wired');
assert.match(app, /is-customer-shell/, 'Customer navigation styling must only activate for customer accounts');
const dispatchPanel = app.slice(app.indexOf('async function loadAdminOperations(){'), app.indexOf('async function loadCustomerOrders(){'));
assert.match(dispatchPanel, /recommendRider/, 'Admin dispatch must calculate a rider recommendation');
assert.match(dispatchPanel, /verifiedRiderIds\.has/, 'Smart Auto must require verified rider KYC');
assert.match(dispatchPanel, /available!==true/, 'Smart Auto must reject riders who are not available');
assert.match(dispatchPanel, /15\*60\*1000/, 'Smart Auto must reject stale rider GPS');
assert.match(dispatchPanel, /distanceKm/, 'Smart Auto must compare pickup distance');
assert.match(dispatchPanel, /riderLoad/, 'Smart Auto must account for current rider workload');
assert.match(dispatchPanel, /\.eq\('status','unassigned'\)\.is\('rider_id',null\)/, 'Smart Auto must avoid assigning a task that changed concurrently');
assert.match(dispatchPanel, /ग्राहक तक का ETA और वजन-आधारित batching अभी शामिल नहीं है/, 'Dispatch limitations must be disclosed in the Admin UI');
assert.match(financePanel, /\.in\('status',\['resolved','closed'\]\)/, 'Finance must only receive Support-reviewed refund requests');
const refundScopeMigration = fs.readFileSync('supabase/migrations/20261223225810_validate_refund_review_order_scope.sql', 'utf8');
assert.match(refundScopeMigration, /ticket_subject not like 'रिफंड अनुरोध%'/, 'Refund review must match a Support refund ticket');
assert.match(refundScopeMigration, /ticket_customer_id is distinct from new\.customer_id/, 'Refund review customer must match the ticket owner');
assert.match(refundScopeMigration, /new\.proposed_amount_paise > order_total_paise/, 'Refund review amount cannot exceed the original order total');
const refundQueuePolicy = fs.readFileSync('supabase/migrations/20261223225931_restrict_finance_to_reviewed_refunds.sql', 'utf8');
assert.match(refundQueuePolicy, /finance can read reviewed refund requests/i, 'Finance ticket access must be explicitly scoped');
assert.match(refundQueuePolicy, /status in \('resolved','closed'\)/, 'Finance may only read Support-reviewed refund tickets');
assert.match(refundQueuePolicy, /ticket_status not in \('resolved','closed'\)/, 'Refund review creation must require completed Support review');
const customerOrdersPanel = app.slice(app.indexOf('async function loadCustomerOrders(){'), app.indexOf('async function loadCustomerTickets(){'));
assert.match(customerOrdersPanel, /shop_orders/, 'Customers must see per-shop order progress');
assert.match(customerOrdersPanel, /order_items/, 'Customers must see the items in each shop order');
assert.match(customerOrdersPanel, /delivery_tasks/, 'Customers must see the company delivery task status');
assert.match(customerOrdersPanel, /shopStatus\[x\.status\]/, 'Shop order statuses must be displayed in Hindi');
assert.match(customerOrdersPanel, /paymentMethod\[o\.payment_method\]/, 'Customer payment methods must use clear Hindi labels');
assert.match(customerOrdersPanel, /paymentStatus\[o\.payment_status\]/, 'Customer payment states must use clear Hindi labels');
assert.match(customerOrdersPanel, /लाइव GPS ट्रैकिंग अभी उपलब्ध नहीं/, 'Customer tracking limitations must be disclosed');
assert.match(app, /100 ग्राम/, 'Shopkeepers must be able to list 100 gram products');
assert.match(app, /1 किलो/, 'Shopkeepers must be able to list kilogram products');
assert.match(app, /1 लीटर/, 'Shopkeepers must be able to list litre products');
assert.match(customerOrdersPanel, /activeUserId!==userId\|\|!document\.body\.classList\.contains\('is-authenticated'\)/, 'Customer order details must not render after an account switch');
assert.match(customerOrdersPanel, /!host\.isConnected/, 'Customer order requests must not render into a removed panel');
assert.match(customerOrdersPanel, /orderStages=\[\['placed','ऑर्डर मिला'\]/, 'Customer orders must show a clear order progress timeline');
assert.match(customerOrdersPanel, /data-order-refresh/, 'Customer must be able to refresh the latest order status');
assert.match(customerOrdersPanel, /लाइव GPS ट्रैकिंग अभी उपलब्ध नहीं/, 'Order tracking must not claim unavailable live GPS');
assert.match(fs.readFileSync('styles.css', 'utf8'), /\.order-progress/, 'Customer order timeline styling missing');
const serviceWorker = fs.readFileSync('sw.js', 'utf8');
assert.match(serviceWorker, /riygo-live-v45/, 'Service worker must invalidate the previous offline cache');
assert.match(html, /sw\.js\?v=20261231-02/, 'Portal shell must register the refreshed service worker');
assert.match(serviceWorker, /styles\.css\?v=20261224-05/, 'Offline cache must include the current stylesheet');
assert.match(serviceWorker, /app\.js\?v=20261231-02/, 'Offline cache must include the current application script');
assert.match(serviceWorker, /portals\/careers\//, 'Offline cache must include the Careers portal entry');
assert.match(serviceWorker, /portals\/support\//, 'Offline cache must include the Support portal entry');
assert.match(html, /name="latitude"/, 'Shop applications must capture optional pickup latitude');
assert.match(html, /name="longitude"/, 'Shop applications must capture optional pickup longitude');
assert.match(app, /shopLocationBtn/, 'Shopkeepers must have an explicit GPS capture action');
assert.match(app, /latitude:hasLat\?Number\(d\.latitude\):null/, 'Shop GPS coordinates must be stored with the application');
assert.match(app, /shopApplicationLocationBtn/, 'Shopkeeper portal applicants must be able to capture pickup GPS');
assert.match(app, /latitude:hasLat\?Number\(d\.latitude\):null/, 'Shopkeeper application must save shop coordinates');
assert.match(serviceWorker, /assets\/catalog-grid\.webp/, 'Offline cache must include the category image grid');
const financeRoleMigration = fs.readFileSync('supabase/migrations/20261223230536_include_finance_role_in_finance_access.sql', 'utf8');
assert.match(financeRoleMigration, /'accounts','finance','admin','super_admin'/, 'Finance access helper must include the Finance role alias');
assert.match(financeRoleMigration, /private\.can_manage_finance\(\)/, 'Finance role must read orders and shop orders through scoped policies');
console.log('RiyGo release smoke checks passed: 9 role apps plus Careers recruitment, HR review, employee document privacy, role gates, checkout guards, OTP, auth UI, and no service-role secret.');

const cartBlock = app.slice(app.indexOf('function cartOpen(){'), app.indexOf('async function checkout(){'));
assert.match(cartBlock, /x\.qty>=Number\(x\.stock\)/, 'Cart increment must stop at available stock');
assert.match(cartBlock, /उपलब्ध स्टॉक से अधिक मात्रा नहीं जोड़ सकते/, 'Customer must be told when cart quantity reaches stock');
assert.match(cartBlock, /stock:p\.stock/, 'Cart items must retain the latest known stock count');
assert.match(app.slice(app.indexOf('async function checkout(){'), app.indexOf('const cats=')), /current\.stock<x\.qty/, 'Checkout must recheck stock before sending an order');

assert.match(app, /function searchCustomerProducts\(query\)/, 'Customer search must have a dedicated product search function');
assert.match(app, /p\.name,p\.category,p\.unit,db\.shops\.find/, 'Search must include product, category, unit, and shop names');
assert.match(app, /productSearchStatus/, 'Search results must announce the visible result count or empty state');
assert.match(html, /id="productSearchStatus"[^>]*aria-live="polite"/, 'Search result updates must be announced accessibly');
assert.match(html, /कैटेगरी या दुकान खोजें/, 'Search hint must describe all supported search fields');
assert.match(serviceWorker, /riygo-live-v45/, 'Service worker must refresh after customer search changes');
assert.match(serviceWorker, /app\.js\?v=20261231-02/, 'Offline cache must include the latest app script');

assert.match(app, /cat-count/, 'Customer category tiles must show live product counts');
assert.match(app, /aria-label=.*सामान/, 'Category counts must be accessible to screen readers');
assert.match(app, /selected\+' कैटेगरी में '\+filtered\.length\+' सामान उपलब्ध हैं।/, 'Category selection must announce its matching product count');
assert.match(html, /app\.js\?v=20261231-02/, 'HTML must load the current category-count app script');
assert.match(serviceWorker, /riygo-live-v45/, 'Service worker must refresh after category-count UI changes');
assert.match(serviceWorker, /app\.js\?v=20261231-02/, 'Offline cache must include the category-count app script');
assert.match(serviceWorker, /riygo-live-v45/, 'Service worker cache version must match the current release');
for (const role of roles) {
  const portal = fs.readFileSync('portals/' + portalPaths[role] + '/index.html', 'utf8');
  assert.match(portal, /app\.js\?v=20261231-02/, 'Role portal must load the current application bundle: ' + role);
  assert.match(portal, /sw\.js\?v=20261231-02/, 'Role portal must register the current service worker: ' + role);
}


assert.match(app, /company_public_profile/, 'Super Admin company profile must read and update the public disclosure record');
assert.match(app, /role!=='super_admin'/, 'Only Super Admin should see company profile editing');
assert.match(html, /id="companyPublicDisclosure"/, 'Customer-facing footer must expose verified company disclosures');
const sellerComplianceMigration = fs.readFileSync('supabase/migrations/20261224094844_seller_compliance_documents_private_review.sql', 'utf8');
const sellerComplianceIndexes = fs.readFileSync('supabase/migrations/20261224094947_index_seller_compliance_document_lookups.sql', 'utf8');
const sellerCompliancePolicyFix = fs.readFileSync('supabase/migrations/20261224095005_fix_seller_compliance_storage_folder_policies.sql', 'utf8');
assert.match(html, /name="seller_legal_name"/, 'Shop application must collect the seller legal name');
assert.match(html, /name="seller_doc"/, 'Shop application must support a seller compliance evidence file');
assert.match(app, /async function loadAdminSellerCompliance\(/, 'Admin seller compliance review panel missing');
assert.match(app, /seller-doc-reupload/, 'Seller must be able to resubmit evidence after review');
assert.match(app, /seller-compliance-documents/, 'Seller evidence must use the private document bucket');
assert.match(sellerComplianceMigration, /enable row level security/i, 'Seller compliance document records must have RLS enabled');
assert.match(sellerComplianceMigration, /values \('seller-compliance-documents','seller-compliance-documents',false,5242880/, 'Seller compliance documents bucket must be private and limited to 5 MB');
assert.match(sellerComplianceMigration, /seller_compliance_docs_owner_insert_pending/, 'Seller may only submit pending evidence for an owned shop');
assert.match(sellerComplianceMigration, /seller_compliance_docs_admin_update/, 'Only Admin may update seller evidence review state');
assert.match(sellerComplianceIndexes, /seller_compliance_documents_shop_created_idx/, 'Seller compliance review query must be indexed by shop');
assert.match(sellerCompliancePolicyFix, /storage\.foldername\(objects\.name\)/, 'Storage policies must scope objects by the actual object path');

