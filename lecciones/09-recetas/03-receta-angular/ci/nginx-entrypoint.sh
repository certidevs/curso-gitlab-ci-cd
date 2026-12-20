#!/bin/sh
set -eu

api_base_url="${API_BASE_URL:-/api}"
case "$api_base_url" in
  *[!A-Za-z0-9:/._-]*)
    printf 'API_BASE_URL contiene caracteres no admitidos\n' >&2
    exit 1
    ;;
esac

printf 'window.runtimeConfig = { apiBaseUrl: "%s" };\n' "$api_base_url" > /usr/share/nginx/html/config.js
exec nginx -g 'daemon off;'
