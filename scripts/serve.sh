#!/usr/bin/env sh
# Serves the site folder at http://localhost:8080
cd "$(dirname "$0")/../site" || exit 1
echo "Serving at http://localhost:8080 (Ctrl+C to stop)"
python3 -m http.server 8080
