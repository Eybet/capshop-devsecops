#!/bin/sh
# Usage : scripts/audit.sh <conteneur> [<conteneur> ...]
for c in "$@"; do
  echo "== $c"
  docker inspect -f 'Utilisateur : {{printf "%q" .Config.User}}
Read-only   : {{.HostConfig.ReadonlyRootfs}}
CapDrop     : {{.HostConfig.CapDrop}}
CapAdd      : {{.HostConfig.CapAdd}}
Privileged  : {{.HostConfig.Privileged}}
SecurityOpt : {{.HostConfig.SecurityOpt}}
Memoire     : {{.HostConfig.Memory}}
PidsLimit   : {{.HostConfig.PidsLimit}}
Restart     : {{.HostConfig.RestartPolicy.Name}}' "$c"
done
