# Factorio Docker · Ubuntu-editie

![Factorio Docker — Headless server op Ubuntu LTS voor AMD64 en ARM64](assets/social-preview.jpg)

[![Ubuntu runtime](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml/badge.svg?branch=master)](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml)
[![Trivy](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml/badge.svg?branch=master)](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml)
[![GHCR 1.0.0](https://img.shields.io/badge/GHCR-1.0.0-1674C1?logo=docker&logoColor=white)](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker)
[![Ubuntu 26.04 LTS](https://img.shields.io/badge/Ubuntu-26.04%20LTS-E95420?logo=ubuntu&logoColor=white)](../docker/Dockerfile)
[![AMD64 and ARM64](https://img.shields.io/badge/arch-AMD64%20%7C%20ARM64-167D78)](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker)
[![MIT](https://img.shields.io/badge/license-MIT-7657AA)](../LICENSE)

[English](../README.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · **Nederlands**

Met deze lichte Docker-container op basis van Ubuntu LTS draai je een Factorio Headless-server op **AMD64 en ARM64**. De container installeert bij het opstarten automatisch beveiligingsupdates. Je bepaalt zelf wanneer je Factorio bijwerkt.

De nadruk ligt op **tijdige beveiligingsupdates voor het besturingssysteem**. De standaardcontainer installeert bij elke start de beschikbare beveiligingsupdates voor Ubuntu, zonder dat je op een nieuwe Docker-image hoeft te wachten.

Sommige images bevatten een vaste versie van Factorio. Deze container gebruikt de spelbestanden die je op je host installeert. **Je werkt de Factorio-server zelf bij** door het [installatiescript](../install-headless.sh) opnieuw uit te voeren en Stable of Experimental te kiezen.

Standaard bewaart de server alle blijvende gegevens op je host in `/opt/factorio/`.

| Map | Beschrijving |
|---|---|
| `headless/` | Uitvoerbare bestanden van Factorio Headless en spelbestanden |
| `config/` | Serverinstellingen, toegangsrechten en RCON-wachtwoord |
| `saves/` | Handmatig en automatisch opgeslagen spellen |
| `mods/` | Geïnstalleerde mods en hun instellingen |
| `scenarios/` | Eigen scenario’s |
| `script-output/` | Bestanden die spelscripts aanmaken |

Je kunt Factorio op elk moment bijwerken zonder de Docker-image opnieuw te bouwen. Je instellingen en opgeslagen spellen blijven behouden.

<a href="https://ko-fi.com/fratzi">
  <img src="https://storage.ko-fi.com/cdn/kofi2.png"
       height="45"
       alt="Trakteer me op een kop koffie">
</a>

## Snel aan de slag

Voor een **nieuwe server**. Heb je al een wereld? Lees dan eerst [bestaande servers en Compose-stacks](#dockhand-portainer-en-dockge). Je hebt Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar en xz nodig.

### 1. Factorio Headless installeren

```bash
git clone --depth 1 https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Kies **1. Stable** (Enter) of **2. Experimental**. Het [installatiescript](../install-headless.sh) toont de downloadlinks voor je processor en controleert de [SHA-256-controlesom van Wube](https://www.factorio.com/download/sha256sums/). Beide kanalen kunnen dezelfde versie aanbieden.

> **Experimental** — Stop de server en maak een back-up van je opgeslagen spellen voordat je wisselt. Alle spelers moeten [dezelfde Factorio-versie](https://www.factorio.com/download/experimental) en compatibele mods gebruiken. Stable kan een spel uit een nieuwere versie mogelijk niet meer laden.

<details>
<summary>Handmatig downloaden en installeren zonder invoer</summary>

Voeg `stable` of `experimental` aan de opdracht toe om de vraag over te slaan. Zonder terminal kiest het script standaard `stable`. Kies het kanaal opnieuw bij elke update.

```bash
sudo bash install-headless.sh /opt/factorio experimental
```

Sla voor een handmatige installatie het script in stap 1 over. Download het juiste archief, controleer de [SHA-256-controlesom](https://www.factorio.com/download/sha256sums/) en pak het uit in een lege map `/opt/factorio/headless/`. Plaats `bin/` en `data/` direct in die map, zonder extra submap `factorio/`. Ga bij een nieuwe server verder met stap 2.

| Processor | Stable | Experimental |
|---|---|---|
| AMD64 | [Stable](https://factorio.com/get-download/stable/headless/linux64) | [Experimental](https://factorio.com/get-download/experimental/headless/linux64) |
| ARM64 | [Stable](https://factorio.com/get-download/stable/headless/linux-arm64) | [Experimental](https://factorio.com/get-download/experimental/headless/linux-arm64) |

</details>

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

## Dockhand, Portainer en Dockge

Voer voor een nieuwe stack stap 1 en 2 uit op de Docker-host. Plak in plaats van stap 3 het onderstaande Compose-voorbeeld in [Dockhand](https://dockhand.pro/manual/), [Portainer](https://docs.portainer.io/user/docker/stacks/add) of [Dockge](https://github.com/louislam/dockge) en implementeer de stack.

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

**Bestaande server** — Stop de oude server en maak een back-up van `/opt/factorio`. Behoud het volume, de UDP-poort en het netwerk. Controleer in `/opt/factorio` of `headless/bin/` en `headless/data/` bestaan. Ontbreekt het spel? Voer dan stap 1 uit op de host.

Pas de regel `image` in je bestaande stack aan. Verwijder `build` en `pull_policy: never` als ze aanwezig zijn. Download de image en implementeer de stack opnieuw. Laat nooit twee servers tegelijk dezelfde gegevens gebruiken.

```yaml
image: ghcr.io/fratzi/factorio-docker:latest
```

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

Standaard laadt de server het laatst opgeslagen spel. Als `saves/` leeg is, maakt de server een nieuwe wereld aan.

[Alle containerinstellingen en standaardwaarden (Engels)](parameters.md)

## Updates

<details>
<summary>Back-up maken en een vorige versie herstellen</summary>

**Vóór de update** bewaar je de Compose-instellingen en noteer je de imagereferentie die de eerste opdracht toont. Stop de server en kopieer de volledige gegevensmap. Gebruik je een stackbeheerder, noteer dan de digest van de image en stop de server via de beheerinterface. Voer op de host alleen het tweede blok uit.

```bash
docker image inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' "$(docker compose images -q factorio)"
docker compose stop factorio
```

```bash
backup=$(sudo mktemp -d /opt/factorio-backup.XXXXXXXX) &&
  sudo cp -a /opt/factorio "$backup/" && echo "$backup"
```

Noteer het getoonde pad. Beveilig de back-up, want die bevat het spel, de opgeslagen spellen, mods, instellingen en wachtwoorden. Ga alleen verder als het kopiëren is gelukt.

**Stop voor herstel de server en kies één optie**

- **Volledige back-up** — Geef de huidige map `/opt/factorio` een andere naam en kopieer de map `factorio/` uit de back-up met `sudo cp -a` terug naar `/opt/factorio`. Zo herstel je de opgeslagen spellen met de bijbehorende spelversie. Een oudere versie kan een nieuwer opgeslagen spel soms niet laden.
- **Alleen spelbestanden** — Geef `headless/` een andere naam en hernoem de gewenste map `headless.previous.*` naar `headless/`. Controleer eerst of de opgeslagen spellen en mods compatibel zijn.

**Opnieuw starten**

Als je de image hebt gewijzigd, vul dan bij `image` de bewaarde referentie `ghcr.io/fratzi/factorio-docker@sha256:…` in. Zet `UPDATE_OS_ON_START` en `UPDATE_MODS_ON_START` op `"false"` om updates bij het opstarten over te slaan. Deze opties herstellen geen eerdere pakketversies.

Voer `docker compose up -d` uit of implementeer de stack opnieuw. Controleer de wereld en mods voordat je oude mappen `headless.previous.*` verwijdert. Schakel beveiligingsupdates na de test weer in.

</details>

**Factorio** — Stop de server, maak een back-up van je opgeslagen spellen en voer het installatiescript opnieuw uit in de projectmap. Kies hetzelfde kanaal om het te behouden. Start de server pas als de installatie is gelukt.

Gebruik je een stackbeheerder? Stop en start de server dan via die interface. Voer op de host alleen het installatiescript uit.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio && docker compose start factorio
```

Het script bewaart de vorige spelbestanden in `/opt/factorio/headless.previous.*`. Maak apart een back-up van `saves/`.

**Container** — Voer `docker compose pull && docker compose up -d` uit om een nieuwe image in gebruik te nemen. Een nieuwe publicatie op GHCR laat actieve servers ongemoeid.

**Ubuntu** — De standaardimage installeert bij het opstarten de beschikbare beveiligingsupdates. Er zijn geen geplande herstarts. Als de index voor Ubuntu-beveiligingsupdates onbereikbaar is, start de server met een waarschuwing.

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

## Containerbeveiliging

[Meld een kwetsbaarheid privé](https://github.com/fratzi/factorio-docker/security/advisories/new). Deel geen details over kwetsbaarheden, tokens of wachtwoorden in openbare issues.

**RCON** — Stel TCP-poort 27015 niet open voor internet. De meegeleverde client gebruikt `127.0.0.1`. RCON is onversleuteld. Beperk de toegang tot `config/rconpw` en back-ups.

### Controles in de repository

- **Dependabot** gebruikt de afhankelijkheidsgraaf van GitHub om te waarschuwen voor bekende kwetsbaarheden. Malwaremeldingen zijn ingeschakeld voor ondersteunde ecosystemen. Dependabot controleert dagelijks op nieuwe versies van Docker-basisimages en GitHub Actions en opent waar mogelijk pull requests voor beveiligingsupdates.
- **CodeQL** analyseert de C-code van de RCON-client en de GitHub Actions-workflows. **Copilot Autofix** kan oplossingen voorstellen voor ondersteunde meldingen.
- **Push protection** kan een push blokkeren als GitHub daarin gevoelige gegevens herkent, zoals bepaalde toegangstokens.

### Containerimages

[Trivy](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml) controleert de images voor AMD64 en ARM64 vóór publicatie. Elke vier uur scant GitHub Actions ook `latest`, `rootless` en `1.0.0` rechtstreeks vanuit GHCR.

Alle bevindingen staan in het logboek. Elke **HIGH**-melding geeft een waarschuwing. Dat geldt ook voor **CRITICAL**-meldingen zonder beschikbare oplossing. Bij een **CRITICAL**-kwetsbaarheid met een beschikbare oplossing of een onvolledige scan mislukt de controle. Tijdens de build blokkeert dit de publicatie.

De geplande scan rapporteert alleen de resultaten. Hij herstart geen servers, installeert geen updates en controleert de apart gekoppelde Factorio-bestanden niet.

Na 60 dagen zonder activiteit in de repository [schakelt GitHub geplande scans uit](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule). Bekijk de laatste uitvoering onder Actions.
