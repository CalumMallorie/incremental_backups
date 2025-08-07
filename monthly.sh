#!/bin/bash
set -euo pipefail

usage() {
    echo "Usage: $0 <destination_dir> [num_snapshots]"
    echo "  destination_dir: Directory where backups are stored"
    echo "  num_snapshots: Number of monthly snapshots to keep (default: 12)"
    exit 1
}

if [ $# -lt 1 ]; then
    usage
fi

DST="$1"
NUM_MONTHLY="${2:-12}"

if [ ! -d "$DST" ]; then
    echo "Error: Destination directory '$DST' does not exist"
    exit 1
fi

if [ ! -d "$DST/daily.0" ]; then
    echo "Error: No daily.0 backup found at '$DST/daily.0'"
    exit 1
fi

# 0 ─── delete the oldest month
old="$DST/monthly.$((NUM_MONTHLY-1))"
[ -d "$old" ] && rm -rf --one-file-system "$old"

# 1 ─── rotate the others
for ((i=NUM_MONTHLY-1; i>0; i--)); do
    prev="$DST/monthly.$((i-1))"
    curr="$DST/monthly.$i"
    [ -d "$prev" ] && mv -T "$prev" "$curr"
done

# 2 ─── promote latest daily
cp -al "$DST/daily.0" "$DST/monthly.0"
touch "$DST/monthly.0"