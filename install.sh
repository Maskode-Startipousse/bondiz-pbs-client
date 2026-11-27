#!/bin/bash
# Installe le client PBS Bondiz sur une VM Debian 12. À lancer en root depuis le dossier du dépôt.
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Lance-moi avec sudo."; exit 1; }
cd "$(dirname "$0")"

echo "== 1. Dépôt et paquet proxmox-backup-client"
if ! command -v proxmox-backup-client >/dev/null; then
  wget -qO /etc/apt/trusted.gpg.d/proxmox-release-bookworm.gpg \
    https://enterprise.proxmox.com/debian/proxmox-release-bookworm.gpg
  chmod 644 /etc/apt/trusted.gpg.d/proxmox-release-bookworm.gpg     # umask ANSSI
  echo 'deb http://download.proxmox.com/debian/pbs-client bookworm main' \
    > /etc/apt/sources.list.d/pbs-client.list
  chmod 644 /etc/apt/sources.list.d/pbs-client.list
  apt-get update -q && apt-get install -y -q proxmox-backup-client
fi

echo "== 2. Script et timer"
install -m 750 bondiz-backup.sh /usr/local/sbin/bondiz-backup.sh
install -m 644 bondiz-backup.service bondiz-backup.timer /etc/systemd/system/
systemctl daemon-reload

echo "== 3. Fichier de secrets"
if [ ! -f /etc/bondiz-backup.env ]; then
  sed "s/bondiz-data/$(hostname)/" bondiz-backup.env.exemple > /etc/bondiz-backup.env
fi
chmod 600 /etc/bondiz-backup.env

echo "== 4. Clé de chiffrement"
if [ ! -f /etc/bondiz-backup.key ]; then
  proxmox-backup-client key create /etc/bondiz-backup.key --kdf none
  chmod 600 /etc/bondiz-backup.key
  echo ">>> Copie la clé ci-dessous dans Bitwarden (sans elle, sauvegardes illisibles) :"
  proxmox-backup-client key paperkey /etc/bondiz-backup.key --output-format text
fi

echo
if grep -q '<' /etc/bondiz-backup.env; then
  echo "RESTE À FAIRE : renseigne le secret du jeton et l'empreinte dans /etc/bondiz-backup.env"
  echo "  sudo nano /etc/bondiz-backup.env"
  echo "puis : sudo /usr/local/sbin/bondiz-backup.sh && sudo systemctl enable --now bondiz-backup.timer"
else
  echo "Fichier de secrets rempli : test de sauvegarde puis activation du timer."
  /usr/local/sbin/bondiz-backup.sh && systemctl enable --now bondiz-backup.timer
fi
