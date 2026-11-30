#!/usr/bin/env bash
set -euo pipefail
directory=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
offline=$'airplaneMode=1\nwifi=3\nmobileData=null\nWifi is disabled\nActive default network: none'
printf '%s\n' "$offline" | awk -f "$directory/Check-CiOfflineNetwork.awk"
for invalid in \
  $'airplaneMode=1\nwifi=0\nmobileData=0\nWifi is disabled\nActive default network: 101' \
  $'airplaneMode=1\nWifi is enabled\nActive default network: none' \
  $'airplaneMode=0\nWifi is disabled\nActive default network: none' \
  $'airplaneMode=1\nWifi is disabled\nUnknown connectivity dump format' \
  $'airplaneMode=1\nWifi is disabled\nActive default network: none\nActive default network: 101'; do
  if printf '%s\n' "$invalid" | awk -f "$directory/Check-CiOfflineNetwork.awk"; then
    echo 'Active, missing, conflicting or unknown network state was accepted.' >&2
    exit 1
  fi
done
echo 'PASS: actual offline state; rejects active network even with disabled settings, enabled radio, unknown and duplicate states. No device calls.'
