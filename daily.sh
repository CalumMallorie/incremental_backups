#!/bin/bash
set -euo pipefail

usage() {
    echo "Usage: $0 <source_dir> <destination_dir> [num_snapshots] [rsync_path]"
    echo "  source_dir: Directory to backup"
    echo "  destination_dir: Directory to store backups"
    echo "  num_snapshots: Number of daily snapshots to keep (default: 7)"
    echo "  rsync_path: Path to rsync binary (default: rsync)"
    exit 1
}

if [ $# -lt 2 ]; then
    usage
fi

SRC="$1"
DST="$2"
NUM_DAILY="${3:-7}"
RSYNC="${4:-rsync}"

if [ ! -d "$SRC" ]; then
    echo "Error: Source directory '$SRC' does not exist"
    exit 1
fi

if ! command -v "$RSYNC" >/dev/null 2>&1; then
    echo "Error: rsync command '$RSYNC' not found in PATH"
    exit 1
fi

# 1 – Remove the oldest snapshot, if it’s there
[ -d "$DST/daily.$((NUM_DAILY-1))" ] && rm -rf --one-file-system "$DST/daily.$((NUM_DAILY-1))"

# 2 – Rotate the remainder
for ((i=NUM_DAILY-1; i>0; i--)); do
    if [ -d "$DST/daily.$((i - 1))" ]; then
        mv -T "$DST/daily.$((i - 1))" "$DST/daily.$i"
    fi
done

# 3 – Create today’s snapshot
$RSYNC -a --delete --link-dest="$DST/daily.1" "$SRC" "$DST/daily.0"
touch "$DST/daily.0"