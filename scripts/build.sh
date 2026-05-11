#!/usr/bin/env bash
# Build the custom image with Packer.
# Requires: packer, qemu-system-x86, ansible, kvm permission on /dev/kvm.
set -euo pipefail

cd "$(dirname "$0")/../packer"

# Install plugins on first run (idempotent).
packer init .

# Validate before spending build time.
packer validate .

# Build.
packer build .

echo
echo "Image written to: $(pwd)/output/ubuntu-custom.qcow2"
