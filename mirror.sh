#!/usr/bin/env bash
# Copies the two files of the United States Treasury's sanctions list (OFAC's
# "SDN" list) from their publisher into this folder, and writes READ.json:
# when they were read and the SHA-256 of each. A file that did not arrive
# whole is never kept: the last good copy stays.
set -euo pipefail

BASE="https://sanctionslistservice.ofac.treas.gov/api/PublicationPreview/exports"
HOST="sanctionslistservice.ofac.treas.gov"
NEW="$(mktemp -d)"
trap 'rm -rf "$NEW"' EXIT

sha() { if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
size() { wc -c < "$1" | tr -d ' '; }
# Both files end with the old end-of-file character (0x1A), after any line ends.
whole() { [ "$(tail -c 16 "$1" | tr -d '\r\n ' | tail -c 1 | od -An -tx1 | tr -d ' \n')" = "1a" ]; }

for file in SDN.CSV SDN_COMMENTS.CSV; do
  # Asked of the publisher over https only. The publisher hands the file out
  # from its own storage by a redirect, which is followed over https only.
  curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
    --max-time 180 --retry 3 --retry-delay 10 --user-agent "sanctions-list-mirror" \
    --output "$NEW/$file" "$BASE/$file"
  whole "$NEW/$file" || { echo "refused: $file did not arrive whole (no end mark)" >&2; exit 1; }
done

# The real files: about 5.9 MB with 19,600 lines, and about 48 KB (Dec 2026).
[ "$(size "$NEW/SDN.CSV")" -ge 2000000 ] || { echo "refused: SDN.CSV is too short" >&2; exit 1; }
[ "$(wc -l < "$NEW/SDN.CSV")" -ge 5000 ] || { echo "refused: SDN.CSV has too few lines" >&2; exit 1; }
[ "$(size "$NEW/SDN_COMMENTS.CSV")" -ge 1000 ] || { echo "refused: SDN_COMMENTS.CSV is too short" >&2; exit 1; }

mv "$NEW/SDN.CSV" SDN.CSV
mv "$NEW/SDN_COMMENTS.CSV" SDN_COMMENTS.CSV
cat > READ.json <<JSON
{
  "readAt": $(date +%s),
  "from": "$HOST",
  "files": {
    "SDN.CSV": { "sha256": "$(sha SDN.CSV)", "bytes": $(size SDN.CSV) },
    "SDN_COMMENTS.CSV": { "sha256": "$(sha SDN_COMMENTS.CSV)", "bytes": $(size SDN_COMMENTS.CSV) }
  }
}
JSON
echo "read whole: SDN.CSV $(size SDN.CSV) bytes, SDN_COMMENTS.CSV $(size SDN_COMMENTS.CSV) bytes"
