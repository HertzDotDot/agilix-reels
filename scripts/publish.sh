#!/usr/bin/env bash
# Publishes one reel from videos/ through the official Instagram API
# (Instagram API with Instagram Login). Needs the IG_ACCESS_TOKEN secret.
set -euo pipefail
API="https://graph.instagram.com"
[ -n "${IG_TOKEN:-}" ] || { echo "No IG_ACCESS_TOKEN secret yet"; exit 1; }
[[ "$VIDEO" =~ ^[A-Za-z0-9._-]+\.mp4$ ]] || { echo "Video name must be a plain .mp4 file name"; exit 1; }
[ -f "videos/$VIDEO" ] || { echo "videos/$VIDEO is not in the repo"; exit 1; }

owner_lc=$(printf '%s' "$OWNER" | tr 'A-Z' 'a-z')
URL="https://${owner_lc}.github.io/${REPO}/videos/${VIDEO}"
code=$(curl -s -o /dev/null -w '%{http_code}' -I "$URL")
[ "$code" = 200 ] || { echo "Video link is not public yet (HTTP $code): $URL. Is GitHub Pages on?"; exit 1; }

me=$(curl -s -G "$API/me" --data-urlencode "fields=user_id,username" --data-urlencode "access_token=$IG_TOKEN")
IG_ID=$(printf '%s' "$me" | jq -r '.user_id // empty')
[ -n "$IG_ID" ] || { printf '%s' "$me" | jq '.error'; exit 1; }
echo "Posting as @$(printf '%s' "$me" | jq -r .username)"

cont=$(curl -s -X POST "$API/$IG_ID/media" \
  --data-urlencode "media_type=REELS" \
  --data-urlencode "video_url=$URL" \
  --data-urlencode "caption=$CAPTION" \
  --data-urlencode "access_token=$IG_TOKEN")
CID=$(printf '%s' "$cont" | jq -r '.id // empty')
[ -n "$CID" ] || { printf '%s' "$cont" | jq '.error'; exit 1; }

sc=""
for _ in $(seq 1 60); do
  st=$(curl -s -G "$API/$CID" --data-urlencode "fields=status_code,status" --data-urlencode "access_token=$IG_TOKEN")
  sc=$(printf '%s' "$st" | jq -r '.status_code // empty')
  echo "Instagram processing: ${sc:-unknown}"
  if [ "$sc" = "FINISHED" ]; then break; fi
  if [ "$sc" = "ERROR" ] || [ "$sc" = "EXPIRED" ]; then printf '%s' "$st" | jq '{status_code, status}'; exit 1; fi
  sleep 10
done
[ "$sc" = "FINISHED" ] || { echo "Instagram took too long to process the video"; exit 1; }

pub=$(curl -s -X POST "$API/$IG_ID/media_publish" --data-urlencode "creation_id=$CID" --data-urlencode "access_token=$IG_TOKEN")
MID=$(printf '%s' "$pub" | jq -r '.id // empty')
[ -n "$MID" ] || { printf '%s' "$pub" | jq '.error'; exit 1; }
echo "Published. Instagram media id: $MID"
