#!/usr/bin/env bash
# Read-only: shows which account the token reaches. Posts nothing.
set -euo pipefail
source "$(dirname "$0")/ig-common.sh"
echo "Token type: $TOKEN_KIND"
echo "Instagram account: @$IG_USERNAME"
info=$(curl -s -G "$API/$IG_ID" --data-urlencode "fields=username,media_count" --data-urlencode "access_token=$IG_TOKEN")
printf '%s' "$info" | jq '{username, media_count, error: .error.message}'
lim=$(curl -s -G "$API/$IG_ID/content_publishing_limit" --data-urlencode "fields=quota_usage,config" --data-urlencode "access_token=$IG_TOKEN")
echo "Posting limit check (shows whether posting permission works):"
printf '%s' "$lim" | jq '{data, error: .error.message}'
