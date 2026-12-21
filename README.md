# Factorio Docker · Ubuntu edition

**English** · [Deutsch](docs/README.de.md) · [Français](docs/README.fr.md) · [Español](docs/README.es.md) · [Nederlands](docs/README.nl.md)

Run Factorio Headless with Docker Compose and update the game independently of the image.

[<img src="https://storage.ko-fi.com/cdn/cup-border.png" width="22" alt=""> Support this project on Ko-fi](https://ko-fi.com/fratzi)

## What changed from upstream?

| Feature | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | This fork |
|---|---|---|
| Base image | Debian stable-slim | Ubuntu 26.04 LTS |
| Game files | Included in versioned images | Mounted from `/opt/factorio/headless` |
| Game updates | Pull a new image | Replace the game files and restart |
| OS security updates | Deploy a refreshed image | At startup by default, without scheduled restarts |
| CPU support | Emulates x64 on ARM64 for older releases | Native AMD64 and ARM64 only (ARM64 requires Factorio 2.1+) |

The `/factorio` data layout, saves, mods, Space Age and RCON follow upstream conventions.

## 1. Install

Use `ghcr.io/fratzi/factorio-docker:latest` for the current image or `:1.0.0` to pin the container version. Both support AMD64 and ARM64. Install Factorio separately.

Already running a server? Read [Existing servers and Dockhand](#existing-servers-and-dockhand) first.

Requires Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar and xz.

```bash
git clone https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

The [installer](install-headless.sh) downloads the latest stable release and checks [Wube’s SHA-256 checksum](https://www.factorio.com/download/sha256sums/). Alternatively, extract a [Headless release](https://factorio.com/download) into `/opt/factorio/headless/` with `bin/` and `data/` directly inside.

## 2. Configure

For a new server, prepare the settings before the first start.

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Set `name` and use `game_password` to restrict access. For an unlisted server, set `public` to `false` inside `visibility`. Public listings require a Factorio `username` and `token` in this file.

Edit `environment` in [docker-compose.yml](docker-compose.yml) for these options.

| Setting | Default | Purpose |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Set to `false` with `SAVE_NAME: "myworld"` to load `saves/myworld.zip`. |
| `DLC_SPACE_AGE` | `true` | Set to `false` for the base game. |
| `UPDATE_MODS_ON_START` | `false` | Update mods at startup using Factorio credentials. |
| `UPDATE_OS_ON_START` | `true` | Install available Ubuntu security updates on startup. |
| `PUID` / `PGID` | `845` / `845` | Set the owner of the server data, excluding `headless/`. |

By default, the server loads the newest save or creates a world if `saves/` is empty. [More upstream options](https://github.com/factoriotools/factorio-docker#environment-variables)

## 3. Start and connect

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Allow **UDP 34197** through the firewall. Connect to `your-server:34197` in Factorio. Press Ctrl+C to exit the logs and run `docker compose exec factorio rcon /players count` to check players.

## Updates

Back up your world, then update Factorio from the repository directory.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio
docker compose start factorio
```

Previous releases stay in `/opt/factorio/headless.previous.*`. If the Ubuntu security index is unreachable, startup continues with a warning.

To update the container, run `docker compose pull && docker compose up -d`. The `:rootless` image needs writable data for `1000:1000` and receives OS fixes through image updates only.

## Existing servers and Dockhand

Stop the old server and back up `/opt/factorio` before step 1. Keep your settings, `/opt/factorio:/factorio` mount, network and UDP port. In Dockhand, replace the image as shown below, remove any `build` and `pull_policy: never` entries, then pull and redeploy the stack instead of step 3.

```yaml
services:
  factorio:
    image: ghcr.io/fratzi/factorio-docker:latest
```

[MIT license](LICENSE) · Factorio belongs to Wube Software.
