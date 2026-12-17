/* Trinity Vision Global service worker.
 * - Pages and config: network first, cached copy when offline, offline.html as last resort.
 * - Calendar feeds (/cal/*.ics): network first, last copy when offline.
 * - Images, icons, vendor JS: cache first.
 * - Google Fonts: stale-while-revalidate.
 * - Everything else cross-origin (n8n forms, Google Calendar, PayPal, Zeffy...) is never touched.
 * Bump VERSION when you change any precached file so visitors get the update.
 */
// OneSignal web push (v16). Its handlers live in this same worker, as OneSignal's docs
// describe for sites that already have a service worker. If the CDN can't be reached
// (offline install), the site's caching still works; push just isn't available until next update.
try { importScripts('https://cdn.onesignal.com/sdks/web/v16/OneSignalSDK.sw.js'); }
catch (e) { console.warn('OneSignal service worker not loaded:', e); }

const VERSION = 'tvg-v12';
const STATIC = VERSION + '-static';
const RUNTIME = VERSION + '-runtime';
const PRECACHE = [
  '/', '/index.html', '/about.html', '/volunteer.html', '/get-help.html', '/js/common.js', '/offline.html', '/manifest.webmanifest',
  '/vendor/ical-1.5.0.min.js',
  '/img/logo.png', '/img/hero-haircuts.jpg', '/img/hero-christmas.jpg', '/img/hero-backtoschool.jpg', '/img/hero-readers.jpg', '/img/hero-meals.jpg', '/img/hero-heritage.jpg', '/img/hero-toys.jpg', '/img/meal.jpg', '/img/about-angie.jpg', '/img/about-awards.jpg', '/img/about-leaders.jpg', '/img/about-ball.jpg',
  '/icons/icon-192.png', '/icons/icon-512.png', '/icons/apple-touch-icon.png', '/favicon.ico'
];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(STATIC).then(c => c.addAll(PRECACHE)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => !k.startsWith(VERSION)).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

async function networkFirst(req, fallbackUrl) {
  const cache = await caches.open(RUNTIME);
  try {
    const res = await fetch(req);
    if (res.ok) cache.put(req, res.clone());
    return res;
  } catch (err) {
    const hit = (await cache.match(req, { ignoreSearch: true })) || (await caches.match(req, { ignoreSearch: true }));
    if (hit) return hit;
    if (fallbackUrl) return caches.match(fallbackUrl);
    throw err;
  }
}

async function cacheFirst(req) {
  const hit = await caches.match(req);
  if (hit) return hit;
  const res = await fetch(req);
  if (res.ok) (await caches.open(RUNTIME)).put(req, res.clone());
  return res;
}

async function staleWhileRevalidate(req) {
  const cache = await caches.open(RUNTIME);
  const hit = await cache.match(req);
  const update = fetch(req).then(res => { if (res.ok || res.type === 'opaque') cache.put(req, res.clone()); return res; }).catch(() => hit);
  return hit || update;
}

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);

  if (url.origin === self.location.origin) {
    if (req.mode === 'navigate') return e.respondWith(networkFirst(req, '/offline.html'));
    if (url.pathname === '/config.js' || url.pathname.startsWith('/cal/')) return e.respondWith(networkFirst(req));
    if (url.pathname === '/healthz' || url.pathname === '/sw.js') return;
    if (/^\/(img|icons|vendor)\/|\.(png|jpg|jpeg|webp|svg|ico|js|webmanifest)$/.test(url.pathname)) return e.respondWith(cacheFirst(req));
    return e.respondWith(networkFirst(req));
  }

  if (url.hostname === 'fonts.googleapis.com' || url.hostname === 'fonts.gstatic.com') {
    return e.respondWith(staleWhileRevalidate(req));
  }
  // Any other site: let the browser handle it normally.
});
