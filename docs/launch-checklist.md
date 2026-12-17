# Launch checklist

## Content (owner: TVG)
- [ ] `TVG_EIN` set in `.env` on the server
- [ ] `TVG_EMAIL`, `TVG_PHONE` and `TVG_ADDRESS` set in `.env` on the server
- [x] Impact figures added: 2,000 meals a year, 100 outreach days, 2,500 backpacks
- [ ] Monthly tier impact examples confirmed or rewritten
- [ ] Rights to all photos and the logo confirmed (they came from the third-party proposal's files)
- [ ] Decide whether to add an opioid prevention / health education program card
- [x] Removed the "Yellow figures are placeholders" note
- [ ] Remove the "Impact examples are suggestions" note once the monthly tier examples are confirmed

## Technical
- [ ] Request Assistance and Volunteer forms load in the page, and a test submission of each reaches the team
- [ ] `TVG_FORM_ENDPOINT` set to an n8n webhook for the volunteer and newsletter forms; each form tested end to end (see `docs/forms.md`)
- [ ] CORS and spam protection set on the webhook
- [ ] Each payment link tested: Zeffy, PayPal one-time, Cash App, PayPal.Me, all four monthly plans, yard sale vendor button
- [ ] Zoom link still current
- [ ] Both Google Calendars reviewed: nothing internal or private, since everything on them shows on the site
- [ ] Events list loads on the live server (needs outbound HTTPS from the container to calendar.google.com)
- [ ] Privacy policy link points to a live page on the new host
- [ ] Zero console errors; layout checked at 360 / 768 / 1280px in light and dark mode
- [x] Favicon and app icons added (PWA)
- [ ] Social preview image (og:image) added
- [ ] Site served over https (required for the installable app and offline mode)
- [ ] Test install on Android/Chrome and iPhone (Share → Add to Home Screen)
- [ ] Google Analytics 4: property and web stream created, `TVG_GA_ID` set on the server, Enhanced measurement on, and a visit shows in Realtime
- [ ] OneSignal: web app created (Custom Code setup, Site URL = https://tvgcares.org), `TVG_ONESIGNAL_APP_ID` and `TVG_ONESIGNAL_SAFARI_WEB_ID` set on the server, test notification received on desktop and Android
- [ ] Privacy policy updated to mention Google Analytics and push notifications
- [ ] DNS for www.trinityvisionglobal.com moved, plus redirects from old WordPress URLs (/donate-join/, /request-assistance/, /mission-statement/ and so on)
