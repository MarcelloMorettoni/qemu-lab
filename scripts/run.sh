#!/usr/bin/env bash
# Launch the custom image + cloud-init seed via QEMU.
# SSH on host port 2222 -> guest port 22.
set -euo pipefail

cd "$(dirname "$0")/.."

IMG="${IMG:-packer/output/ubuntu-custom.qcow2}"
SEED="${SEED:-seed.iso}"

if [[ ! -f "$IMG" ]]; then
  echo "Image not found: $IMG. Run scripts/build.sh first." >&2; exit 1
fi
if [[ ! -f "$SEED" ]]; then
  echo "Seed ISO not found: $SEED. Run scripts/make-seed.sh first." >&2; exit 1
fi

# Make a per-run overlay so we don't dirty the golden image.
OVERLAY="run.qcow2"
qemu-img create -f qcow2 -F qcow2 -b "$(realpath "$IMG")" "$OVERLAY" >/dev/null
echo "Overlay: $OVERLAY (backing $IMG)"

# Notes on flags:
#   -enable-kvm  -cpu host        : hardware acceleration + expose host CPU features
#   -drive ...   if=virtio        : paravirtualized disk — much faster than emulated IDE
#   -netdev user  hostfwd=...     : SLIRP user-mode networking; no root, no bridge needed
#   -device virtio-net-pci        : paravirt NIC bound to the netdev
#   seed.iso as a second drive    : cloud-init NoCloud reads cidata from it
#   -nographic                    : serial console on stdio; Ctrl-A then X to quit
qemu-system-x86_64 \
  -enable-kvm \
  -cpu host \
  -smp 2 \
  -m 2048 \
  -drive file="$OVERLAY",if=virtio,format=qcow2 \
  -drive file="$SEED",if=virtio,format=raw \
  -netdev user,id=net0,hostfwd=tcp::2222-:22 \
  -device virtio-net-pci,netdev=net0 \
  -nographic
