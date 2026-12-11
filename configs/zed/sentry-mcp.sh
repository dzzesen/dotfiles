#!/bin/sh
set -eu

host_file="$HOME/.config/zed-secrets/sentry-host"
if [ ! -f "$host_file" ] || [ ! -r "$host_file" ]; then
    printf 'Sentry host file is missing or unreadable: %s\n' "$host_file" >&2
    exit 1
fi

SENTRY_HOST=$(cat "$host_file")
if [ -z "$SENTRY_HOST" ]; then
    printf 'Sentry host file is empty: %s\n' "$host_file" >&2
    exit 1
fi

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

export SENTRY_HOST SENTRY_ACCESS_TOKEN
exec npx -y @sentry/mcp-server@latest
