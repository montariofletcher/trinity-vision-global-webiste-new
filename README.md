# Trinity Vision Global website

A static, single-page site for Trinity Vision Global, Inc., a 501(c)(3) global nonprofit based in Middle Georgia and metro Atlanta.

## Quick start (Windows)

```powershell
.\scripts\serve.ps1
```

Then open http://localhost:8080. On macOS/Linux, run `./scripts/serve.sh`.

## Docker

Requires Docker Desktop (Compose v2).

```powershell
docker compose up -d --build      # build and run at http://localhost:8080
docker compose logs -f            # follow logs
docker compose down               # stop
```

- **Live editing:** `docker compose -f docker-compose.yml -f docker-compose.dev.yml up` serves `site/` straight from disk, so a browser refresh shows your edits with no rebuild.
- **Settings:** copy `.env.example` to `.env` and fill in `TVG_EIN`, `TVG_EMAIL`, `TVG_PHONE`, `TVG_ADDRESS`, `TVG_FORM_ENDPOINT` and, if you need a different port, `TVG_PORT`. The container reads them at startup, so after editing `.env` run `docker compose up -d` (no rebuild needed). Blank values keep the yellow placeholders.
- **Events** are pulled live from TVG's two public Google Calendars, through a cached proxy in the container. See "Events" in `CLAUDE.md`.
- The image is `nginxinc/nginx-unprivileged:1.27-alpine`. It runs as a non-root user with a read-only filesystem, and its health check is `/healthz`.
- Old WordPress URLs (`/donate-join/`, `/request-assistance/` and others) redirect to the matching section. The redirects are in `nginx/default.conf`.

## Analytics and push notifications

Set `TVG_GA_ID` (Google Analytics 4) and `TVG_ONESIGNAL_APP_ID` (OneSignal web push) in `.env`, then run `docker compose up -d`. Both stay off until set. See "Analytics and push notifications" in `CLAUDE.md`.

## Progressive web app

The site can be installed on phones and computers (Chrome or Edge: the install icon in the address bar or the footer button; iPhone: Share → Add to Home Screen), and it keeps working offline with the last content it loaded. It needs https in production. See "Progressive web app" in `CLAUDE.md`.

## Working with Claude Code

Open this folder in Claude Code. `CLAUDE.md` gives Claude the project context, brand, live payment links and rules.

- `/launch-check` audits the site against `docs/launch-checklist.md` and reports what's left.

## Structure

```
site/                       the deployable website
  index.html                the whole site (HTML, CSS, JS)
  img/                      photos and logo
  staticwebapp.config.json  Azure Static Web Apps config
docs/
  forms.md                  form → n8n webhook contract
  launch-checklist.md       go-live checklist
scripts/
  serve.ps1 / serve.sh      local preview server (no Docker)
nginx/default.conf          nginx config for the container
Dockerfile                  container image
docker-compose.yml          run the container
docker-compose.dev.yml      dev override: live-mounts site/
.claude/commands/           Claude Code slash commands
```

## Deploy

**VPS (Docker + host nginx + Certbot):**

```bash
git clone <repo> ~/trinity-vision-global-webiste-new && cd ~/trinity-vision-global-webiste-new
cp .env.example .env && nano .env          # keep TVG_BIND=127.0.0.1
docker compose up -d --build

sudo cp deploy/nginx/tvg-website.conf /etc/nginx/sites-available/
sudo ln -s /etc/nginx/sites-available/tvg-website.conf /etc/nginx/sites-enabled/
sudo mkdir -p /var/www/certbot
sudo nginx -t && sudo systemctl reload nginx
sudo certbot --nginx -d trinityvisionglobal.com -d www.trinityvisionglobal.com
```

The container listens only on `127.0.0.1:8080`; nginx on the host is the only way in. DNS for both names must point at the VPS before running Certbot.

**Azure Static Web Apps:** create an Azure Static Web App pointing at this repo, with app location `site`, API location empty and output location empty. Or upload the contents of `site/` to any static host.
