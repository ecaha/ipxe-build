#!/usr/bin/env bash
set -euo pipefail

# Inputs
IPXE_REPO_URL=${IPXE_REPO_URL:-"https://github.com/ipxe/ipxe.git"}
IPXE_REF=${IPXE_REF:-"master"}
CUSTOM_DEFAULTS=${CUSTOM_DEFAULTS:-"/build/config/defaults.ipxe"}
OUT_DIR=${OUT_DIR:-"/out"}

echo "Cloning iPXE from ${IPXE_REPO_URL} (${IPXE_REF}) ..."
rm -rf /src/ipxe
# Do a full clone and fetch tags so version detection works correctly
git clone "$IPXE_REPO_URL" /src/ipxe
cd /src/ipxe
git fetch --tags --force
# Checkout the requested ref (branch, tag, or commit)
git checkout -q "$IPXE_REF" || git checkout -q "$IPXE_REF" || true

cd /src/ipxe/src

# Optionally copy custom defaults.ipxe if provided
if [ -f "$CUSTOM_DEFAULTS" ]; then
  echo "Applying custom defaults from $CUSTOM_DEFAULTS"
  mkdir -p config
  cp "$CUSTOM_DEFAULTS" config/defaults.ipxe
fi

echo "Building iPXE (UEFI: bin-x86_64-efi/ipxe.efi, BIOS: bin/ipxe.pxe) ..."
make V=1 -j"$(nproc)" bin-x86_64-efi/ipxe.efi EMBED=config/defaults.ipxe
make V=1 -j"$(nproc)" bin/ipxe.pxe EMBED=config/defaults.ipxe

mkdir -p "$OUT_DIR"
cp -v bin-x86_64-efi/ipxe.efi "$OUT_DIR/"
cp -v bin/ipxe.pxe "$OUT_DIR/"

echo "Artifacts copied to $OUT_DIR"
