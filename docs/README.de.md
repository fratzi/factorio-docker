# Factorio Docker · Ubuntu-Edition

![Factorio Docker — Headless-Server auf Ubuntu LTS für AMD64 und ARM64](assets/social-preview.jpg)

[![Ubuntu runtime](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml/badge.svg?branch=master)](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml)
[![Trivy](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml/badge.svg?branch=master)](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml)
[![GHCR 1.0.0](https://img.shields.io/badge/GHCR-1.0.0-1674C1?logo=docker&logoColor=white)](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker)
[![Ubuntu 26.04 LTS](https://img.shields.io/badge/Ubuntu-26.04%20LTS-E95420?logo=ubuntu&logoColor=white)](../docker/Dockerfile)
[![AMD64 and ARM64](https://img.shields.io/badge/arch-AMD64%20%7C%20ARM64-167D78)](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker)
[![MIT](https://img.shields.io/badge/license-MIT-7657AA)](../LICENSE)

[English](../README.md) · **Deutsch** · [Français](README.fr.md) · [Español](README.es.md) · [Nederlands](README.nl.md)

Mit diesem schlanken Docker-Container auf Basis von Ubuntu LTS betreibst du einen Factorio-Headless-Server auf **AMD64 und ARM64**. Beim Start installiert der Container automatisch Sicherheitsupdates. Wann du Factorio aktualisierst, entscheidest du selbst.

Der Schwerpunkt liegt auf **zeitnahen Sicherheitsupdates für das Betriebssystem**. Der Standardcontainer installiert verfügbare Ubuntu-Sicherheitspatches bei jedem Start, ohne dass du auf ein neues Docker-Image warten musst.

Während andere Images eine feste Factorio-Version mitbringen, nutzt dieser Container die Spieldateien auf deinem Host. **Den Factorio-Server aktualisierst du selbst**, indem du das [Installationsskript](../install-headless.sh) erneut ausführst und Stable oder Experimental auswählst.

Standardmäßig liegen alle dauerhaft gespeicherten Daten auf deinem Host unter `/opt/factorio/`.

| Verzeichnis | Beschreibung |
|---|---|
| `headless/` | Ausführbare Dateien von Factorio Headless und Spieldaten |
| `config/` | Servereinstellungen, Berechtigungen und RCON-Passwort |
| `saves/` | Manuell und automatisch gespeicherte Spielstände |
| `mods/` | Installierte Mods und ihre Einstellungen |
| `scenarios/` | Eigene Szenarien |
| `script-output/` | Von Spielskripten erzeugte Dateien |

Du kannst Factorio jederzeit aktualisieren, ohne das Docker-Image neu zu bauen. Deine Einstellungen und Spielstände bleiben erhalten.

<a href="https://ko-fi.com/fratzi">
  <img src="https://storage.ko-fi.com/cdn/kofi2.png"
       height="45"
       alt="Spendier mir einen Kaffee">
</a>

## Schnellstart

Der Schnellstart richtet einen **neuen Server** ein. Hast du schon eine Welt, lies zuerst den Abschnitt [Bestehende Server und Compose-Stacks](#dockhand-portainer-und-dockge). Du brauchst Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar und xz.

### 1. Factorio Headless installieren

```bash
git clone --depth 1 https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Wähle **1. Stable** (Eingabetaste) oder **2. Experimental**. Das [Installationsskript](../install-headless.sh) zeigt die Downloadlinks für deinen Prozessor und prüft [Wubes SHA-256-Prüfsumme](https://www.factorio.com/download/sha256sums/). Beide Kanäle können dieselbe Version liefern.

> **Experimental** — Stoppe vor dem Wechsel den Server und sichere deine Spielstände. Alle Spieler müssen die [gleiche Factorio-Version](https://www.factorio.com/download/experimental) und kompatible Mods verwenden. Ein Spielstand aus einer neueren Version lässt sich unter Stable eventuell nicht mehr laden.

<details>
<summary>Manueller Download und Installation ohne Rückfrage</summary>

Für eine Installation ohne Rückfrage hängst du `stable` oder `experimental` an den Befehl an. Ohne Terminal gilt standardmäßig `stable`. Wähle den gewünschten Kanal bei jedem Update erneut.

```bash
sudo bash install-headless.sh /opt/factorio experimental
```

Für die manuelle Installation überspringst du das Skript in Schritt 1. Lade das passende Archiv herunter, prüfe die [SHA-256-Prüfsumme](https://www.factorio.com/download/sha256sums/) und entpacke es in ein leeres Verzeichnis `/opt/factorio/headless/`. `bin/` und `data/` müssen direkt darin liegen, ohne zusätzlichen Ordner `factorio/`. Bei einem neuen Server geht es mit Schritt 2 weiter.

| Prozessor | Stable | Experimental |
|---|---|---|
| AMD64 | [Stable](https://factorio.com/get-download/stable/headless/linux64) | [Experimental](https://factorio.com/get-download/experimental/headless/linux64) |
| ARM64 | [Stable](https://factorio.com/get-download/stable/headless/linux-arm64) | [Experimental](https://factorio.com/get-download/experimental/headless/linux-arm64) |

</details>

### 2. Servereinstellungen anpassen

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Lege mit `name` den Servernamen fest. Mit `game_password` kannst du den Zugang beschränken. Wenn du den Server nicht öffentlich auflisten möchtest, setze `public` im Abschnitt `visibility` auf `false`. Für einen öffentlichen Eintrag brauchst du in dieser Datei deinen Factorio-Benutzernamen (`username`) und dein `token`.

### 3. Server starten

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Gib **UDP-Port 34197** in der Firewall frei. Verbinde dich in Factorio mit `your-server:34197`. Mit Strg+C verlässt du die Logansicht. `docker compose exec factorio rcon /players count` zeigt die Spielerzahl.

## Dockhand, Portainer und Dockge

Für einen neuen Stack führst du Schritt 1 und 2 auf dem Docker-Host aus. Statt Schritt 3 fügst du das Compose-Beispiel unten in [Dockhand](https://dockhand.pro/manual/), [Portainer](https://docs.portainer.io/user/docker/stacks/add) oder [Dockge](https://github.com/louislam/dockge) ein und stellst den Stack bereit.

<details>
<summary>Vollständiges Compose-Beispiel für einen neuen Stack</summary>

```yaml
services:
  factorio:
    image: ghcr.io/fratzi/factorio-docker:latest
    restart: unless-stopped
    stop_grace_period: 2m
    ports:
      - "34197:34197/udp"
    volumes:
      - /opt/factorio:/factorio:Z
    environment:
      TZ: Europe/Berlin
      UPDATE_OS_ON_START: "true"
      UPDATE_MODS_ON_START: "false"
      LOAD_LATEST_SAVE: "true"
      GENERATE_NEW_SAVE: "false"
      DLC_SPACE_AGE: "true"
```

</details>

**Bestehender Server** — Stoppe den alten Server und sichere `/opt/factorio`. Behalte Volume, UDP-Port und Netzwerk bei. Prüfe unter `/opt/factorio`, ob `headless/bin/` und `headless/data/` vorhanden sind. Fehlt das Spiel, führe Schritt 1 auf dem Host aus.

Ändere in deinem bestehenden Stack die Zeile `image`. Entferne gegebenenfalls `build` und `pull_policy: never`. Lade das Image herunter und stelle den Stack neu bereit. Greife nie mit zwei laufenden Servern auf dieselben Daten zu.

```yaml
image: ghcr.io/fratzi/factorio-docker:latest
```

## Konfiguration

Mit dem [Image-Tag](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker) wählst du die Containerversion unabhängig von der Factorio-Version.

| Tag | Verwendung |
|---|---|
| `:latest` | Aktuelles Standardimage |
| `:1.0.0` | Feste Containerversion |
| `:rootless` | Läuft als `1000:1000` und benötigt Schreibrechte auf die Serverdaten. Systemupdates kommen nur über neue Images. |

Diese Optionen findest du in der [docker-compose.yml](../docker-compose.yml) unter `environment` oder kannst sie dort ergänzen.

| Einstellung | Standardwert | Funktion |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Setze den Wert auf `false` und ergänze `SAVE_NAME: "myworld"`, um `saves/myworld.zip` zu laden. |
| `DLC_SPACE_AGE` | `true` | Setze den Wert für das Basisspiel auf `false`. |
| `UPDATE_MODS_ON_START` | `false` | Aktualisiert Mods beim Start mit deinen Factorio-Zugangsdaten. |
| `UPDATE_OS_ON_START` | `true` | Installiert beim Start verfügbare Ubuntu-Sicherheitsupdates. |
| `PUID` / `PGID` | `845` / `845` | Legt Benutzer- und Gruppen-ID für die Serverdaten fest. `headless/` bleibt unverändert. |

Standardmäßig lädt der Server den neuesten Spielstand. Ist `saves/` leer, erstellt er eine neue Welt.

[Alle Container-Parameter und Standardwerte (Englisch)](parameters.md)

## Updates

<details>
<summary>Backup und Rollback</summary>

**Vor dem Update** speicherst du deine Compose-Einstellungen und notierst dir die unten ausgegebene Image-Referenz. Stoppe den Server und kopiere dann das gesamte Datenverzeichnis. Bei einem verwalteten Stack liest du den Image-Digest in der Oberfläche ab und stoppst dort den Server. Auf dem Host führst du nur den zweiten Block aus.

```bash
docker image inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' "$(docker compose images -q factorio)"
docker compose stop factorio
```

```bash
backup=$(sudo mktemp -d /opt/factorio-backup.XXXXXXXX) &&
  sudo cp -a /opt/factorio "$backup/" && echo "$backup"
```

Notiere dir den ausgegebenen Pfad. Schütze die Sicherung, denn sie enthält Spiel, Spielstände, Mods, Einstellungen und Passwörter. Fahre nur fort, wenn die Kopie erfolgreich war.

**Für ein Rollback stoppst du den Server und wählst eine Option**

- **Komplette Sicherung** — Benenne das aktuelle Verzeichnis `/opt/factorio` um und kopiere `factorio/` aus der Sicherung mit `sudo cp -a` zurück nach `/opt/factorio`. So passen Spielversion und Spielstände zusammen. Ältere Versionen können neuere Spielstände unter Umständen nicht laden.
- **Nur Spieldateien** — Benenne `headless/` um und gib dem gewünschten Verzeichnis `headless.previous.*` den Namen `headless/`. Prüfe vorher, ob Spielstände und Mods kompatibel sind.

**Neustart**

Wenn du das Image gewechselt hast, trage bei `image` die gesicherte Referenz `ghcr.io/fratzi/factorio-docker@sha256:…` ein. Mit `UPDATE_OS_ON_START` und `UPDATE_MODS_ON_START` auf `"false"` überspringst du Updates beim Start. Die Optionen stellen keinen früheren Paketstand wieder her.

Führe `docker compose up -d` aus oder deploye den Stack erneut. Prüfe Welt und Mods, bevor du alte `headless.previous.*`-Verzeichnisse entfernst. Aktiviere die Sicherheitsupdates nach dem Test wieder.

</details>

**Factorio** — Stoppe den Server, sichere deine Spielstände und starte das Skript im Projektverzeichnis erneut. Wähle denselben Kanal, wenn du ihn beibehalten möchtest. Starte den Server erst nach erfolgreicher Installation.

Bei einem verwalteten Stack stoppst und startest du den Server in der Oberfläche. Auf dem Host führst du nur das Installationsskript aus.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio && docker compose start factorio
```

Das Skript behält die bisherigen Spieldateien unter `/opt/factorio/headless.previous.*`. Sichere `saves/` separat.

**Container** — Mit `docker compose pull && docker compose up -d` übernimmst du ein neues Image. Eine Veröffentlichung auf GHCR allein hat keine Auswirkung auf laufende Server.

**Ubuntu** — Das Standardimage installiert beim Start verfügbare Sicherheitsupdates. Es gibt keine geplanten Neustarts. Ist der Ubuntu-Paketindex für Sicherheitsupdates nicht erreichbar, startet der Server mit einer Warnung.

## Vergleich mit dem Original

| Merkmal | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | Dieser Fork |
|---|---|---|
| Basis-Image | Debian stable-slim | Ubuntu 26.04 LTS |
| Spieldateien | Im jeweiligen Image enthalten | Aus `/opt/factorio/headless` eingebunden |
| Spielupdates | Neues Image herunterladen | Spieldateien ersetzen und Server neu starten |
| Sicherheitsupdates für das Betriebssystem | Aktualisiertes Image einspielen | Standardmäßig beim Start, ohne geplante Neustarts |
| Prozessoren | x64-Emulation auf ARM64 für ältere Versionen | Nur native AMD64- und ARM64-Versionen (ARM64 ab Factorio 2.1) |

Die Verzeichnisstruktur unter `/factorio` und die Einstellungen für Spielstände, Mods, Space Age und RCON entsprechen dem Original.

[GitHub Actions](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml) testet beide Architekturen vor der Veröffentlichung aus `master`. Danach lädt der Workflow die öffentlichen Images ohne Anmeldung herunter und startet sie mit einem Testprogramm.

[MIT-Lizenz](../LICENSE) · Factorio gehört Wube Software.

## Container-Sicherheit

[Sicherheitslücke vertraulich melden](https://github.com/fratzi/factorio-docker/security/advisories/new). Bitte poste keine Details zu Sicherheitslücken, Tokens oder Passwörter in öffentlichen Issues.

**RCON** — Gib TCP-Port 27015 nicht öffentlich frei. Der mitgelieferte Client nutzt `127.0.0.1`. RCON ist unverschlüsselt. Beschränke den Zugriff auf `config/rconpw` und Backups.

### Prüfungen im Repository

- **Dependabot** nutzt den Abhängigkeitsgraphen von GitHub, um vor bekannten Schwachstellen zu warnen. Für unterstützte Ökosysteme sind auch Malware-Warnungen aktiviert. Dependabot prüft täglich auf neue Versionen der Docker-Basisimages und GitHub Actions und öffnet Pull Requests für geeignete Sicherheitsupdates.
- **CodeQL** analysiert den C-Code des RCON-Clients und die Workflows von GitHub Actions. **Copilot Autofix** kann für unterstützte Warnungen Korrekturen vorschlagen.
- **Push Protection** kann einen Push blockieren, wenn GitHub darin Zugangsdaten eines unterstützten Typs erkennt.

### Container-Images

[Trivy](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml) prüft die Images für AMD64 und ARM64 vor der Veröffentlichung. Alle vier Stunden prüft GitHub Actions zusätzlich `latest`, `rootless` und `1.0.0` direkt aus GHCR.

Alle Funde stehen im Protokoll. Für jeden **HIGH**-Fund und für **CRITICAL**-Funde ohne verfügbare Korrektur gibt es eine Warnung. Bei einem **CRITICAL**-Fund mit verfügbarer Korrektur oder einem unvollständigen Scan schlägt die Prüfung fehl. Beim Build blockiert das die Veröffentlichung.

Der geplante Scan meldet nur Ergebnisse. Er startet keine Server neu, installiert keine Updates und erfasst die separat eingebundenen Factorio-Dateien nicht.

Nach 60 Tagen ohne Aktivität im Repository [deaktiviert GitHub geplante Scans](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule). Unter Actions siehst du den letzten Lauf.
