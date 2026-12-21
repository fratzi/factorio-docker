# Factorio Docker · édition Ubuntu

[English](../README.md) · [Deutsch](README.de.md) · **Français** · [Español](README.es.md) · [Nederlands](README.nl.md)

[Démarrage rapide](#démarrage-rapide) · [Dockhand](#dockhand) · [Configuration](#configuration) · [Mises à jour](#mises-à-jour) · [Options avancées](#options-avancées) · [Comparaison avec le projet original](#comparaison-avec-le-projet-original)

Lancez Factorio sur **AMD64 ou ARM64** avec l’[image publique de GHCR](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker), sans connexion au registre ni compilation locale. Les fichiers du jeu restent sur votre hôte dans `/opt/factorio/headless`.

[<img src="https://storage.ko-fi.com/cdn/cup-border.png" width="22" alt=""> Soutenir ce projet sur Ko-fi](https://ko-fi.com/fratzi)

## Démarrage rapide

Pour un **nouveau serveur**. Si vous avez déjà un monde, consultez d’abord [Dockhand et serveurs existants](#dockhand). Il vous faut Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar et xz.

### 1. Installer Factorio Headless

```bash
git clone --depth 1 https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Le [script d’installation](../install-headless.sh) télécharge la dernière version stable pour votre processeur et vérifie [la somme de contrôle SHA-256 publiée par Wube](https://www.factorio.com/download/sha256sums/).

### 2. Configurer le serveur

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Choisissez un nom avec `name` et définissez `game_password` pour limiter l’accès. Pour masquer le serveur dans la liste publique, réglez `public` sur `false` dans `visibility`. Pour le publier, renseignez vos identifiants Factorio `username` et `token` dans ce fichier.

### 3. Démarrer le serveur

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Ouvrez le **port UDP 34197** dans le pare-feu. Dans Factorio, connectez-vous à `your-server:34197`. Appuyez sur Ctrl+C pour quitter les journaux, puis lancez `docker compose exec factorio rcon /players count` pour connaître le nombre de joueurs.

## Dockhand

Arrêtez l’ancien serveur et sauvegardez `/opt/factorio`. Conservez le volume, le port UDP et le réseau. Dans `/opt/factorio`, vérifiez la présence de `headless/bin/` et `headless/data/`. Si le jeu manque, suivez l’étape 1 sur l’hôte.

Dans votre stack, modifiez la ligne `image`. Supprimez les éventuelles entrées `build` et `pull_policy: never`, puis téléchargez l’image et redéployez la stack. Ne lancez jamais deux serveurs sur les mêmes données.

```yaml
image: ghcr.io/fratzi/factorio-docker:latest
```

<details>
<summary>Exemple Compose complet pour une nouvelle stack</summary>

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

Le [tag de l’image](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker) détermine la version du conteneur indépendamment de celle de Factorio.

| Tag | Utilisation |
|---|---|
| `:latest` | Image standard actuelle, utilisée par défaut |
| `:1.0.0` | Version fixe du conteneur |
| `:rootless` | Utilise `1000:1000` et nécessite des droits d’écriture sur les données du serveur. Seules les mises à jour de l’image apportent les correctifs système. |

Ajoutez ou modifiez ces options sous `environment` dans [docker-compose.yml](../docker-compose.yml).

| Paramètre | Valeur par défaut | Fonction |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Choisissez `false` et ajoutez `SAVE_NAME: "myworld"` pour charger `saves/myworld.zip`. |
| `DLC_SPACE_AGE` | `true` | Choisissez `false` pour jouer au jeu de base. |
| `UPDATE_MODS_ON_START` | `false` | Met à jour les mods au démarrage avec vos identifiants Factorio. |
| `UPDATE_OS_ON_START` | `true` | Installe les correctifs de sécurité Ubuntu disponibles au démarrage. |
| `PUID` / `PGID` | `845` / `845` | Définit les identifiants de l’utilisateur et du groupe propriétaires des données du serveur, sauf pour `headless/`. |

Par défaut, le serveur charge la sauvegarde la plus récente ou crée un monde si `saves/` est vide. [Autres options du projet d’origine](https://github.com/factoriotools/factorio-docker#environment-variables)

## Mises à jour

**Conteneur** — Exécutez `docker compose pull && docker compose up -d` pour appliquer une nouvelle image. La publication sur GHCR n’interrompt pas les serveurs en cours d’exécution.

**Ubuntu** — L’image standard installe les correctifs de sécurité disponibles au démarrage. Aucun redémarrage automatique n’est programmé. Si l’index des mises à jour de sécurité Ubuntu est inaccessible, le serveur démarre avec un avertissement.

**Factorio** — Sauvegardez votre monde, puis exécutez ces commandes dans le répertoire du projet pour mettre Factorio à jour.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio
docker compose start factorio
```

Les anciennes versions restent dans `/opt/factorio/headless.previous.*`.

## Options avancées

**Choisir la version du jeu.** Pour une nouvelle installation, exécutez uniquement les deux premières commandes de l’étape 1 et ignorez le script d’installation. Arrêtez le serveur et extrayez l’[archive Headless](https://factorio.com/download) de votre architecture dans un dossier `/opt/factorio/headless/` vide. Placez `bin/` et `data/` directement dans ce dossier, sans sous-dossier `factorio/`. Pour un nouveau serveur, passez à l’étape 2.

**Construire l’image localement.** Lancez la commande suivante à la racine du dépôt. Dans Compose, utilisez `image: localhost/factorio:ubuntu` et `pull_policy: never`, puis exécutez `docker compose up -d`.

```bash
docker build --pull -t localhost/factorio:ubuntu ./docker
```

## Comparaison avec le projet original

| Fonctionnalité | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | Ce fork |
|---|---|---|
| Image de base | Debian stable-slim | Ubuntu 26.04 LTS |
| Fichiers du jeu | Inclus dans chaque version de l’image | Montés depuis `/opt/factorio/headless` |
| Mise à jour du jeu | Télécharger une nouvelle image | Remplacer les fichiers du jeu et redémarrer le serveur |
| Correctifs de sécurité du système | Déployer une image à jour | Installation au démarrage par défaut, sans redémarrage planifié |
| Processeurs | Émulation x64 sur ARM64 pour les anciennes versions | AMD64 et ARM64 en mode natif uniquement (ARM64 à partir de Factorio 2.1) |

L’organisation de `/factorio` et les réglages des sauvegardes, des mods, de Space Age et de RCON suivent les conventions du projet d’origine.

[GitHub Actions](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml) teste les deux architectures avant la publication depuis `master`, puis télécharge les images publiques sans authentification et les démarre avec un programme de test.

[Licence MIT](../LICENSE) · Factorio appartient à Wube Software.
