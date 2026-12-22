#!/usr/bin/env bash
set -euo pipefail

FILE="www/index.html"

if [ ! -f "$FILE" ]; then
  echo "Error: $FILE not found. Run this from your repository root."
  exit 1
fi

OLD="let nextD = futureHolidays[0], diff = nextD ? Math.ceil((new Date(nextD) - today) / (1000 * 60 * 60 * 24)) : 0;"
NEW="let nextD = futureHolidays[0], diff = nextD ? Math.round((new Date(nextD + 'T00:00:00') - today) / (1000 * 60 * 60 * 24)) : 0;"

if ! grep -Fq "$OLD" "$FILE"; then
  echo "Target line not found (it may already be updated)."
  exit 0
fi

# Cross-platform in-place replace (works on Linux & macOS)
python3 -c '
import sys
p, old, new = sys.argv[1], sys.argv[2], sys.argv[3]
s = open(p, "r", encoding="utf-8").read()
open(p, "w", encoding="utf-8").write(s.replace(old, new, 1))
' "$FILE" "$OLD" "$NEW"

echo "Updated $FILE successfully:"
grep -n "let nextD = futureHolidays" "$FILE"
