# Factorio Docker · Ubuntu-Edition

[English](../README.md) · **Deutsch** · [Français](README.fr.md) · [Español](README.es.md) · [Nederlands](README.nl.md)

Betreibe Factorio Headless mit Docker Compose und aktualisiere das Spiel unabhängig vom Docker-Image.

[<img src="https://storage.ko-fi.com/cdn/cup-border.png" width="22" alt=""> Dieses Projekt auf Ko-fi unterstützen](https://ko-fi.com/fratzi)

## Was hat sich gegenüber dem Original geändert?

| Merkmal | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | Dieser Fork |
|---|---|---|
| Basis-Image | Debian stable-slim | Ubuntu 26.04 LTS |
| Spieldateien | Im jeweiligen Image enthalten | Aus `/opt/factorio/headless` eingebunden |
| Spielupdates | Neues Image herunterladen | Spieldateien ersetzen und Server neu starten |
| Sicherheitsupdates für das Betriebssystem | Aktualisiertes Image einspielen | Standardmäßig beim Start, ohne geplante Neustarts |
| Prozessoren | x64-Emulation auf ARM64 für ältere Versionen | Nur native AMD64- und ARM64-Versionen (ARM64 ab Factorio 2.1) |

Die Verzeichnisstruktur unter `/factorio` und die Einstellungen für Spielstände, Mods, Space Age und RCON entsprechen dem Original.

## 1. Installation

Nutze `ghcr.io/fratzi/factorio-docker:latest` für das aktuelle Image oder `:1.0.0` für eine feste Containerversion. Beide unterstützen AMD64 und ARM64. Factorio installierst du separat.

Du betreibst bereits einen Server? Lies zuerst den Abschnitt [Bestehende Server und Dockhand](#bestehende-server-und-dockhand).

Du brauchst Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar und xz.

```bash
git clone https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Das [Installationsskript](../install-headless.sh) lädt die neueste stabile Version herunter und prüft [Wubes SHA-256-Prüfsumme](https://www.factorio.com/download/sha256sums/). Alternativ kannst du eine [Headless-Version](https://factorio.com/download) selbst entpacken. `bin/` und `data/` müssen direkt unter `/opt/factorio/headless/` liegen.

## 2. Konfiguration

Richte einen neuen Server vor dem ersten Start ein.

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Lege mit `name` den Servernamen fest. Mit `game_password` kannst du den Zugang beschränken. Wenn du den Server nicht öffentlich auflisten möchtest, setze `public` im Abschnitt `visibility` auf `false`. Für einen öffentlichen Eintrag brauchst du in dieser Datei deinen Factorio-Benutzernamen (`username`) und dein `token`.

Diese Optionen findest du in der [docker-compose.yml](../docker-compose.yml) unter `environment` oder kannst sie dort ergänzen.

| Einstellung | Standardwert | Funktion |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Setze den Wert auf `false` und ergänze `SAVE_NAME: "myworld"`, um `saves/myworld.zip` zu laden. |
| `DLC_SPACE_AGE` | `true` | Setze den Wert für das Basisspiel auf `false`. |
| `UPDATE_MODS_ON_START` | `false` | Aktualisiert Mods beim Start mit deinen Factorio-Zugangsdaten. |
| `UPDATE_OS_ON_START` | `true` | Installiert beim Start verfügbare Ubuntu-Sicherheitsupdates. |
| `PUID` / `PGID` | `845` / `845` | Legt Benutzer- und Gruppen-ID für die Serverdaten fest. `headless/` bleibt unverändert. |

Standardmäßig lädt der Server den neuesten Spielstand. Ist `saves/` leer, erstellt er eine neue Welt. [Weitere Optionen im Originalprojekt](https://github.com/factoriotools/factorio-docker#environment-variables)

## 3. Starten und verbinden

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Gib **UDP-Port 34197** in der Firewall frei. Verbinde dich in Factorio mit `your-server:34197`. Mit Strg+C verlässt du die Logansicht. `docker compose exec factorio rcon /players count` zeigt die Spielerzahl.

## Updates

Sichere deine Welt und führe dann im Projektverzeichnis diese Befehle aus, um Factorio zu aktualisieren.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio
docker compose start factorio
```

Vorherige Versionen bleiben unter `/opt/factorio/headless.previous.*` erhalten. Ist der Ubuntu-Paketindex für Sicherheitsupdates nicht erreichbar, startet der Server mit einer Warnung.

Mit `docker compose pull && docker compose up -d` aktualisierst du den Container. Das Image `:rootless` benötigt Schreibrechte für `1000:1000` und erhält Systemupdates nur über neue Images.

## Bestehende Server und Dockhand

Stoppe vor Schritt 1 den alten Server und sichere `/opt/factorio`. Behalte deine Einstellungen, den Mount `/opt/factorio:/factorio`, das Netzwerk und den UDP-Port bei. In Dockhand ersetzt du die Image-Zeile wie unten gezeigt und entfernst gegebenenfalls `build` und `pull_policy: never`. Lade anstelle von Schritt 3 das Image herunter und stelle den Stack neu bereit.

```yaml
services:
  factorio:
    image: ghcr.io/fratzi/factorio-docker:latest
```

[MIT-Lizenz](../LICENSE) · Factorio gehört Wube Software.
