# Trinity Vision Global website

Public website for **Trinity Vision Global, Inc.** (TVG), a 501(c)(3) nonprofit founded in 2015 by Dr. Angie Eugene, serving communities locally and globally from its home in Warner Robins, Bonaire, Middle Georgia and metro Atlanta. The site replaces the WordPress site at www.trinityvisionglobal.com. It combines the best parts of that site and a third-party proposal (trinity-vision-global.ddsites.co).

**The site has one job: turn visitors into donors, volunteers and sponsors.** Judge every change by whether it makes giving clearer, easier or more trustworthy.

## Stack and layout

- Static site, no build step, no framework. Plain HTML, CSS and vanilla JS (ES2017+).
- `site/index.html` is the whole site: one page with hash anchors (`#about`, `#programs`, `#donate`, `#events`, `#sponsor`, `#volunteer`, `#help`, `#goods`).
- `site/img/` holds photos as **WebP** (max 1800px wide, quality ~70–74), `logo.webp` (shown on the site), `logo.png` (for search engines) and `og.jpg` (1200×630 social share image). See "Performance" below.
- `site/staticwebapp.config.json` is the Azure Static Web Apps config (headers, 404 fallback). `.dockerignore` keeps it out of the image.
- **Redirects for old WordPress URLs live in two places:** `site/staticwebapp.config.json` (Azure) and `nginx/default.conf` (Docker). Keep them in sync.
- `Dockerfile` + `nginx/default.conf` build an nginx-unprivileged image (port 8080, non-root, read-only filesystem, `/healthz`). `docker-compose.yml` runs it, and `docker-compose.dev.yml` live-mounts `site/` for editing.
- `scripts/serve.ps1` serves `site/` locally on Windows. `scripts/serve.sh` does the same on macOS/Linux.
- `docs/forms.md` describes the form → n8n webhook contract.
- `docs/launch-checklist.md` lists what must be done before go-live.
- `site/manifest.webmanifest`, `site/sw.js`, `site/offline.html` and `site/icons/` make it a progressive web app (see below).

## How the page is built

- The shared CSS is in the `<style>` block in `<head>`: color tokens, type and buttons. Each section then has its own small `<style>` block right before its HTML. Keep that pattern, and put new section styles next to the section.
- Repeated content is **data in arrays** in the `<script>` at the end of `<body>`, rendered with `map().join('')`. These arrays are `stats`, `prog`, `tiers`, `ways`, `eps` (recent Dr. Angie Speaks episodes, from the TVG Facebook page), wish list, `sched` and social. To change a program, event, tier or link, edit the array, not the markup.
- The script is wrapped in `{ }` and must stay at the end of `<body>`. One script error blanks every rendered list, so test after every JS edit.
- Light and dark themes both use `light-dark()` tokens. Check both.

## Progressive web app

The site is an installable PWA.

- `site/manifest.webmanifest`: name, colors (`#141011`), icons and shortcuts (Donate, Events, Volunteer, Request assistance).
- `site/icons/`: app icons made from the logo on the dark brand color. `icon-maskable-512.png` keeps the logo inside the 80% safe zone. Also `apple-touch-icon.png`, `favicon-32.png` and `site/favicon.ico`.
- `site/sw.js` is the service worker:
  - pages, `config.js` and calendar feeds: network first, falling back to the cached copy
  - images, icons and vendor JS: cache first
  - fonts (`/fonts/`, self-hosted): cache first
  - other sites (n8n forms, Google Calendar, PayPal, Zeffy): never intercepted
  - `site/offline.html`: shown for pages never visited while offline
- `PRECACHE` is deliberately small (home page, offline page, `js/common.js`, logo, fonts, one icon). Other pages and photos are cached as they're visited, so a first visit doesn't download everything. Don't add photos to it.
- **When you change any precached or cache-first file (index.html, `js/common.js`, images, fonts, vendor JS, icons), bump `VERSION` in `sw.js`.** Otherwise returning visitors keep the old copy until the next network-first refresh. Add new images to `PRECACHE`.
- nginx serves `sw.js` and the manifest with `no-cache`, and the manifest as `application/manifest+json`. The Azure config does the same.
- Service workers need https (or localhost). The page registers it only in a secure context.
- An "Install the Trinity Vision app" button appears in the footer only when the browser fires `beforeinstallprompt` (Chrome, Edge, Android). On iPhone, people use Share → Add to Home Screen.

