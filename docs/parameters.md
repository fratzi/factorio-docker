# Factorio Docker parameters

[Back to setup](../README.md) · [Runtime](#runtime) · [Saves](#saves-and-map-generation) · [Network](#network-and-rcon) · [Mods](#mods-and-space-age) · [Paths](#directories-and-logs) · [Server files](#server-files)

Set these variables under `services.factorio.environment` in [docker-compose.yml](../docker-compose.yml) or your stack editor. Quote values and use lowercase `"true"` and `"false"`. Run `docker compose up -d` or redeploy the stack to apply changes.

For example, to load `/opt/factorio/saves/myworld.zip` with the default mount, use this section in the existing service.

```yaml
environment:
  LOAD_LATEST_SAVE: "false"
  SAVE_NAME: "myworld"
  GENERATE_NEW_SAVE: "false"
```

All file paths below are **inside the container**. The default mount maps `/opt/factorio` on the host to `/factorio` in the container. Keep game files in `/factorio/headless/`. The [host installer](../install-headless.sh) selects Stable or Experimental. The container reads the installed game version from `headless/data/base/info.json`.

## Runtime

| Variable | Default | Effect |
|---|---|---|
| `PUID` | `845` | Numeric user ID for the server process and persistent data. Use a positive integer. |
| `PGID` | `845` | Numeric group ID for the server process and persistent data. Use a positive integer. |
| `UPDATE_OS_ON_START` | `true` | Install available Ubuntu security updates at startup. Set to `"false"` to skip this step. |
| `TZ` | `Europe/Berlin` in the example | Container time zone. The image leaves this variable unset. |

The regular image [starts as root](../docker/files/ubuntu-start.sh), checks for the game, applies updates and adjusts ownership under `/factorio` except for `headless/`. It then runs the server as `PUID:PGID`. An unavailable security index produces a warning. A failed package installation stops startup. There are no scheduled restarts.

The `:rootless` image runs as `1000:1000` by default. When running as a non-root user, prepare writable data directories yourself. The startup script skips ownership changes and OS updates regardless of these variables. Pull a refreshed image for OS fixes.

## Saves and map generation

| Variable | Default | Effect |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Ask Factorio to load the latest save, even when `SAVE_NAME` is set. Use `"false"` to select a file explicitly. |
| `SAVE_NAME` | Unset | A name relative to `SAVES`, with or without `.zip`, or a complete absolute container path including the extension. |
| `GENERATE_NEW_SAVE` | `false` | Set to `"true"` with a nonempty `SAVE_NAME` to create the file if missing. Existing files are kept. |
| `PRESET` | Unset | Map preset for a new world. Existing worlds are unaffected. |

**First start.** If `SAVES` contains no ZIP saves and generation was not explicitly requested, the [entrypoint](../docker/files/docker-entrypoint.sh) creates `SAVE_NAME` or falls back to `_autosave1.zip`. Check the volume mount if you expected an existing world. With other saves present, selecting a missing file fails unless generation is enabled.

**Create and play a named world.** Set `GENERATE_NEW_SAVE: "true"`, `LOAD_LATEST_SAVE: "false"` and `SAVE_NAME: "railworld"`. Add `PRESET: "rail-world"` to use that preset. After creation, switch generation back to `"false"` to avoid recreating a missing save.

Common presets include `default`, `rich-resources`, `marathon`, `death-world`, `death-world-marathon`, `rail-world` and `ribbon-world`. Availability depends on the game version and mods. Leave `PRESET` empty to use `map-gen-settings.json` and `map-settings.json` in `CONFIG` without a preset.

## Network and RCON

| Variable | Default | Effect |
|---|---|---|
| `PORT` | `34197` | UDP game port inside the container. Keep the Compose mapping and firewall in sync, for example `34197:34197/udp`. |
| `BIND` | Unset | Bind to a local IPv4 or IPv6 address. An explicit port in `0.0.0.0:34201` or `[::]:34201` overrides `PORT`. A bare IPv6 address uses `PORT`. |
| `RCON_PORT` | `27015` | TCP port for RCON, the bundled client and the health check. |

The server generates `CONFIG/rconpw` with `umask 077` (mode `0600`) if it is missing. Existing files keep their permissions. For an existing installation, check that only the server account can read the file and protect any backups that contain it.

RCON sends credentials and commands in cleartext. Keep TCP 27015 off public networks and limit access from other containers. The bundled client connects to `127.0.0.1`, so you can run `docker compose exec factorio rcon /players count` without publishing the RCON port.

## Mods and Space Age

| Variable | Default | Effect |
|---|---|---|
| `DLC_SPACE_AGE` | `true` | Enable the bundled Space Age mods. Use `"false"` for the base game or specify a space-separated selection such as `"quality elevated-rails"`. |
| `UPDATE_MODS_ON_START` | Off | Set to `"true"` to check enabled third-party mods in `mod-list.json` for compatible updates at startup. |
| `UPDATE_IGNORE` | Unset | Comma-separated internal mod names to skip, for example `"mod-a,mod-b"`. |
| `USERNAME` | Unset | Factorio account name used by the mod updater. |
| `TOKEN` | Unset | Factorio account token used by the mod updater. Keep it out of version control. |

The [DLC script](../docker/files/docker-dlc.sh) manages `elevated-rails`, `quality`, `space-age` and `recycler` in `MODS/mod-list.json`. A partial selection disables the unlisted built-in DLC mods. Choose a set compatible with your save and clients.

The [mod updater](../docker/files/docker-update-mods.sh) checks each credential in this order.

1. Docker secret at `/run/secrets/username` or `/run/secrets/token`
2. Corresponding environment variable
3. The `username` or `token` field in `SERVER_SETTINGS_FILE`

**Public listing** uses the credentials in the server settings JSON. Providing only the mod updater variables does not configure the public listing.

## Directories and logs

| Variable | Default | Effect |
|---|---|---|
| `CONFIG` | `/factorio/config` | Default directory for server files, map settings and the RCON password. |
| `MODS` | `/factorio/mods` | Mod directory used by the server, DLC script and mod updater. |
| `SAVES` | `/factorio/saves` | Directory the startup script scans for saves and uses for relative save names. |
| `SCENARIOS` | `/factorio/scenarios` | Scenario directory created at startup. |
| `SCRIPTOUTPUT` | `/factorio/script-output` | Script output directory created at startup. |
| `CONSOLE_LOG_LOCATION` | Unset | Additional console log file, for example `/factorio/console.log`. Its parent directory must be writable. |

Changing a directory variable does not move existing data. The [game configuration](../docker/files/config.ini) fixes the write directory at `/factorio`. Keep the default save, scenario and script output paths for automatic discovery. For a save elsewhere, use its absolute path and set `LOAD_LATEST_SAVE: "false"`.

## Server files

These defaults follow `CONFIG`. To override one file, use an absolute path such as `/factorio/config/private/server-settings.json`. The [configuration script](../docker/files/server-config.sh) creates missing parent directories and rejects relative paths and directories used as filenames.

| Variable | Default | Contents |
|---|---|---|
| `SERVER_SETTINGS_FILE` | `$CONFIG/server-settings.json` | Server name, visibility, game password and listing credentials. The example settings are copied here if the file is missing. |
| `SERVER_ID_FILE` | `$CONFIG/server-id.json` | Persistent server identity. |
| `SERVER_ADMINLIST_FILE` | `$CONFIG/server-adminlist.json` | Player names with administrator access. |
| `SERVER_BANLIST_FILE` | `$CONFIG/server-banlist.json` | Banned players. |
| `SERVER_WHITELIST_FILE` | `$CONFIG/server-whitelist.json` | Player whitelist. |

---

Adapted from the [upstream environment variables at commit 23a1db8](https://github.com/factoriotools/factorio-docker/blob/23a1db8a5fd0fcabf766f0c570b762857260dac4/README.md#environment-variables) under the [MIT license](../LICENSE). Defaults reflect this fork’s [Dockerfile](../docker/Dockerfile) and startup scripts.
