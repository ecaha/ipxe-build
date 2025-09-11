#!/usr/bin/env bash
set -euo pipefail

# Inputs
IPXE_REPO_URL=${IPXE_REPO_URL:-"https://github.com/ipxe/ipxe.git"}
IPXE_REF=${IPXE_REF:-"master"}
CUSTOM_DEFAULTS=${CUSTOM_DEFAULTS:-"/build/config/defaults.ipxe"}
OUT_DIR=${OUT_DIR:-"/out"}
# Boot server variables (host and port) for rewriting URLs inside defaults.ipxe
BOOT_SERVER=${BOOT_SERVER:-"192.168.110.1"}
BOOT_PORT=${BOOT_PORT:-"8088"}
REPRODUCIBLE=${REPRODUCIBLE:-"1"}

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
  # Rewrite boot host occurrences to the provided server:port (omit :port if 80)
  if [ -n "${BOOT_SERVER}" ]; then
    PORT_FRAGMENT=""
    if [ "${BOOT_PORT}" != "80" ] && [ -n "${BOOT_PORT}" ]; then
      PORT_FRAGMENT=":${BOOT_PORT}"
    fi
    sed \
      -e "s|http://boot.example.com|http://${BOOT_SERVER}${PORT_FRAGMENT}|g" \
      -e "s|http://boot-master.example.com|http://${BOOT_SERVER}${PORT_FRAGMENT}|g" \
      "$CUSTOM_DEFAULTS" > config/defaults.ipxe
  else
    cp "$CUSTOM_DEFAULTS" config/defaults.ipxe
  fi
fi

echo "Building iPXE (UEFI: bin-x86_64-efi/ipxe.efi, BIOS: bin/ipxe.pxe) ..."
if [ "${REPRODUCIBLE}" = "1" ]; then
  # Use latest commit timestamp from iPXE repo for reproducible builds
  export SOURCE_DATE_EPOCH=$(git log -1 --format=%ct)
fi
make V=1 -j"$(nproc)" bin-x86_64-efi/ipxe.efi EMBED=config/defaults.ipxe
make V=1 -j"$(nproc)" bin/ipxe.pxe EMBED=config/defaults.ipxe

mkdir -p "$OUT_DIR"
IPXE_COMMIT=$(git rev-parse --short=12 HEAD || true)
TS_EPOCH=$(date -u +%s)
REF_SANITIZED=${IPXE_REF//\//-}

# Versioned filenames
UEFI_NAME="ipxe-${REF_SANITIZED}-${IPXE_COMMIT}-x86_64.efi"
BIOS_NAME="ipxe-${REF_SANITIZED}-${IPXE_COMMIT}.pxe"

cp -v bin-x86_64-efi/ipxe.efi "$OUT_DIR/${UEFI_NAME}"
cp -v bin/ipxe.pxe "$OUT_DIR/${BIOS_NAME}"

# Also keep generic names for backward compatibility
cp -v bin-x86_64-efi/ipxe.efi "$OUT_DIR/ipxe.efi"
cp -v bin/ipxe.pxe "$OUT_DIR/ipxe.pxe"

# Export the embedded defaults for debugging/verification
if [ -f config/defaults.ipxe ]; then
  cp -v config/defaults.ipxe "$OUT_DIR/embedded-defaults.ipxe" || true
fi

(
  echo "ipxe_build_ref=${IPXE_REF}"
  echo "ipxe_commit=${IPXE_COMMIT}"
  echo "boot_server=${BOOT_SERVER}"
  echo "boot_port=${BOOT_PORT}"
  echo "reproducible=${REPRODUCIBLE}"
  echo "source_date_epoch=${SOURCE_DATE_EPOCH:-}";
  echo "timestamp_epoch=${TS_EPOCH}";
) > "$OUT_DIR/build-info.txt"

(
  cd "$OUT_DIR" && sha256sum "${UEFI_NAME}" "${BIOS_NAME}" ipxe.efi ipxe.pxe > SHA256SUMS
) || true

echo "Artifacts copied to $OUT_DIR"
