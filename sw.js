const CACHE = "riygo-live-v39";
const CORE = ["./", "./index.html", "./styles.css?v=20261224-05", "./app.js?v=20261224-22", "./password-check.js?v=20261223-33", "./manifest.webmanifest", "./icon.svg", "./assets/catalog-grid.webp", "./portals/customer/", "./portals/shopkeeper/", "./portals/delivery/", "./portals/admin/", "./portals/super-admin/", "./portals/accounts/", "./portals/support/", "./portals/hr/", "./portals/manager/", "./portals/careers/"];
self.addEventListener("install", event => {
  event.waitUntil(caches.open(CACHE).then(cache => cache.addAll(CORE)).then(() => self.skipWaiting()));
});
self.addEventListener("activate", event => {
  event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(key => key !== CACHE).map(key => caches.delete(key)))).then(() => self.clients.claim()));
});
self.addEventListener("fetch", event => {
  const request = event.request;
  if (request.method !== "GET" || new URL(request.url).origin !== self.location.origin) return;
  event.respondWith(caches.match(request).then(cached => cached || fetch(request).then(response => {
    if (response && response.status === 200 && response.type === "basic") {
      const copy = response.clone();
      caches.open(CACHE).then(cache => cache.put(request, copy));
    }
    return response;
  }).catch(() => caches.match("./index.html"))));
});
