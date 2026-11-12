#!/bin/sh
set -eu

token_file="$HOME/.config/zed-secrets/sentry-token"
if [ ! -f "$token_file" ] || [ ! -r "$token_file" ]; then
    printf 'Sentry token file is missing or unreadable: %s\n' "$token_file" >&2
    exit 1
fi

SENTRY_ACCESS_TOKEN=$(cat "$token_file")
if [ -z "$SENTRY_ACCESS_TOKEN" ]; then
    printf 'Sentry token file is empty: %s\n' "$token_file" >&2
    exit 1
fi

export SENTRY_ACCESS_TOKEN
exec npx -y @sentry/mcp-server@latest
