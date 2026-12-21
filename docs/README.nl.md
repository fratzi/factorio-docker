# Factorio Docker · Ubuntu-editie

[English](../README.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · [Español](README.es.md) · **Nederlands**

Draai Factorio Headless met Docker Compose en werk het spel onafhankelijk van de Docker-image bij.

[<img src="https://storage.ko-fi.com/cdn/cup-border.png" width="22" alt=""> Steun dit project op Ko-fi](https://ko-fi.com/fratzi)

## Wat is er veranderd ten opzichte van het origineel?

| Onderdeel | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | Deze fork |
|---|---|---|
| Basisimage | Debian stable-slim | Ubuntu 26.04 LTS |
| Spelbestanden | In elke versie van de image opgenomen | Gekoppeld vanuit `/opt/factorio/headless` |
| Spel bijwerken | Een nieuwe image downloaden | Spelbestanden vervangen en de server opnieuw starten |
| Beveiligingsupdates voor het besturingssysteem | Een bijgewerkte image in gebruik nemen | Standaard bij het opstarten, zonder geplande herstarts |
| Processors | x64-emulatie op ARM64 voor oudere versies | Alleen native AMD64 en ARM64 (ARM64 vanaf Factorio 2.1) |

De mapstructuur onder `/factorio` en de instellingen voor opgeslagen spellen, mods, Space Age en RCON volgen het oorspronkelijke project.

## 1. Installeren

Gebruik `ghcr.io/fratzi/factorio-docker:latest` voor de nieuwste image of `:1.0.0` voor een vaste containerversie. Beide ondersteunen AMD64 en ARM64. Installeer Factorio apart.

Heb je al een server? Lees dan eerst [Bestaande servers en Dockhand](#bestaande-servers-en-dockhand).

Je hebt Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar en xz nodig.

```bash
git clone https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Het [installatiescript](../install-headless.sh) downloadt de nieuwste stabiele versie en controleert de [SHA-256-controlesom van Wube](https://www.factorio.com/download/sha256sums/). Je kunt ook zelf een [Headless-versie](https://factorio.com/download) uitpakken. De mappen `bin/` en `data/` moeten direct onder `/opt/factorio/headless/` staan.

## 2. Configureren

Stel een nieuwe server in voordat je hem voor het eerst start.

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Kies een servernaam met `name` en beperk de toegang met `game_password`. Wil je de server uit de openbare lijst houden? Zet dan `public` onder `visibility` op `false`. Voor een openbare vermelding vul je in dit bestand je Factorio-gegevens `username` en `token` in.

Voeg deze opties toe of pas ze aan onder `environment` in [docker-compose.yml](../docker-compose.yml).

| Instelling | Standaardwaarde | Functie |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Kies `false` en voeg `SAVE_NAME: "myworld"` toe om `saves/myworld.zip` te laden. |
| `DLC_SPACE_AGE` | `true` | Kies `false` voor het basisspel. |
| `UPDATE_MODS_ON_START` | `false` | Gebruikt je Factorio-inloggegevens om mods bij het opstarten bij te werken. |
| `UPDATE_OS_ON_START` | `true` | Installeert bij het opstarten de beschikbare beveiligingsupdates voor Ubuntu. |
| `PUID` / `PGID` | `845` / `845` | Bepaalt de gebruikers- en groeps-ID van de eigenaar van de servergegevens, behalve voor `headless/`. |

Standaard laadt de server het laatst opgeslagen spel. Als `saves/` leeg is, maakt de server een nieuwe wereld aan. [Meer opties in het oorspronkelijke project](https://github.com/factoriotools/factorio-docker#environment-variables)

## 3. Starten en verbinding maken

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Open **UDP-poort 34197** in de firewall. Maak in Factorio verbinding met `your-server:34197`. Druk op Ctrl+C om de logweergave te sluiten. Met `docker compose exec factorio rcon /players count` zie je hoeveel spelers er online zijn.

## Updates

Maak een back-up van je wereld en voer deze opdrachten uit in de projectmap om Factorio bij te werken.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio
docker compose start factorio
```

Eerdere versies blijven bewaard in `/opt/factorio/headless.previous.*`. Als de index voor Ubuntu-beveiligingsupdates onbereikbaar is, start de server met een waarschuwing.

Werk de container bij met `docker compose pull && docker compose up -d`. De image `:rootless` vereist schrijfrechten voor `1000:1000` en krijgt alleen systeemupdates via nieuwe images.

## Bestaande servers en Dockhand

Stop de oude server vóór stap 1 en maak een back-up van `/opt/factorio`. Behoud je instellingen, de koppeling `/opt/factorio:/factorio`, het netwerk en de UDP-poort. Vervang in Dockhand de imageregel zoals hieronder en verwijder `build` en `pull_policy: never` als ze aanwezig zijn. Download in plaats van stap 3 de image en implementeer de stack opnieuw.

```yaml
services:
  factorio:
    image: ghcr.io/fratzi/factorio-docker:latest
```

[MIT-licentie](../LICENSE) · Factorio is eigendom van Wube Software.
