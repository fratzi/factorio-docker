# Factorio Docker · Ubuntu-editie

[English](../README.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · **Nederlands**

[Snel aan de slag](#snel-aan-de-slag) · [Dockhand](#dockhand) · [Configuratie](#configuratie) · [Updates](#updates) · [Geavanceerde opties](#geavanceerde-opties) · [Vergelijking met het origineel](#vergelijking-met-het-origineel)

Draai Factorio op **AMD64 of ARM64** met de [openbare image op GHCR](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker). Je hoeft niet in te loggen of zelf een image te bouwen. De spelbestanden blijven op je host in `/opt/factorio/headless`.

[<img src="https://storage.ko-fi.com/cdn/cup-border.png" width="22" alt=""> Steun dit project op Ko-fi](https://ko-fi.com/fratzi)

## Snel aan de slag

Voor een **nieuwe server**. Heb je al een wereld? Lees dan eerst [Dockhand en bestaande servers](#dockhand). Je hebt Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar en xz nodig.

### 1. Factorio Headless installeren

```bash
git clone --depth 1 https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Het [installatiescript](../install-headless.sh) downloadt de nieuwste stabiele versie voor je processor en controleert de [SHA-256-controlesom van Wube](https://www.factorio.com/download/sha256sums/).

### 2. De server instellen

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Kies een servernaam met `name` en beperk de toegang met `game_password`. Wil je de server uit de openbare lijst houden? Zet dan `public` onder `visibility` op `false`. Voor een openbare vermelding vul je in dit bestand je Factorio-gegevens `username` en `token` in.

### 3. De server starten

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Open **UDP-poort 34197** in de firewall. Maak in Factorio verbinding met `your-server:34197`. Druk op Ctrl+C om de logweergave te sluiten. Met `docker compose exec factorio rcon /players count` zie je hoeveel spelers er online zijn.

## Dockhand

Stop de oude server en maak een back-up van `/opt/factorio`. Behoud het volume, de UDP-poort en het netwerk. Controleer in `/opt/factorio` of `headless/bin/` en `headless/data/` bestaan. Ontbreekt het spel? Voer dan stap 1 uit op de host.

Pas de regel `image` in je bestaande stack aan. Verwijder `build` en `pull_policy: never` als ze aanwezig zijn. Download de image en implementeer de stack opnieuw. Laat nooit twee servers tegelijk dezelfde gegevens gebruiken.

```yaml
image: ghcr.io/fratzi/factorio-docker:latest
```

<details>
<summary>Volledig Compose-voorbeeld voor een nieuwe stack</summary>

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

## Configuratie

Met de [imagetag](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker) kies je de containerversie onafhankelijk van de Factorio-versie.

| Tag | Gebruik |
|---|---|
| `:latest` | Huidige standaardimage |
| `:1.0.0` | Vaste containerversie |
| `:rootless` | Draait als `1000:1000` en heeft schrijfrechten nodig op de servergegevens. Systeemupdates komen alleen via nieuwe images. |

Voeg deze opties toe of pas ze aan onder `environment` in [docker-compose.yml](../docker-compose.yml).

| Instelling | Standaardwaarde | Functie |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Kies `false` en voeg `SAVE_NAME: "myworld"` toe om `saves/myworld.zip` te laden. |
| `DLC_SPACE_AGE` | `true` | Kies `false` voor het basisspel. |
| `UPDATE_MODS_ON_START` | `false` | Gebruikt je Factorio-inloggegevens om mods bij het opstarten bij te werken. |
| `UPDATE_OS_ON_START` | `true` | Installeert bij het opstarten de beschikbare beveiligingsupdates voor Ubuntu. |
| `PUID` / `PGID` | `845` / `845` | Bepaalt de gebruikers- en groeps-ID van de eigenaar van de servergegevens, behalve voor `headless/`. |

Standaard laadt de server het laatst opgeslagen spel. Als `saves/` leeg is, maakt de server een nieuwe wereld aan. [Meer opties in het oorspronkelijke project](https://github.com/factoriotools/factorio-docker#environment-variables)

## Updates

**Container** — Voer `docker compose pull && docker compose up -d` uit om een nieuwe image in gebruik te nemen. Een nieuwe publicatie op GHCR laat actieve servers ongemoeid.

**Ubuntu** — De standaardimage installeert bij het opstarten de beschikbare beveiligingsupdates. Er zijn geen geplande herstarts. Als de index voor Ubuntu-beveiligingsupdates onbereikbaar is, start de server met een waarschuwing.

**Factorio** — Maak een back-up van je wereld en voer deze opdrachten uit in de projectmap om Factorio bij te werken.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio
docker compose start factorio
```

Eerdere versies blijven bewaard in `/opt/factorio/headless.previous.*`.

## Geavanceerde opties

**Zelf een spelversie kiezen.** Voer bij een nieuwe installatie alleen de eerste twee opdrachten van stap 1 uit en sla het installatiescript over. Stop de server en pak het [Headless-archief](https://factorio.com/download) voor je processor uit in een lege map `/opt/factorio/headless/`. Plaats `bin/` en `data/` direct in die map, zonder extra submap `factorio/`. Ga bij een nieuwe server verder met stap 2.

**Lokaal bouwen.** Voer de volgende opdracht uit in de hoofdmap van het project. Stel in Compose `image: localhost/factorio:ubuntu` en `pull_policy: never` in en voer daarna `docker compose up -d` uit.

```bash
docker build --pull -t localhost/factorio:ubuntu ./docker
```

## Vergelijking met het origineel

| Onderdeel | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | Deze fork |
|---|---|---|
| Basisimage | Debian stable-slim | Ubuntu 26.04 LTS |
| Spelbestanden | In elke versie van de image opgenomen | Gekoppeld vanuit `/opt/factorio/headless` |
| Spel bijwerken | Een nieuwe image downloaden | Spelbestanden vervangen en de server opnieuw starten |
| Beveiligingsupdates voor het besturingssysteem | Een bijgewerkte image in gebruik nemen | Standaard bij het opstarten, zonder geplande herstarts |
| Processors | x64-emulatie op ARM64 voor oudere versies | Alleen native AMD64 en ARM64 (ARM64 vanaf Factorio 2.1) |

De mapstructuur onder `/factorio` en de instellingen voor opgeslagen spellen, mods, Space Age en RCON volgen het oorspronkelijke project.

[GitHub Actions](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml) test beide architecturen vóór publicatie vanuit `master`. Daarna downloadt de workflow de openbare images zonder in te loggen en start ze met een testprogramma.

[MIT-licentie](../LICENSE) · Factorio is eigendom van Wube Software.
