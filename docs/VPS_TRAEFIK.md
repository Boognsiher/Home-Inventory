# Betrieb auf dem VPS hinter Traefik

Gleiches Muster wie beim Regatta-Tracker: Der VPS (Hostinger KVM 2, Ubuntu 24.04) hat Traefik auf 80/443. Das Inventar läuft als eigenes
Compose-Projekt in `/opt/werkstatt-inventar`, nur an `127.0.0.1:3013` gebunden, und ist **nur mit Basic Auth** erreichbar.

## 1. Daten vom Pi holen (PowerShell, lokal)
```powershell
scp -r pi@192.168.0.42:/PFAD/ZUR/APP/data .\pi-data     # inventory.json + Uploads/Bilder
```
(Pfad prüfen: `ssh pi@192.168.0.42 "systemctl cat werkstatt"` zeigt WorkingDirectory.) Pi-Service erst danach stoppen.

## 2. DNS
A-Eintrag für die Subdomain `inventar` (inventar.regattazeit.ch) auf die VPS-IP, bei Cloudflare graue Wolke (nur DNS).

## 3. Auf dem VPS (Bash, root)
```bash
git clone https://github.com/Boognsiher/Home-Inventory.git /opt/werkstatt-inventar
cd /opt/werkstatt-inventar && cp .env.example .env && chmod 600 .env
nano .env     # API-Key, INVENTAR_DOMAIN, INVENTAR_BASICAUTH setzen
mkdir -p data
```
Daten hochladen (PowerShell, lokal): `scp -r .\pi-data\* root@VPS-IP:/opt/werkstatt-inventar/data/`

Starten und prüfen:
```bash
docker compose up -d --build
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:3013/                      # Flask lebt
curl -s -o /dev/null -w '%{http_code}\n' https://DEINE-DOMAIN/                       # erwartet 401 ohne Login
```

## 4. Backup (Ersatz fürs USB-Backup)
```bash
cat > /etc/cron.d/werkstatt-backup <<'CRON'
30 3 * * * root mkdir -p /opt/backups && tar czf /opt/backups/werkstatt-$(date +\%F).tgz -C /opt/werkstatt-inventar data && ls -t /opt/backups/werkstatt-*.tgz | tail -n +31 | xargs -r rm
CRON
```
Zusätzlich gelegentlich das ZIP-Vollbackup der App herunterladen: Der VPS selbst ist kein externes Backup.

## 5. Update
```bash
cd /opt/werkstatt-inventar && git pull && docker compose up -d --build
```
