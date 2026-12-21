# Factorio Docker · Ubuntu-Edition

[English](../README.md) · **Deutsch** · [Français](README.fr.md) · [Español](README.es.md) · [Nederlands](README.nl.md)

[Schnellstart](#schnellstart) · [Dockhand](#dockhand) · [Konfiguration](#konfiguration) · [Updates](#updates) · [Für Fortgeschrittene](#für-fortgeschrittene) · [Vergleich mit dem Original](#vergleich-mit-dem-original)

Starte Factorio auf **AMD64 oder ARM64** mit dem öffentlichen [Image von GHCR](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker). Du brauchst weder eine Anmeldung noch einen lokalen Build. Die Spieldateien bleiben auf deinem Host unter `/opt/factorio/headless`.

[<img src="https://storage.ko-fi.com/cdn/cup-border.png" width="22" alt=""> Dieses Projekt auf Ko-fi unterstützen](https://ko-fi.com/fratzi)

## Schnellstart

Der Schnellstart richtet einen **neuen Server** ein. Hast du schon eine Welt, lies zuerst [Dockhand und bestehende Server](#dockhand). Du brauchst Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar und xz.

### 1. Factorio Headless installieren

```bash
git clone --depth 1 https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Das [Installationsskript](../install-headless.sh) lädt die neueste stabile Version für deinen Prozessor herunter und prüft [Wubes SHA-256-Prüfsumme](https://www.factorio.com/download/sha256sums/).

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

## Dockhand

Stoppe den alten Server und sichere `/opt/factorio`. Behalte Volume, UDP-Port und Netzwerk bei. Prüfe unter `/opt/factorio`, ob `headless/bin/` und `headless/data/` vorhanden sind. Fehlt das Spiel, führe Schritt 1 auf dem Host aus.

Ändere in deinem bestehenden Stack die Zeile `image`. Entferne gegebenenfalls `build` und `pull_policy: never`. Lade das Image herunter und stelle den Stack neu bereit. Greife nie mit zwei laufenden Servern auf dieselben Daten zu.

```yaml
image: ghcr.io/fratzi/factorio-docker:latest
```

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

Standardmäßig lädt der Server den neuesten Spielstand. Ist `saves/` leer, erstellt er eine neue Welt. [Weitere Optionen im Originalprojekt](https://github.com/factoriotools/factorio-docker#environment-variables)

## Updates

**Container** — Mit `docker compose pull && docker compose up -d` übernimmst du ein neues Image. Eine Veröffentlichung auf GHCR allein hat keine Auswirkung auf laufende Server.

**Ubuntu** — Das Standardimage installiert beim Start verfügbare Sicherheitsupdates. Es gibt keine geplanten Neustarts. Ist der Ubuntu-Paketindex für Sicherheitsupdates nicht erreichbar, startet der Server mit einer Warnung.

**Factorio** — Sichere deine Welt und führe dann im Projektverzeichnis diese Befehle aus, um Factorio zu aktualisieren.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio
docker compose start factorio
```

Vorherige Versionen bleiben unter `/opt/factorio/headless.previous.*` erhalten.

## Für Fortgeschrittene

**Spielversion selbst wählen.** Führe bei einer Neuinstallation nur die ersten beiden Befehle aus Schritt 1 aus und überspringe das Installationsskript. Stoppe den Server und entpacke das [Headless-Archiv](https://factorio.com/download) für deinen Prozessor in ein leeres Verzeichnis `/opt/factorio/headless/`. `bin/` und `data/` müssen direkt darin liegen, ohne zusätzlichen Ordner `factorio/`. Bei einem neuen Server geht es mit Schritt 2 weiter.

**Lokal bauen.** Führe den folgenden Befehl im Projektverzeichnis aus. Setze in Compose `image: localhost/factorio:ubuntu` und `pull_policy: never`. Starte den Server anschließend mit `docker compose up -d`.

```bash
docker build --pull -t localhost/factorio:ubuntu ./docker
```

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
