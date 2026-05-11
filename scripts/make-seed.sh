#!/usr/bin/env bash
# Build the cloud-init seed ISO (NoCloud datasource).
# Requires: cloud-image-utils  (provides cloud-localds)
#           OR xorriso / genisoimage as a fallback.
set -euo pipefail

cd "$(dirname "$0")/.."

OUT="seed.iso"
UD="cloud-init/user-data"
MD="cloud-init/meta-data"

if command -v cloud-localds >/dev/null; then
  cloud-localds "$OUT" "$UD" "$MD"
elif command -v genisoimage >/dev/null; then
  # cd into cloud-init/ so genisoimage places files at ISO root, not cloud-init/.
  (cd cloud-init && genisoimage -output "../$OUT" \
    -volid cidata -joliet -rock \
    user-data meta-data)
else
  echo "Need cloud-localds (apt install cloud-image-utils) or genisoimage." >&2
  exit 1
fi

echo "Wrote $OUT"
