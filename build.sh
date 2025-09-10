#!/usr/bin/env bash
set -euo pipefail

REPO_URL=${REPO_URL:-"https://github.com/ipxe/ipxe.git"}
REF=${REF:-"master"}

ROOT_DIR=$(cd "$(dirname "$0")" && pwd)
OUT_DIR="$ROOT_DIR/out"
mkdir -p "$OUT_DIR"

echo "[iPXE] Building Docker image ipxe-builder ..."
docker build -t ipxe-builder -f "$ROOT_DIR/Dockerfile" "$ROOT_DIR"

echo "[iPXE] Running build container ..."
docker run --rm \
  -e IPXE_REPO_URL="$REPO_URL" \
  -e IPXE_REF="$REF" \
  -v "$ROOT_DIR/config:/build/config:ro" \
  -v "$OUT_DIR:/out" \
  ipxe-builder

echo "[iPXE] Build complete. Artifacts: $OUT_DIR/ipxe.efi, $OUT_DIR/ipxe.pxe"
