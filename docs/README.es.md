# Factorio Docker · edición Ubuntu

[English](../README.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · **Español** · [Nederlands](README.nl.md)

Ejecuta Factorio Headless con Docker Compose y actualiza el juego de forma independiente de la imagen de Docker.

[<img src="https://storage.ko-fi.com/cdn/cup-border.png" width="22" alt=""> Apoya este proyecto en Ko-fi](https://ko-fi.com/fratzi)

## ¿Qué cambia respecto al proyecto original?

| Característica | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | Este fork |
|---|---|---|
| Imagen base | Debian stable-slim | Ubuntu 26.04 LTS |
| Archivos del juego | Incluidos en cada versión de la imagen | Montados desde `/opt/factorio/headless` |
| Actualización del juego | Descargar una nueva imagen | Reemplazar los archivos del juego y reiniciar el servidor |
| Actualizaciones de seguridad del sistema | Desplegar una imagen actualizada | Se instalan al iniciar el servidor de forma predeterminada, sin reinicios programados |
| Procesadores | Emulación de x64 en ARM64 para versiones antiguas | Solo AMD64 y ARM64 nativos (ARM64 requiere Factorio 2.1 o posterior) |

La estructura de `/factorio` y los ajustes de las partidas guardadas, los mods, Space Age y RCON siguen las convenciones del proyecto original.

## 1. Instalación

Usa `ghcr.io/fratzi/factorio-docker:latest` para obtener la imagen más reciente o `:1.0.0` para fijar la versión del contenedor. Ambas son compatibles con AMD64 y ARM64. Instala Factorio por separado.

¿Ya tienes un servidor? Consulta primero la sección [Servidores existentes y Dockhand](#servidores-existentes-y-dockhand).

Necesitas Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar y xz.

```bash
git clone https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

El [instalador](../install-headless.sh) descarga la última versión estable y comprueba [la suma SHA-256 que publica Wube](https://www.factorio.com/download/sha256sums/). También puedes extraer la [versión Headless](https://factorio.com/download) que prefieras. Las carpetas `bin/` y `data/` deben quedar directamente dentro de `/opt/factorio/headless/`.

## 2. Configuración

Si el servidor es nuevo, prepara la configuración antes de iniciarlo por primera vez.

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Elige un nombre con `name` y usa `game_password` para restringir el acceso. Para ocultar el servidor de la lista pública, asigna el valor `false` a `public` dentro de `visibility`. Para que aparezca en la lista, introduce tu `username` y tu `token` de Factorio en este archivo.

Añade o modifica estas opciones en la sección `environment` de [docker-compose.yml](../docker-compose.yml).

| Opción | Valor predeterminado | Función |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Usa `false` y añade `SAVE_NAME: "myworld"` para cargar `saves/myworld.zip`. |
| `DLC_SPACE_AGE` | `true` | Usa `false` para jugar solo con el juego base. |
| `UPDATE_MODS_ON_START` | `false` | Actualiza los mods al iniciar el servidor con tus credenciales de Factorio. |
| `UPDATE_OS_ON_START` | `true` | Instala las actualizaciones de seguridad disponibles de Ubuntu al iniciar el servidor. |
| `PUID` / `PGID` | `845` / `845` | Define los identificadores del usuario y del grupo propietarios de los datos del servidor, salvo en `headless/`. |

Por defecto, el servidor carga la partida más reciente o crea un mundo si `saves/` está vacío. [Más opciones del proyecto original](https://github.com/factoriotools/factorio-docker#environment-variables)

## 3. Inicio y conexión

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Abre el **puerto UDP 34197** en el cortafuegos. En Factorio, conéctate a `your-server:34197`. Pulsa Ctrl+C para salir de los registros y ejecuta `docker compose exec factorio rcon /players count` para ver el número de jugadores.

## Actualizaciones

Haz una copia de seguridad de tu mundo y ejecuta estos comandos desde el directorio del proyecto para actualizar Factorio.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio
docker compose start factorio
```

Las versiones anteriores se conservan en `/opt/factorio/headless.previous.*`. Si el índice de actualizaciones de seguridad de Ubuntu no está disponible, el servidor muestra una advertencia y continúa el inicio.

Para actualizar el contenedor, ejecuta `docker compose pull && docker compose up -d`. La imagen `:rootless` necesita permisos de escritura para `1000:1000` y solo recibe parches del sistema al actualizar la imagen.

## Servidores existentes y Dockhand

Antes del paso 1, detén el servidor anterior y haz una copia de seguridad de `/opt/factorio`. Conserva la configuración, el montaje `/opt/factorio:/factorio`, la red y el puerto UDP. En Dockhand, sustituye la línea de la imagen como se muestra abajo y elimina `build` y `pull_policy: never` si aparecen. En lugar del paso 3, descarga la imagen y vuelve a desplegar el stack.

```yaml
services:
  factorio:
    image: ghcr.io/fratzi/factorio-docker:latest
```

[Licencia MIT](../LICENSE) · Factorio es propiedad de Wube Software.
