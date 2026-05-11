#!/usr/bin/env bash
# Remove generated artifacts.
# Default: ephemeral per-run files only (run.qcow2, seed.iso).
# --all : also remove the golden image and packer download cache.
set -euo pipefail

cd "$(dirname "$0")/.."

ALL=false
for arg in "$@"; do
  case $arg in
    --all) ALL=true ;;
    *) echo "Unknown flag: $arg" >&2; exit 1 ;;
  esac
done

removed=0

rm_if_exists() {
  if [[ -e "$1" ]]; then
    rm -rf "$1"
    echo "Removed: $1"
    removed=$((removed + 1))
  fi
}

rm_if_exists run.qcow2
rm_if_exists seed.iso

if $ALL; then
  rm_if_exists packer/output
  rm_if_exists packer/packer_cache
fi

if [[ $removed -eq 0 ]]; then
  echo "Nothing to clean."
else
  echo "Done ($removed item(s) removed)."
fi
