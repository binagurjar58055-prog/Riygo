const fs = require('node:fs');
const assert = require('node:assert/strict');
const app = fs.readFileSync('app.js', 'utf8');
const html = fs.readFileSync('index.html', 'utf8');
const workflow = fs.readFileSync('.github/workflows/android-apps.yml', 'utf8');

const roles = ['customer','shopkeeper','delivery','admin','superadmin','accounts','support','hr','manager'];
for (const role of roles) {
  assert.match(workflow, new RegExp('id: ' + role + '\\b'), 'APK workflow missing ' + role);
  assert.ok(app.includes(role + ':'), 'Role access mapping missing ' + role);
}
for (const fn of ['loadCustomerOrders','loadMerchantDashboard','loadStaffOrders','loadRiderDashboard','loadSupportDashboard','loadFinanceDashboard','loadHRDashboard','loadManagerDashboard','loadAdminOperations','loadAdminKyc']) {
  assert.ok(app.includes('function ' + fn + '(') || app.includes('async function ' + fn + '('), 'Dashboard workflow missing: ' + fn);
}
assert.match(app, /async function checkout\(\)[\s\S]*?if\(!sb\)/, 'Checkout must require backend');
assert.match(app, /if\(db\.cart\.some\(x=>!x\.live\)\)/, 'Demo/local products must never be submitted as real orders');
assert.match(app, /create-order/, 'Secure order Edge Function call missing');
assert.match(app, /verify-delivery-otp/, 'Delivery OTP verification integration missing');
assert.match(app, /riygoApp/, 'Role-specific app routing missing');
assert.match(html, /authSignup/, 'Signup UI missing');
assert.match(html, /authLogin/, 'Login UI missing');
assert.match(html, /authLogout/, 'Logout UI missing');
assert.match(html, /sb_publishable_/, 'Expected publishable Supabase key not found');
assert.doesNotMatch(html, /service_role|SUPABASE_SERVICE_ROLE/i, 'Service-role secret must never be shipped to the client');
console.log('RiyGo static release checks passed: 9 app portals, dashboard handlers, authenticated checkout guard, demo-order guard, OTP hook, auth UI, and no service-role secret.');
