#!/bin/sh
# Writes /tmp/tvg-config.js from TVG_* environment variables at container start.
# nginx serves it at /config.js (see nginx/default.conf).
set -eu
esc() { printf '%s' "$1" | tr -d '\r\n' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/</\\u003c/g'; }
cat > /tmp/tvg-config.js <<JS
window.TVG_CONFIG={
  "ein":"$(esc "${TVG_EIN:-}")",
  "email":"$(esc "${TVG_EMAIL:-}")",
  "phone":"$(esc "${TVG_PHONE:-}")",
  "address":"$(esc "${TVG_ADDRESS:-}")",
  "formEndpoint":"$(esc "${TVG_FORM_ENDPOINT:-}")"
};
JS
echo "40-tvg-config.sh: wrote /tmp/tvg-config.js"
