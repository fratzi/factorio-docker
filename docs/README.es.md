# Factorio Docker · edición Ubuntu

[![Ubuntu runtime](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml/badge.svg?branch=master)](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml)
[![Trivy](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml/badge.svg?branch=master)](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml)
[![GHCR 1.0.0](https://img.shields.io/badge/GHCR-1.0.0-1674C1?logo=docker&logoColor=white)](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker)
[![Ubuntu 26.04 LTS](https://img.shields.io/badge/Ubuntu-26.04%20LTS-E95420?logo=ubuntu&logoColor=white)](../docker/Dockerfile)
[![AMD64 and ARM64](https://img.shields.io/badge/arch-AMD64%20%7C%20ARM64-167D78)](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker)
[![MIT](https://img.shields.io/badge/license-MIT-7657AA)](../LICENSE)

[English](../README.md) · [Deutsch](README.de.md) · [Français](README.fr.md) · **Español** · [Nederlands](README.nl.md)

Este contenedor Docker ligero, basado en Ubuntu LTS, permite ejecutar un servidor Factorio Headless en **AMD64 y ARM64**. Instala automáticamente las actualizaciones de seguridad al arrancar. Tú decides cuándo actualizar Factorio.

La [imagen Docker lista para usar](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker) está disponible públicamente en GHCR. Puedes descargarla sin iniciar sesión ni crearla en tu equipo.

Por defecto, todos los datos persistentes se guardan en `/opt/factorio/` en el host.

| Directorio | Descripción |
|---|---|
| `headless/` | Ejecutables de Factorio Headless y archivos del juego |
| `config/` | Configuración del servidor, permisos y contraseña de RCON |
| `saves/` | Partidas guardadas de forma manual y automática |
| `mods/` | Mods instalados y su configuración |
| `scenarios/` | Escenarios personalizados |
| `script-output/` | Archivos generados por los scripts del juego |

Puedes actualizar Factorio cuando quieras sin volver a crear la imagen Docker. Se conservan la configuración y las partidas guardadas.

<a href="https://ko-fi.com/fratzi">
  <img src="https://storage.ko-fi.com/cdn/kofi2.png"
       height="45"
       alt="Invítame a un café">
</a>

## Inicio rápido

Para un **servidor nuevo**. Si ya tienes un mundo, consulta primero [servidores existentes y stacks de Compose](#dockhand-portainer-y-dockge). Necesitas Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar y xz.

### 1. Instalar Factorio Headless

```bash
git clone --depth 1 https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Elige **1. Stable** (Intro) o **2. Experimental**. El [instalador](../install-headless.sh) muestra los enlaces de descarga para tu procesador y verifica [la suma SHA-256 publicada por Wube](https://www.factorio.com/download/sha256sums/). Ambos canales pueden ofrecer la misma versión.

> **Experimental** — Antes de cambiar de canal, detén el servidor y haz una copia de seguridad de las partidas. Cada jugador debe usar la [misma versión de Factorio](https://www.factorio.com/download/experimental) y mods compatibles. Es posible que Stable no pueda abrir partidas guardadas con una versión más reciente.

<details>
<summary>Descarga manual e instalación sin interacción</summary>

Para omitir la pregunta, añade `stable` o `experimental` al final del comando. Sin terminal se utiliza `stable` por defecto. Vuelve a elegir el canal en cada actualización.

```bash
sudo bash install-headless.sh /opt/factorio experimental
```

Para instalar el juego manualmente, omite el script del paso 1. Descarga el archivo correspondiente, verifica [la suma SHA-256](https://www.factorio.com/download/sha256sums/) y extráelo en una carpeta `/opt/factorio/headless/` vacía. Coloca `bin/` y `data/` directamente dentro, sin una subcarpeta `factorio/`. Para un servidor nuevo, continúa con el paso 2.

| Procesador | Stable | Experimental |
|---|---|---|
| AMD64 | [Stable](https://factorio.com/get-download/stable/headless/linux64) | [Experimental](https://factorio.com/get-download/experimental/headless/linux64) |
| ARM64 | [Stable](https://factorio.com/get-download/stable/headless/linux-arm64) | [Experimental](https://factorio.com/get-download/experimental/headless/linux-arm64) |

</details>

### 2. Configurar el servidor

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Elige un nombre con `name` y usa `game_password` para restringir el acceso. Para ocultar el servidor de la lista pública, asigna el valor `false` a `public` dentro de `visibility`. Para que aparezca en la lista, introduce tu `username` y tu `token` de Factorio en este archivo.

### 3. Iniciar el servidor

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Abre el **puerto UDP 34197** en el cortafuegos. En Factorio, conéctate a `your-server:34197`. Pulsa Ctrl+C para salir de los registros y ejecuta `docker compose exec factorio rcon /players count` para ver el número de jugadores.

## Dockhand, Portainer y Dockge

Para un stack nuevo, completa los pasos 1 y 2 en el host de Docker. En lugar del paso 3, pega el ejemplo de Compose de abajo en [Dockhand](https://dockhand.pro/manual/), [Portainer](https://docs.portainer.io/user/docker/stacks/add) o [Dockge](https://github.com/louislam/dockge) y despliega el stack.

<details>
<summary>Ejemplo completo de Compose para un stack nuevo</summary>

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

**Servidor existente** — Detén el servidor anterior y haz una copia de seguridad de `/opt/factorio`. Conserva el volumen, el puerto UDP y la red. En `/opt/factorio`, comprueba que existan `headless/bin/` y `headless/data/`. Si falta el juego, sigue el paso 1 en el host.

En el stack existente, modifica la línea `image`. Elimina `build` y `pull_policy: never` si aparecen, descarga la imagen y vuelve a desplegar el stack. Nunca ejecutes dos servidores con los mismos datos a la vez.

```yaml
image: ghcr.io/fratzi/factorio-docker:latest
```

## Configuración

La [etiqueta de la imagen](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker) define la versión del contenedor independientemente de la versión de Factorio.

| Etiqueta | Uso |
|---|---|
| `:latest` | Imagen estándar actual, usada por defecto |
| `:1.0.0` | Versión fija del contenedor |
| `:rootless` | Se ejecuta como `1000:1000` y necesita permisos de escritura sobre los datos del servidor. Solo recibe parches del sistema al actualizar la imagen. |

Añade o modifica estas opciones en la sección `environment` de [docker-compose.yml](../docker-compose.yml).

| Opción | Valor predeterminado | Función |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Usa `false` y añade `SAVE_NAME: "myworld"` para cargar `saves/myworld.zip`. |
| `DLC_SPACE_AGE` | `true` | Usa `false` para jugar solo con el juego base. |
| `UPDATE_MODS_ON_START` | `false` | Actualiza los mods al iniciar el servidor con tus credenciales de Factorio. |
| `UPDATE_OS_ON_START` | `true` | Instala las actualizaciones de seguridad disponibles de Ubuntu al iniciar el servidor. |
| `PUID` / `PGID` | `845` / `845` | Define los identificadores del usuario y del grupo propietarios de los datos del servidor, salvo en `headless/`. |

Por defecto, el servidor carga la partida más reciente o crea un mundo si `saves/` está vacío.

[Todos los parámetros del contenedor y sus valores predeterminados (en inglés)](parameters.md)

## Actualizaciones

**Factorio** — Detén el servidor, haz una copia de seguridad de las partidas y vuelve a ejecutar el instalador desde el directorio del proyecto. Selecciona el mismo canal para conservarlo. Inicia el servidor solo si la instalación se ha completado correctamente.

Si usas un gestor de stacks, detén e inicia el servidor desde su interfaz. En el host, ejecuta solo el instalador.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio && docker compose start factorio
```

El instalador conserva los archivos anteriores del juego en `/opt/factorio/headless.previous.*`. Haz una copia de seguridad de `saves/` por separado.

**Contenedor** — Ejecuta `docker compose pull && docker compose up -d` para aplicar una nueva imagen. Publicar una imagen en GHCR no interrumpe los servidores en ejecución.

**Ubuntu** — La imagen estándar instala los parches de seguridad disponibles al arrancar. No hay reinicios programados. Si el índice de actualizaciones de seguridad de Ubuntu no está disponible, el servidor muestra una advertencia y continúa el inicio.

## Comparación con el proyecto original

| Característica | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | Este fork |
|---|---|---|
| Imagen base | Debian stable-slim | Ubuntu 26.04 LTS |
| Archivos del juego | Incluidos en cada versión de la imagen | Montados desde `/opt/factorio/headless` |
| Actualización del juego | Descargar una nueva imagen | Reemplazar los archivos del juego y reiniciar el servidor |
| Actualizaciones de seguridad del sistema | Desplegar una imagen actualizada | Se instalan al iniciar el servidor de forma predeterminada, sin reinicios programados |
| Procesadores | Emulación de x64 en ARM64 para versiones antiguas | Solo AMD64 y ARM64 nativos (ARM64 requiere Factorio 2.1 o posterior) |

La estructura de `/factorio` y los ajustes de las partidas guardadas, los mods, Space Age y RCON siguen las convenciones del proyecto original.

[GitHub Actions](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml) prueba ambas arquitecturas antes de publicar desde `master`. Después descarga las imágenes públicas sin iniciar sesión y las ejecuta con un programa de prueba.

[Licencia MIT](../LICENSE) · Factorio es propiedad de Wube Software.

## Seguridad de los contenedores

[Informar de una vulnerabilidad en privado](https://github.com/fratzi/factorio-docker/security/advisories/new). Evita compartir detalles de seguridad, tokens o contraseñas en incidencias públicas.

### Comprobaciones del repositorio

- **Dependabot** utiliza el grafo de dependencias de GitHub para detectar vulnerabilidades conocidas. Las alertas de malware están activadas para los ecosistemas compatibles. Dependabot busca a diario nuevas versiones de las imágenes base de Docker y de las acciones de GitHub. Abre solicitudes de cambios cuando puede aplicar un parche de seguridad.
- **CodeQL** analiza el código C del cliente RCON y los flujos de trabajo de GitHub Actions. **Copilot Autofix** puede sugerir correcciones para las alertas compatibles.
- **Push protection** puede bloquear un envío si GitHub detecta un secreto de un tipo compatible.

### Imágenes de contenedor

[Trivy](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml) analiza las imágenes AMD64 y ARM64 antes de publicarlas. Cada cuatro horas, GitHub Actions también analiza `latest`, `rootless` y `1.0.0` directamente desde GHCR.

El registro incluye todos los hallazgos. Las vulnerabilidades **HIGH** y las **CRITICAL** sin parche generan advertencias. Si existe un parche para una vulnerabilidad **CRITICAL** o el análisis queda incompleto, la comprobación falla. Durante la creación de la imagen, este fallo bloquea la publicación.

El análisis programado solo informa de los resultados. No reinicia servidores, no instala actualizaciones ni analiza los archivos de Factorio montados por separado.
