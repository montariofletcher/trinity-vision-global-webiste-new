# Trinity Vision Global website: static site served by nginx (runs as non-root)
FROM nginxinc/nginx-unprivileged:1.27-alpine

LABEL org.opencontainers.image.title="tvg-website" \
      org.opencontainers.image.description="Trinity Vision Global, Inc. public website" \
      org.opencontainers.image.vendor="Trinity Vision Global, Inc."

# Server config: redirects from old WordPress URLs, caching, security headers
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY nginx/cal-proxy.conf /etc/nginx/tvg-cal-proxy.conf

# Generates /config.js from TVG_* environment variables at startup
COPY docker/40-tvg-config.sh /docker-entrypoint.d/40-tvg-config.sh
# chmod as root, then back to the image's unprivileged nginx user (uid 101).
# (Avoids COPY --chmod so the image also builds with Docker's classic builder, without buildx.)
USER root
RUN chmod 755 /docker-entrypoint.d/40-tvg-config.sh
USER 101

# Site files (staticwebapp.config.json is Azure-only; .dockerignore leaves it out)
COPY site/ /usr/share/nginx/html/

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q --spider http://127.0.0.1:8080/healthz || exit 1
