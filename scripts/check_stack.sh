#!/bin/sh
# Usage : scripts/check_stack.sh   (à lancer depuis la racine du projet, stack démarrée)
FAIL=0
ok() { echo "  [OK]   $1"; }
ko() { echo "  [FAIL] $1"; FAIL=1; }

for svc in proxy api db cache; do
  cid=$(docker compose ps -q "$svc")
  if [ -z "$cid" ]; then echo "== $svc"; ko "conteneur introuvable"; continue; fi
  echo "== $svc"
  [ "$(docker inspect -f '{{.HostConfig.Privileged}}' "$cid")" = "false" ] && ok "non privilégié" || ko "mode privileged"
  [ "$(docker inspect -f '{{.HostConfig.ReadonlyRootfs}}' "$cid")" = "true" ] && ok "système de fichiers en lecture seule" || ko "système de fichiers inscriptible"
  docker inspect -f '{{.HostConfig.CapDrop}}' "$cid" | grep -qi all && ok "cap_drop ALL" || ko "capabilities non retirées"
  docker inspect -f '{{.HostConfig.SecurityOpt}}' "$cid" | grep -q 'no-new-privileges' && ok "no-new-privileges" || ko "no-new-privileges absent"
  [ "$(docker inspect -f '{{.HostConfig.Memory}}' "$cid")" -gt 0 ] 2>/dev/null && ok "limite mémoire" || ko "pas de limite mémoire"
  [ "$(docker inspect -f '{{.HostConfig.PidsLimit}}' "$cid")" -gt 0 ] 2>/dev/null && ok "limite de processus" || ko "pas de pids-limit"
  docker inspect -f '{{range .Mounts}}{{.Source}} {{end}}' "$cid" | grep -q 'docker.sock' && ko "docker.sock monté" || ok "docker.sock non monté"
  h=$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}aucun{{end}}' "$cid")
  [ "$h" = "healthy" ] && ok "healthcheck healthy" || ko "healthcheck : $h"
done

echo "== ports publiés"
if docker ps --filter "label=com.docker.compose.project=capshop" --format '{{.Names}} {{.Ports}}' | grep -q '0\.0\.0\.0:'; then
  ko "port publié sur 0.0.0.0 (utiliser 127.0.0.1)"
else
  ok "aucun port publié sur toutes les interfaces"
fi

echo
[ "$FAIL" -eq 0 ] && echo "RÉSULTAT : conforme" || echo "RÉSULTAT : non conforme"
exit "$FAIL"
