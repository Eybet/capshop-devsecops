#!/bin/sh
# Usage : scripts/trivy.sh <image> [options trivy...]
# Analyse une image locale SANS monter docker.sock : on l'exporte en archive puis on scanne l'archive.
set -e
IMG="$1"; shift
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
docker save "$IMG" -o "$TMP/image.tar"
docker run --rm -v "$TMP":/work:ro -v trivy-cache:/root/.cache \
  aquasec/trivy:0.57.1 image --input /work/image.tar "$@"
