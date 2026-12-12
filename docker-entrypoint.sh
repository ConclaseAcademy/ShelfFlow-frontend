#!/bin/sh

set -eu

: "${API_BASE_URL:=/api}"

printf 'window.RUNTIME_CONFIG = { API_BASE_URL: "%s" };\n' \
  "$API_BASE_URL" \
  > /usr/share/nginx/html/runtime-config.js

exec nginx -g "daemon off;"