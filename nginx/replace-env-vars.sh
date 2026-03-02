#!/bin/sh

# Replaces environment variables in the bundle's index.html file with their respective values.
# Also updates nginx port to match Railway's PORT variable.
# This script is automatically picked up by the nginx entrypoint on startup.

set -e

# --- Railway PORT support ---
# Railway injects a PORT env variable; nginx must listen on it.
NGINX_CONF="/etc/nginx/conf.d/default.conf"
LISTEN_PORT="${PORT:-80}"
if [ "$LISTEN_PORT" != "80" ]; then
  echo "Updating nginx to listen on port $LISTEN_PORT (Railway PORT)"
  sed -i "s/listen\s*80/listen $LISTEN_PORT/" "$NGINX_CONF"
else
  echo "Using default nginx port 80"
fi

# --- Index.html environment variable replacement ---
INDEX_BUNDLE_PATH="/app/dashboard/index.html"

# Function to replace environment variables
replace_env_var() {
  var_name=$1
  var_value=$(eval echo \$"$var_name")
  if [ -n "$var_value" ]; then
    echo "Setting $var_name to: $var_value"
    sed -i "s#$var_name: \".*\"#$var_name: \"$var_value\"#" "$INDEX_BUNDLE_PATH"
  else
    echo "No $var_name provided, using defaults."
  fi
}

# Replace each environment variable
replace_env_var "API_URL"
replace_env_var "APP_MOUNT_URI"
replace_env_var "APPS_MARKETPLACE_API_URL"
replace_env_var "EXTENSIONS_API_URL"
replace_env_var "APPS_TUNNEL_URL_KEYWORDS"
replace_env_var "IS_CLOUD_INSTANCE"
replace_env_var "LOCALE_CODE"

echo "Environment variable replacement complete."