## Global identity

TVG is a **global** organization. Lead with global reach ("here and around the world", "local roots, global reach") and name Warner Robins, Bonaire, Fort Valley, Macon, Middle Georgia and metro Atlanta as home base. Don't describe TVG as only a Middle Georgia or Houston County nonprofit. Don't invent specific countries, partners or international programs; add them only when Montario supplies them.

## Pages and shared blocks

- `site/index.html` is the home page. Subpages: `about.html`, `volunteer.html` (n8n volunteer form, Blessing Bag guide `#blessing-bags`), `get-help.html` (n8n assistance form, what we help with, how it works, outside resources `#resources` — 211, United Way of Central Georgia, Georgia Gateway, county services, 988 — and an FAQ subset) and `sponsor.html` (ways to partner, radio advertising on Dr. Angie Speaks `#radio`, impact stats, n8n sponsorship inquiry form, EIN/D-U-N-S/SAM UEI/CAGE). The home page's `#sponsor` box, the footer and the FAQ link to `sponsor.html`. Old `#volunteer` and `#help` anchors on the home page land on the two cards that link to these pages.
- **Shared blocks:** `index.html` is the source of truth for the head styles, header and mobile menu, and footer, marked `<!-- shared:base|header|footer --> … <!-- /shared:… -->`. **After editing any of them in `index.html`, run `python scripts/sync_pages.py`.** It copies them into every subpage that has the same markers, rewrites `#section` links to `/#section`, and marks the current page in the nav. Never edit those blocks directly in a subpage.
- Subpages load `config.js` and then `js/common.js` (external links, contact/EIN fill-in, mobile menu, n8n form URL overrides, Google Analytics, service worker). The home page keeps its own inline script, so a behavior change there may need the same change in `js/common.js`.
- New subpage: copy `volunteer.html`, keep the empty marker blocks, run the sync script, add it to `sitemap.xml`, and link it from the nav in `index.html`.

## About page (`site/about.html`)

