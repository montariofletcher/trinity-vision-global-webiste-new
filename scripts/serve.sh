#!/usr/bin/env sh
# Serves the site folder at http://localhost:8080 without Docker.
# Reads .env (if present) and writes site/config.js, the same way the Docker container does.
cd "$(dirname "$0")/.." || exit 1
python3 - <<'PY'
import json, os
v = {}
if os.path.exists('.env'):
    for line in open('.env', encoding='utf-8'):
        line = line.strip()
        if line and not line.startswith('#') and '=' in line:
            k, val = line.split('=', 1)
            v[k.strip()] = val.strip().strip('"').strip("'")
cfg = {k: v.get('TVG_' + e, '') for k, e in
       [('ein', 'EIN'), ('duns', 'DUNS'), ('samUei', 'SAM_UEI'), ('cage', 'CAGE'), ('email', 'EMAIL'), ('phone', 'PHONE'), ('address', 'ADDRESS'), ('formEndpoint', 'FORM_ENDPOINT')]}
assist = v.get('TVG_ASSISTANCE_FORM_URL', '')
if '/form/' in cfg['formEndpoint']:          # an n8n Form URL is the assistance form, not a webhook
    assist = assist or cfg['formEndpoint']; cfg['formEndpoint'] = ''
cfg['gaId'] = v.get('TVG_GA_ID', '')
cfg['oneSignalAppId'] = v.get('TVG_ONESIGNAL_APP_ID', '')
cfg['oneSignalSafariWebId'] = v.get('TVG_ONESIGNAL_SAFARI_WEB_ID', '')
cfg['volunteerFormUrl'] = v.get('TVG_VOLUNTEER_FORM_URL', '') or 'https://n8n.techsolutionsmadeeasy.com/form/a5e308a3-5f1b-4902-87f3-17f179aaa99d'
cfg['sponsorFormUrl'] = v.get('TVG_SPONSOR_FORM_URL', '') or 'https://n8n.techsolutionsmadeeasy.com/form/eed71248-95bb-44c5-96e9-a42c673557d3'
cfg['assistFormUrl'] = assist or 'https://n8n.techsolutionsmadeeasy.com/form/ce0f0685-0931-4ff8-a8a5-98afbd79c3b2'
open('site/config.js', 'w', encoding='utf-8').write('window.TVG_CONFIG=' + json.dumps(cfg).replace('<', '\\u003c') + ';\n')
print('Wrote site/config.js from .env')
PY
cd site || exit 1
echo "Serving at http://localhost:8080 (Ctrl+C to stop)"
python3 -m http.server 8080
