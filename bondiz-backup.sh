#!/bin/bash
# Sauvegarde fichiers d'une VM Bondiz vers PBS (bondiz-backup, 192.168.1.7)
# Lancé par bondiz-backup.timer. Secrets dans /etc/bondiz-backup.env (chmod 600).
set -euo pipefail
set -a; . /etc/bondiz-backup.env; set +a   # PBS_REPOSITORY, PBS_PASSWORD, PBS_FINGERPRINT

ARCHIVES=(etc.pxar:/etc)
[ -d /opt/stacks ]              && ARCHIVES+=(stacks.pxar:/opt/stacks)
[ -d /opt/backups ]             && ARCHIVES+=(dumps.pxar:/opt/backups)
[ -d /var/lib/docker/volumes ]  && ARCHIVES+=(volumes.pxar:/var/lib/docker/volumes)

proxmox-backup-client backup "${ARCHIVES[@]}" \
  --backup-id "$(hostname)" \
  --keyfile /etc/bondiz-backup.key
