# Factorio Docker · Ubuntu edition

**English** · [Deutsch](docs/README.de.md) · [Français](docs/README.fr.md) · [Español](docs/README.es.md) · [Nederlands](docs/README.nl.md)

[Quick start](#quick-start) · [Dockhand](#dockhand) · [Configuration](#configuration) · [Updates](#updates) · [Advanced](#advanced) · [Upstream comparison](#upstream-comparison)

Run Factorio on **AMD64 or ARM64** with a public [GHCR image](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker). No registry login or local build is required. The game files stay on your host in `/opt/factorio/headless`.

[<img src="https://storage.ko-fi.com/cdn/cup-border.png" width="22" alt=""> Support this project on Ko-fi](https://ko-fi.com/fratzi)

## Quick start

Use this guide for a **new server**. If you already have a world, start with [Dockhand and existing servers](#dockhand). Requires Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar and xz.

### 1. Install Factorio Headless

```bash
git clone --depth 1 https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

The [installer](install-headless.sh) downloads the latest stable version for your CPU and verifies [Wube’s SHA-256 checksum](https://www.factorio.com/download/sha256sums/).

### 2. Edit the server settings

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Set `name` and use `game_password` to restrict access. For an unlisted server, set `public` to `false` inside `visibility`. Public listings require a Factorio `username` and `token` in this file.

### 3. Start the server

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Allow **UDP 34197** through the firewall. Connect to `your-server:34197` in Factorio. Press Ctrl+C to exit the logs and run `docker compose exec factorio rcon /players count` to check players.

## Dockhand

Stop the old server and back up `/opt/factorio`. Keep the existing volume, UDP port and network. In `/opt/factorio`, check that `headless/bin/` and `headless/data/` exist. If the game is missing, run step 1 on the host.

In your existing stack, change the `image` line. Remove `build` and `pull_policy: never` if present, then pull the image and redeploy. Never run two servers on the same data.

```yaml
image: ghcr.io/fratzi/factorio-docker:latest
```

<details>
<summary>Full Compose example for a new stack</summary>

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

## Configuration

[Image tags](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker) select the container version independently of the Factorio version.

| Tag | Use |
|---|---|
| `:latest` | Current regular image, used by default |
| `:1.0.0` | Fixed container release |
| `:rootless` | Runs as `1000:1000`. Requires writable server data and gets OS fixes through image updates only. |

Edit `environment` in [docker-compose.yml](docker-compose.yml) for these options.

| Setting | Default | Purpose |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Set to `false` with `SAVE_NAME: "myworld"` to load `saves/myworld.zip`. |
| `DLC_SPACE_AGE` | `true` | Set to `false` for the base game. |
| `UPDATE_MODS_ON_START` | `false` | Update mods at startup using Factorio credentials. |
| `UPDATE_OS_ON_START` | `true` | Install available Ubuntu security updates on startup. |
| `PUID` / `PGID` | `845` / `845` | Set the owner of the server data, excluding `headless/`. |

By default, the server loads the newest save or creates a world if `saves/` is empty. [More upstream options](https://github.com/factoriotools/factorio-docker#environment-variables)

## Updates

**Container** — Run `docker compose pull && docker compose up -d` to apply a new image. A new release on GHCR leaves running servers untouched.

**Ubuntu** — The regular image installs available security updates at startup. There are no scheduled restarts. If the Ubuntu security index is unreachable, startup continues with a warning.

**Factorio** — Back up your world, then update Factorio from the repository directory.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio
docker compose start factorio
```

Previous releases stay in `/opt/factorio/headless.previous.*`.

## Advanced

**Choose a game version.** For a new installation, run only the first two commands in step 1 and skip the installer. With the server stopped, extract the [Headless archive](https://factorio.com/download) for your CPU into an empty `/opt/factorio/headless/`. Place `bin/` and `data/` directly inside it, without an extra `factorio/` directory. Continue at step 2 for a new server.

**Build locally.** From the repository root, build the image below. In Compose, set `image: localhost/factorio:ubuntu` and `pull_policy: never`, then run `docker compose up -d`.

```bash
docker build --pull -t localhost/factorio:ubuntu ./docker
```

## Upstream comparison

| Feature | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | This fork |
|---|---|---|
| Base image | Debian stable-slim | Ubuntu 26.04 LTS |
| Game files | Included in versioned images | Mounted from `/opt/factorio/headless` |
| Game updates | Pull a new image | Replace the game files and restart |
| OS security updates | Deploy a refreshed image | At startup by default, without scheduled restarts |
| CPU support | Emulates x64 on ARM64 for older releases | Native AMD64 and ARM64 only (ARM64 requires Factorio 2.1+) |

The `/factorio` data layout, saves, mods, Space Age and RCON follow upstream conventions.

[GitHub Actions](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml) tests both architectures before publishing from `master`, then pulls and starts the public images with a stand-in executable.

[MIT license](LICENSE) · Factorio belongs to Wube Software.
