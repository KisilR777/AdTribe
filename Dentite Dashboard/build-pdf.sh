#!/usr/bin/env bash
# Regenerate the Dentite MER dashboard PDF from the HTML.
# Usage: ./build-pdf.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
HTML="$DIR/dentite-mer-dashboard.html"
PDF="$DIR/Dentite-MER-Dashboard-Jun8-14.pdf"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

"$CHROME" --headless --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$PDF" "file://$HTML"

echo "Wrote: $PDF"
