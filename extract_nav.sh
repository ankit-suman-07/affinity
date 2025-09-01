#!/usr/bin/env bash
set -euo pipefail

URL="https://www.amfiindia.com/spages/NAVAll.txt"
OUT="NAVAll.txt"
TSV="schemes.tsv"

echo "Downloading NAV data..."
if ! curl -fsSL "$URL" -o "$OUT"; then
  echo "Download failed. Please check your internet or try again."
  exit 1
fi

if ! grep -q "Scheme Code" "$OUT"; then
  echo "Downloaded file doesn't look like NAVAll.txt (missing expected header)."
  exit 1
fi

echo "Parsing Scheme Name and NAV to TSV..."

awk -F '[|;]' '
  NR>1 && NF>=5 && $4!="" && $5 ~ /^[0-9]+([.][0-9]+)?$/ {
    gsub(/^[ \t]+|[ \t]+$/, "", $4);  # trim Scheme Name
    print $4 "\t" $5
  }
' "$OUT" > "$TSV"

lines=$(wc -l < "$TSV" | tr -d " ")
echo "Done. Wrote $lines rows to $TSV"
