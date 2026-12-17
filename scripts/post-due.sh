#!/usr/bin/env bash
# Posts at most one approved reel whose time has come.
# A reel is approved by putting a file in queue/ named <UTC time>__<video>.txt,
# for example queue/20261217T1000Z__bplus-visitor-proud-dark-v3.mp4.txt,
# whose whole content is the caption. Files are only added after Tom's OK.
set -euo pipefail
now=$(date -u +%Y%m%dT%H%MZ)
for f in $(ls queue/*__*.mp4.txt 2>/dev/null | sort); do
  base=$(basename "$f" .txt)
  at=${base%%__*}; video=${base#*__}
  [[ "$at" =~ ^[0-9]{8}T[0-9]{4}Z$ ]] || { echo "Skipping badly named $f"; continue; }
  [[ "$at" > "$now" ]] && { echo "Not yet: $video at $at (now $now)"; continue; }
  late=$(( ( $(date -u +%s) - $(date -u -d "${at:0:4}-${at:4:2}-${at:6:2} ${at:9:2}:${at:11:2}" +%s) ) / 60 ))
  if [ "$late" -gt 180 ]; then
    echo "$video is $late minutes late; not posting it, moved to failed/"
    mkdir -p failed; git mv "$f" "failed/$(basename "$f")"; git commit -qm "Too late to post $video"; git push -q; continue
  fi
  echo "Posting $video (due $at, $late min late)"
  if VIDEO="$video" CAPTION="$(cat "$f")" bash scripts/publish.sh; then
    mkdir -p posted; git mv "$f" "posted/$(basename "$f")"; git commit -qm "Posted $video"; git push -q
  else
    mkdir -p failed; git mv "$f" "failed/$(basename "$f")"; git commit -qm "Failed to post $video"; git push -q; exit 1
  fi
  exit 0
done
echo "Nothing due."
