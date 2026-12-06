#!/bin/sh
# Barrière de scan : échoue s'il reste une CVE CRITICAL corrigeable.
set -e
IMG="$1"
[ -z "$IMG" ] && { echo "usage: $0 <image>"; exit 2; }
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
docker save "$IMG" -o "$TMP/image.tar"
# copie le .trivyignore dans le dossier monté (ou un vide s'il n'existe pas)
cp .trivyignore "$TMP/.trivyignore" 2>/dev/null || : > "$TMP/.trivyignore"
docker run --rm -v "$TMP":/work:ro -v trivy-cache:/root/.cache \
  aquasec/trivy:0.57.1 image \
    --input /work/image.tar \
    --severity CRITICAL \
    --ignore-unfixed \
    --ignorefile /work/.trivyignore \
    --exit-code 1 \
    --quiet
echo "Barriere OK : aucune CVE CRITICAL corrigeable dans $IMG."