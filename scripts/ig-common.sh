#!/usr/bin/env bash
# Shared setup for the Instagram scripts. Works with both kinds of token:
#  - Unified login (system user token, graph.facebook.com): the account comes
#    from /me/assigned_instagram_accounts.
#  - Instagram login (graph.instagram.com): the account comes from /me.
# Sets API (base URL), IG_ID (Instagram account id) and IG_USERNAME.
# Optional: IG_ACCOUNT_ID picks one account when the token covers several.
set -euo pipefail
FB_API="https://graph.facebook.com/${GRAPH_VERSION:-v27.0}"
IGL_API="https://graph.instagram.com"
[ -n "${IG_TOKEN:-}" ] || { echo "No IG_ACCESS_TOKEN secret yet"; exit 1; }

API=""; IG_ID=""; IG_USERNAME=""
accts=$(curl -s -G "$FB_API/me/assigned_instagram_accounts" \
  --data-urlencode "fields=id,username" --data-urlencode "access_token=$IG_TOKEN")
if printf '%s' "$accts" | jq -e '.data | length > 0' > /dev/null 2>&1; then
  API="$FB_API"
  if [ -n "${IG_ACCOUNT_ID:-}" ]; then
    pick=$(printf '%s' "$accts" | jq -c --arg id "$IG_ACCOUNT_ID" '.data[] | select(.id == $id)')
  else
    pick=$(printf '%s' "$accts" | jq -c '.data[0]')
    n=$(printf '%s' "$accts" | jq '.data | length')
    [ "$n" = 1 ] || echo "Token covers $n Instagram accounts; using the first. Set IG_ACCOUNT_ID to choose."
  fi
  [ -n "$pick" ] || { echo "IG_ACCOUNT_ID is not one of the token's accounts"; exit 1; }
  IG_ID=$(printf '%s' "$pick" | jq -r .id)
  IG_USERNAME=$(printf '%s' "$pick" | jq -r .username)
  TOKEN_KIND="Unified login (system user token)"
else
  me=$(curl -s -G "$IGL_API/me" --data-urlencode "fields=user_id,username" --data-urlencode "access_token=$IG_TOKEN")
  if printf '%s' "$me" | jq -e '.user_id' > /dev/null 2>&1; then
    API="$IGL_API"
    IG_ID=$(printf '%s' "$me" | jq -r .user_id)
    IG_USERNAME=$(printf '%s' "$me" | jq -r .username)
    TOKEN_KIND="Instagram login"
  else
    echo "The token did not work with either Instagram API."
    echo "Unified login said: $(printf '%s' "$accts" | jq -r '.error.message // "no Instagram account shared with this token"')"
    echo "Instagram login said: $(printf '%s' "$me" | jq -r '.error.message // "unknown"')"
    exit 1
  fi
fi
export API IG_ID IG_USERNAME TOKEN_KIND
