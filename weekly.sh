#!/bin/bash
set -euo pipefail

usage() {
    echo "Usage: $0 <destination_dir> [num_snapshots]"
    echo "  destination_dir: Directory where backups are stored"
    echo "  num_snapshots: Number of weekly snapshots to keep (default: 4)"
    exit 1
}

if [ $# -lt 1 ]; then
    usage
fi

DST="$1"
NUM_WEEKLY="${2:-4}"

if [ ! -d "$DST" ]; then
    echo "Error: Destination directory '$DST' does not exist"
    exit 1
fi

if [ ! -d "$DST/daily.0" ]; then
    echo "Error: No daily.0 backup found at '$DST/daily.0'"
    exit 1
fi

# 0 ─── throw away the oldest snapshot
old="$DST/weekly.$((NUM_WEEKLY-1))"
[ -d "$old" ] && rm -rf --one-file-system "$old"

# 1 ─── rotate the survivors
for ((i=NUM_WEEKLY-1; i>0; i--)); do
    prev="$DST/weekly.$((i-1))"
    curr="$DST/weekly.$i"
    [ -d "$prev" ] && mv -T "$prev" "$curr"
done

# 2 ─── promote the most recent daily backup
cp -al "$DST/daily.0" "$DST/weekly.0"
touch "$DST/weekly.0"