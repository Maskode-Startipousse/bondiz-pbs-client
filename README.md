# bondiz-pbs-client

Sauvegarde fichiers des VM Bondiz vers Proxmox Backup Server (`bondiz-backup`, datastore `bondiz`).
Chaque nuit à 02:00 : `/etc`, `/opt/stacks`, `/opt/backups`, volumes Docker. Chiffrement côté client.

## Installation sur une VM

```bash
sudo apt install -y git
git clone https://github.com/Maskode-Startipousse/bondiz-pbs-client.git
cd bondiz-pbs-client && sudo bash install.sh
```

Puis, avec le jeton API de **cette** VM (`bondiz-backup@pbs!<nom-vm>`). Dans PBS, un jeton n'hérite pas des droits de son utilisateur : donne-lui `DatastoreBackup` sur `/datastore/bondiz` (*Datastore > bondiz > Permissions > Add > API Token Permission*).

```bash
sudo nano /etc/bondiz-backup.env        # secret du jeton + empreinte PBS
sudo /usr/local/sbin/bondiz-backup.sh    # test
sudo systemctl enable --now bondiz-backup.timer
```

La clé de chiffrement affichée par `install.sh` va dans Bitwarden : sans elle, les sauvegardes sont illisibles.

Aucun secret dans ce dépôt. Bases en cours d'écriture (MariaDB, Redis) : prévoir un dump dans `/opt/backups`.
