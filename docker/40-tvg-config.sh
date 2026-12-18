#!/bin/sh
# Runs at container start (before nginx):
#  1. Writes /tmp/tvg-config.js from TVG_* environment variables (served as /config.js).
#  2. Writes /tmp/tvg-cal.conf: one nginx proxy location per Google Calendar in
#     TVG_CALENDAR_IDS, served as /cal/0.ics, /cal/1.ics ... Only these calendars can be fetched.
set -eu

DEFAULT_CALS="c_27d2c16210ec7e1d5d7c9ee1207d0fcca307dbf27ab4646bca06485d3f7448b4@group.calendar.google.com,c_c238e636cb33d53147c4b5d9966cc7bf2f51657f3cb2337a23f0ea3cc4f7c9cd@group.calendar.google.com"
CALS="${TVG_CALENDAR_IDS:-$DEFAULT_CALS}"

# Assistance requests: TVG's hosted n8n form, embedded on the page.
DEFAULT_ASSIST="https://n8n.techsolutionsmadeeasy.com/form/ce0f0685-0931-4ff8-a8a5-98afbd79c3b2"
ASSIST="${TVG_ASSISTANCE_FORM_URL:-}"
WEBHOOK="${TVG_FORM_ENDPOINT:-}"
# An n8n Form URL (/form/...) put in TVG_FORM_ENDPOINT is the assistance form, not a webhook.
case "$WEBHOOK" in */form/*) [ -n "$ASSIST" ] || ASSIST="$WEBHOOK"; WEBHOOK="" ;; esac
[ -n "$ASSIST" ] || ASSIST="$DEFAULT_ASSIST"

# Volunteer: TVG's hosted n8n form, embedded on the page.
VOLUNTEER="${TVG_VOLUNTEER_FORM_URL:-https://n8n.techsolutionsmadeeasy.com/form/a5e308a3-5f1b-4902-87f3-17f179aaa99d}"
SPONSOR="${TVG_SPONSOR_FORM_URL:-https://n8n.techsolutionsmadeeasy.com/form/eed71248-95bb-44c5-96e9-a42c673557d3}"

esc() { printf '%s' "$1" | tr -d '\r\n' | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/</\\u003c/g'; }

# DNS resolver for nginx (IPv4 nameservers from resolv.conf; fall back to public DNS)
NS=$(awk '/^nameserver/ && $2 ~ /^[0-9.]+$/ {printf "%s ", $2}' /etc/resolv.conf 2>/dev/null || true)
[ -n "$NS" ] || NS="1.1.1.1 8.8.8.8"

n=0
: > /tmp/tvg-cal.conf
printf 'resolver %svalid=300s ipv6=off;\nresolver_timeout 5s;\n' "$NS" >> /tmp/tvg-cal.conf
OLDIFS=$IFS; IFS=','
for id in $CALS; do
  id=$(printf '%s' "$id" | tr -d ' \r\n')
  [ -n "$id" ] || continue
  # Only accept real-looking calendar IDs, so .env can't inject nginx config
  if ! printf '%s' "$id" | grep -Eq '^[A-Za-z0-9._+-]+@[A-Za-z0-9.-]+$'; then
    echo "40-tvg-config.sh: skipping invalid calendar id" >&2; continue
  fi
  enc=$(printf '%s' "$id" | sed 's/@/%40/')
  cat >> /tmp/tvg-cal.conf <<CONF
location = /cal/$n.ics {
    set \$tvg_cal "https://calendar.google.com/calendar/ical/$enc/public/basic.ics";
    proxy_pass \$tvg_cal;
    include /etc/nginx/tvg-cal-proxy.conf;
}
CONF
  n=$((n+1))
done
IFS=$OLDIFS

cat > /tmp/tvg-config.js <<JS
window.TVG_CONFIG={
  "ein":"$(esc "${TVG_EIN:-}")",
  "duns":"$(esc "${TVG_DUNS:-}")",
  "samUei":"$(esc "${TVG_SAM_UEI:-}")",
  "cage":"$(esc "${TVG_CAGE:-}")",
  "email":"$(esc "${TVG_EMAIL:-}")",
  "phone":"$(esc "${TVG_PHONE:-}")",
  "address":"$(esc "${TVG_ADDRESS:-}")",
  "formEndpoint":"$(esc "$WEBHOOK")",
  "assistFormUrl":"$(esc "$ASSIST")",
  "volunteerFormUrl":"$(esc "$VOLUNTEER")",
  "sponsorFormUrl":"$(esc "$SPONSOR")",
  "gaId":"$(esc "${TVG_GA_ID:-}")",
  "oneSignalAppId":"$(esc "${TVG_ONESIGNAL_APP_ID:-}")",
  "oneSignalSafariWebId":"$(esc "${TVG_ONESIGNAL_SAFARI_WEB_ID:-}")",
  "calendars":$n
};
JS
echo "40-tvg-config.sh: wrote /tmp/tvg-config.js and $n calendar feed(s)"