A separate page for the organization and Dr. Angie Eugene, with these sections: hero (`#top`), story and mission (`#story`), why we serve (`#why`: Dr. Angie's story from her Dec 2026 radio interview — grandparents in Trinidad and Tobago, NYC at 14 with one suitcase, TVG started in a garage), how we work, Meet Dr. Angie Eugene (`#angie`), recognition (`#recognition`), milestones and a call to action. Its header, menu and footer come from `scripts/sync_pages.py`, and it uses `js/common.js`.
- Dr. Angie's bio follows her official bio (supplied by Montario, Dec 2026), lightly edited for the web. It includes TriUnity Global and Trinity Global Works and her adult children's names. Leave out: Naturally Enhancing Health and Melaleuca, the United Nations Ambassador title, her past run for public office and local politics (TVG is a 501(c)(3)), and her grandson's name. Recognition entries must say who received them only when that's known.
- Old WordPress URLs `/dr-angie-eugene/`, `/mission-statement/` and `/about/` redirect here (nginx and Azure config), and `/about` works too.

## Header and mobile menu

At 960px and wider the header shows the `.nav` links and the Donate button. Below 960px they're hidden and a hamburger (`.burger`) opens `#mnav`: a dark panel that slides in from the right over a dimmed backdrop (`#mbd`), modeled on the proposed site. It has big Archivo links, the section in view highlighted in `#ff6b71`, and a full-width Donate button. It closes on a link, the backdrop, Esc or a resize to desktop, and the page can't scroll while it's open (`body.lock`). **Keep the desktop `.nav` and the mobile `.ml` links in sync** when sections are added or renamed.

## Representing everyone TVG serves

TVG serves people of every age, race, culture, faith and background: children and students, families, seniors, veterans and military families, first responders, women, and neighbors experiencing homelessness. Photos and copy must reflect that range.

- **Hero slider** (7 photos) and the **`#welcome` gallery** ("Everyone is welcome here", 15 captioned tiles in `.mosaic`; a `.w` tile spans two columns, and tiles must add up to a multiple of 4 columns) were chosen for that variety from user-provided photos, the old WordPress media library and the public TVG Facebook page.
- When adding or swapping photos, keep the mix varied. Use only TVG's own photos (never stock, and never photos credited to someone else), give every image specific alt text, and don't name people other than Dr. Angie Eugene.
- `#year` lists the annual initiatives (heritage months, military appreciation, giveaways). `#prog` lists 14 year-round programs.

## Common questions (FAQ)

`#faq` is a `<details>` accordion (works without JavaScript), adapted from the proposed site's two FAQ lists. A `FAQPage` JSON-LD block right after the section mirrors the same questions for search engines. **When you add, edit or remove a question, update both the `<details>` items and the JSON-LD** (the JSON-LD answers are plain text, without links). Answers about events or dates must point to `#events`, never state a date.

## Analytics and push notifications

- **Google Analytics 4** loads only when `TVG_GA_ID` matches `G-…`. It's the standard `gtag.js` tag with `anonymize_ip`. A click listener sends `donate_click` (`method`: Zeffy, PayPal and so on, or `monthly` with `value`/`currency`) for `#ways` and `#tiers`, plus `push_subscribe` when someone allows notifications. Turn on Enhanced measurement in GA for outbound clicks and scrolls. **Never send form contents, names or anything from the assistance or volunteer forms to GA.**
- **OneSignal web push (v16)** loads only when `TVG_ONESIGNAL_APP_ID` is a UUID and the page is a secure context. OneSignal's worker code is pulled into our own `site/sw.js` with `importScripts(...)` (wrapped in try/catch so offline installs still work), and `OneSignal.init` is told `serviceWorkerPath: 'sw.js'`, `scope: '/'`. **Never add a separate `OneSignalSDKWorker.js` at the root**: two workers can't share the `/` scope. The "Get alerts on this device" button in the email band shows only when push is supported and not yet granted or denied, and it opens OneSignal's slidedown prompt.
- In the OneSignal dashboard (Web configuration): Site URL `https://tvgcares.org`, **Custom Code** setup. Don't paste OneSignal's suggested snippet: the site already loads the SDK and calls `init` with our service worker; the Safari Web ID from that snippet goes in `TVG_ONESIGNAL_SAFARI_WEB_ID`. We use our own "Get alerts" button, not OneSignal's bell (`notifyButton`). Send notifications from the dashboard.

## Hero slider

The hero (`#top`) is a full-bleed background slider modeled on the proposed site: seven photos (`img/hero-*.webp`, max 1800px wide, plus a portrait `hero-*-m.webp` crop served to phones through `<picture>`) crossfade every 7 seconds with a slow zoom under a dark gradient. Progress bars double as buttons, the caption updates with each photo, and there's a pause button. The first photo loads immediately (`fetchpriority="high"`); the others use `data-src` and load after page load. The slider pauses when the tab is hidden, and with reduced motion it doesn't auto-advance. Timing is the `fill` animation (7s) on `.hero-dot.on span::after`, and the next slide starts on its `animationend`. To add a photo, add an `<img class="hero-img" data-src=…>` **and** a matching `.hero-dot` with `data-cap`, then add the image to `PRECACHE` in `sw.js` and bump `VERSION`.

## Performance (PageSpeed Insights)

Dec 2026 baseline on tvgcares.org: mobile 91, desktop 99. Keep these in place:

- **Wish list** (`#goods`): grouped data in the home page script; prefix an item with `!` to tag it "most needed".
- **Images:** WebP only. New photo → resize (max 1800px wide) and save as WebP at quality ~70–74 with `method=6`. Gallery (`.mosaic`) tiles wider than 700px also get a `-640.webp` copy and a `srcset`/`sizes`. A new slider photo also needs a portrait `-m.webp` crop (2:3, max 1200px tall) in its `<picture><source media="(max-width:700px)">`.
- **Slider:** only the first photo loads with the page; each next photo loads while the current one shows (`load(i)` in the slider script). Don't go back to loading all of them on page load.
- **Deferred work:** `afterLoad(fn, ms)` (top of the home page script and in `js/common.js`) runs code after `load` when the browser is idle. Google Analytics, OneSignal (+2s) and the service worker (+3s) use it. Anything else non-essential should too.
- **Events:** `vendor/ical-1.5.0.min.js` and the calendar feeds load only when `#events` is within 1200px of the screen (IntersectionObserver).
- **Caching (nginx):** `/fonts/` and `/vendor/` are `immutable` for a year (version their file names if they ever change); `/img/` and `/icons/` 30 days; HTML, `sw.js`, `config.js` `no-cache`.
- **SEO files:** `robots.txt`, `sitemap.xml` (add new pages), `llms.txt`. Unknown URLs return a real **404** (`404.html`), not the home page. Each page has a canonical URL and Open Graph tags pointing at `https://tvgcares.org`.
- **Host nginx:** serve HTTPS with HTTP/2 (`http2 on;`) — see `deploy/nginx/tvg-website.conf`.

## Brand

- Colors: red `--red #d7232e` (dominant), deep red `--deep #8e0f19` (bands), sun `--sun #ffc93c` (main call to action and highlights), ink `#1d1a1a`.
- Fonts: Archivo 600/800 for headings, Source Sans 3 for body, **self-hosted** in `site/fonts/` (latin subset woff2, OFL licenses alongside). The `@font-face` rules and two `<link rel=preload>` tags are in each page's `<head>`. Don't go back to Google Fonts: it blocked the first render by ~750 ms.
- The logo is red script on white. Always show it on a white background.
- Tone: warm, plain, neighborly. Use no jargon and no slogans.

## Payment and external links (these are live; never change them without being asked)

| Purpose | URL |
|---|---|
| Card donations (primary) | https://www.zeffy.com/en-US/donation-form/empowering-middle-georgia-from-crisis-to-stability |
| PayPal one-time | https://www.paypal.com/cgi-bin/webscr?cmd=_s-xclick&hosted_button_id=TZSYCTMPKQPFE |
| Cash App | https://cash.app/$trinityvision |
| PayPal.Me | https://www.paypal.com/paypalme/TrinityVisionGlobal |
| Monthly $10 Supporter | PayPal plan P-2FH34446AJ198070LNE3ZV6Y |
| Monthly $25 Advocate | PayPal plan P-3LU46844V73396224NE3ZWVI |
| Monthly $50 Champion | PayPal plan P-60U119191R6564441NE3ZXQI |
| Monthly $100 Visionary | PayPal plan P-1NJ630642C6444506NE3ZYEQ |
| TVG weekly meeting on Zoom (Tuesdays 7 PM ET) | https://zoom.us/j/99493001035?pwd=YU1uaXZSbUI4QTJvQmVlVUxRVjhsUT09 |
| Dr. Angie Speaks show | Thursdays 8 PM ET (not Tuesdays; an old Facebook post says otherwise) |

Every "Donate" button must go to `#donate`. Do not add a second donation processor without being asked.

## Runtime configuration (.env)

Contact details, the EIN and the form endpoint are **not hard-coded**. They come from `.env` (copy `.env.example`; `.env` is git-ignored):

| Variable | Fills |
|---|---|
| `TVG_EIN` | EIN in the Donate section and the footer |
| `TVG_EMAIL` | Footer email (becomes a mailto: link) |
| `TVG_DUNS`, `TVG_SAM_UEI`, `TVG_CAGE` | D-U-N-S Number, SAM.gov UEI and CAGE code on the Sponsor page. Rows marked `data-cfg-show` stay hidden when blank |
| `TVG_PHONE` | Footer phone (becomes a tel: link) |
| `TVG_ADDRESS` | Footer mailing address |
| `TVG_ASSISTANCE_FORM_URL` | TVG's hosted n8n **Form** for Request Assistance, embedded in an iframe (defaults to the current form) |
| `TVG_VOLUNTEER_FORM_URL` | TVG's hosted n8n **Form** for volunteers, embedded in an iframe (defaults to the current form) |
| `TVG_SPONSOR_FORM_URL` | TVG's hosted n8n **Form** for sponsorship inquiries, embedded on `sponsor.html` (defaults to the current form) |
| `TVG_FORM_ENDPOINT` | n8n **webhook** for the email signup form (an n8n `/form/` URL here is treated as the assistance form) |
| `TVG_GA_ID` | Google Analytics 4 Measurement ID (`G-…`). Blank = GA not loaded |
| `TVG_ONESIGNAL_APP_ID` | OneSignal web push App ID (UUID). Blank = OneSignal not loaded |
| `TVG_ONESIGNAL_SAFARI_WEB_ID` | OneSignal Safari Web ID (`web.onesignal.auto....`), for Safari on Mac. Optional |
| `TVG_CALENDAR_IDS` | Google Calendar IDs for the Events list (blank = the two TVG calendars) |
| `TVG_PORT` | Host port for Docker Compose |
| `TVG_BIND` | Host address the port is published on (keep `127.0.0.1` behind the nginx proxy) |

How it flows: `.env` → (Docker) `docker/40-tvg-config.sh` writes `/tmp/tvg-config.js` at container start and nginx serves it as `/config.js`, or → (no Docker) `scripts/serve.ps1` / `serve.sh` writes `site/config.js` (git-ignored). The page loads `config.js` first, and the main script fills every element with `data-cfg="<key>"`. A blank value leaves the yellow placeholder.

- To add a new configurable value, add it in **all four places**: `.env.example`, `docker/40-tvg-config.sh`, both serve scripts, and a `data-cfg` element (or a `cfg.<key>` read) in `index.html`.
- Values are inserted with `textContent` and escaped in config.js. Never use `innerHTML` with config values.
- Never commit `.env` or `site/config.js`, and never hard-code these values into `index.html`.
- Azure Static Web Apps has no runtime environment for static files. If you deploy there, generate `site/config.js` in the build pipeline from app settings or secrets.

## Events (Google Calendar)

The Events section lists upcoming events **only** from these two public Google Calendars. **Never put an event, a date or a meeting time anywhere else on the page**, including the show section, the sponsor box and program cards. If something should be listed, it goes on the calendar. The one exception is `#year` ("A year of service"): TVG's recurring annual initiatives by **month only**, from Dr. Angie's initiatives list. Never add specific dates, times or places there; it points to `#events` for those.

- `c_27d2c16210ec7e1d5d7c9ee1207d0fcca307dbf27ab4646bca06485d3f7448b4@group.calendar.google.com` (Trinity Vision Events)
- `c_c238e636cb33d53147c4b5d9966cc7bf2f51657f3cb2337a23f0ea3cc4f7c9cd@group.calendar.google.com` (Rotary)

How it works:
- At startup, `docker/40-tvg-config.sh` writes one nginx location per calendar (`/cal/0.ics`, `/cal/1.ics`) that proxies the calendar's public iCal feed. Settings are in `nginx/cal-proxy.conf`: HTTP/1.1, large header buffers for Google, and a 15-minute cache served stale if Google is down. Only allow-listed IDs can be fetched; it is not an open proxy.
- The page loads `site/vendor/ical-1.5.0.min.js` (self-hosted, pinned). `loadEvents()` expands repeating events for the next 60 days, lists each repeating event **once** (next date plus a label like "Every Tuesday"), skips cancelled ones, and shows up to 10.
- All event text is inserted with `textContent`, never `innerHTML`, because it comes from outside.
- Without Docker (serve scripts, Azure SWA, any plain file host) there is no proxy, so `showEmbed()` puts Google's own agenda view of the same two calendars in an iframe instead. The section is never empty. The claude.ai preview page blocks both fetches and iframes, so it shows neither.
- Whatever is on these calendars is public on the site, so keep internal items on a different calendar.

## Placeholders (must be filled before launch)

Placeholders are marked with `class="fill"` (yellow highlight) or the text `add #` / `add EIN` / `add email` and so on. Find them all with:

```
grep -n 'class="fill"\|add #\|add EIN\|add email\|add phone\|add mailing' site/index.html
```

- **Never invent** impact numbers, testimonials, partner names, board members, credentials or financial figures. Ask the user for real values, or leave the placeholder.
- The impact examples on the monthly tiers ("Hot meals for a family" and the rest) are suggestions and still need confirming.

## Forms

- **Request Assistance** is TVG's hosted n8n Form, embedded as an `<iframe id="assistIframe">` written **directly in the HTML** of `get-help.html` (so it works on any host, with no config and even without JavaScript), plus an always-visible "open in a new tab" link. `TVG_ASSISTANCE_FORM_URL` can override the URL at runtime. If the form URL changes permanently, update the iframe `src`, the link `href`, the default in `docker/40-tvg-config.sh` and both serve scripts. The fields are defined in n8n, not in this repo: to change them, edit the form in n8n. Never rebuild that form in the page.
- **Volunteer** is TVG's hosted n8n Form, embedded the same way (`<iframe id="volIframe">` in `volunteer.html`, overridable by `TVG_VOLUNTEER_FORM_URL`). It has no goods or sponsor options; sponsors use the sponsorship form below.
- **Sponsorship inquiry** is TVG's hosted n8n Form, embedded the same way (`<iframe id="sponsorIframe">` in `sponsor.html`, overridable by `TVG_SPONSOR_FORM_URL`). Fields: business or organization, contact name, phone (optional), email, interested in (event sponsorship, in-kind donation, team service day, something else), message (optional).
- Iframe heights are set in CSS to fit each n8n form with no inner scrollbar (`.assist iframe`, `.volbox .assist iframe`, plus phone sizes). If fields are added in n8n, re-measure and raise the heights.
- The **email signup** POSTs JSON to `TVG_FORM_ENDPOINT` (an n8n webhook) with `kind: "newsletter"`. If it is empty, it shows a preview message and sends nothing. See `docs/forms.md`.
- Assistance requests are sensitive. Never log them to analytics, put them in URLs or add scripts that read the iframe.

## Accessibility and quality rules

- **External links open in a new window.** Every `<a href="https://…">` to another site in the HTML gets `target="_blank" rel="noopener"`. A click handler near the end of the script does the same for links the script builds. In-page anchors (`#…`), `mailto:` and `tel:` links stay in the same window.
- Every `<img>` needs meaningful alt text that describes what's actually in the photo.
- Tap targets are at least 44px, inputs use a 16px font, and focus outlines stay visible.
- The layout must not scroll sideways at 360px wide.
- Keep images under ~200 KB each. Add new photos as WebP (see "Performance").
- Respect `prefers-reduced-motion`.

## Testing

No test suite. After any change:
1. Run `docker compose -f docker-compose.yml -f docker-compose.dev.yml up` (or `scripts/serve.ps1`) and open http://localhost:8080. After changing `nginx/default.conf` or `Dockerfile`, run `docker compose up -d --build` and check `docker compose ps` shows it as healthy.
2. Check the browser console for zero errors.
3. Check the layout at 360px, 768px and 1280px wide, in light and dark mode.
4. Click every Donate button and confirm it lands on `#donate` and the payment links open.

## Deploy

- `deploy/nginx/tvg-website.conf` is the **host** nginx reverse proxy for the VPS (HTTP on 80 → `127.0.0.1:8080`, plus the `/.well-known/acme-challenge/` path). Certbot adds HTTPS to it. Keep `TVG_BIND=127.0.0.1` so the container is never exposed directly (Docker port rules bypass ufw).

Docker: `docker compose up -d --build` on the host, with TLS from a reverse proxy in front. Or Azure Static Web Apps, with app location `site`, no API and no build (`skip_app_build: true`). Any static host works as well, since it's just the contents of `site/`.
