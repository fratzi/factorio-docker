# Factorio Docker · édition Ubuntu

[English](../README.md) · [Deutsch](README.de.md) · **Français** · [Español](README.es.md) · [Nederlands](README.nl.md)

Lancez Factorio Headless avec Docker Compose et mettez le jeu à jour indépendamment de l’image Docker.

[<img src="https://storage.ko-fi.com/cdn/cup-border.png" width="22" alt=""> Soutenir ce projet sur Ko-fi](https://ko-fi.com/fratzi)

## Quelles différences avec le projet d’origine ?

| Fonctionnalité | [factoriotools/factorio-docker](https://github.com/factoriotools/factorio-docker) | Ce fork |
|---|---|---|
| Image de base | Debian stable-slim | Ubuntu 26.04 LTS |
| Fichiers du jeu | Inclus dans chaque version de l’image | Montés depuis `/opt/factorio/headless` |
| Mise à jour du jeu | Télécharger une nouvelle image | Remplacer les fichiers du jeu et redémarrer le serveur |
| Correctifs de sécurité du système | Déployer une image à jour | Installation au démarrage par défaut, sans redémarrage planifié |
| Processeurs | Émulation x64 sur ARM64 pour les anciennes versions | AMD64 et ARM64 en mode natif uniquement (ARM64 à partir de Factorio 2.1) |

L’organisation de `/factorio` et les réglages des sauvegardes, des mods, de Space Age et de RCON suivent les conventions du projet d’origine.

## 1. Installation

Utilisez `ghcr.io/fratzi/factorio-docker:latest` pour la dernière image ou `:1.0.0` pour conserver une version précise du conteneur. Les deux prennent en charge AMD64 et ARM64. Installez Factorio séparément.

Vous avez déjà un serveur ? Consultez d’abord la section [Serveurs existants et Dockhand](#serveurs-existants-et-dockhand).

Il vous faut Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar et xz.

```bash
git clone https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Le [script d’installation](../install-headless.sh) télécharge la dernière version stable et vérifie [la somme de contrôle SHA-256 publiée par Wube](https://www.factorio.com/download/sha256sums/). Vous pouvez aussi extraire une [archive Headless](https://factorio.com/download) de votre choix. Les dossiers `bin/` et `data/` doivent se trouver directement dans `/opt/factorio/headless/`.

## 2. Configuration

Pour un nouveau serveur, préparez la configuration avant le premier démarrage.

```bash
sudo mkdir -p /opt/factorio/config
sudo cp -n /opt/factorio/headless/data/server-settings.example.json /opt/factorio/config/server-settings.json
sudo chmod 600 /opt/factorio/config/server-settings.json
sudoedit /opt/factorio/config/server-settings.json
```

Choisissez un nom avec `name` et définissez `game_password` pour limiter l’accès. Pour masquer le serveur dans la liste publique, réglez `public` sur `false` dans `visibility`. Pour le publier, renseignez vos identifiants Factorio `username` et `token` dans ce fichier.

Ajoutez ou modifiez ces options sous `environment` dans [docker-compose.yml](../docker-compose.yml).

| Paramètre | Valeur par défaut | Fonction |
|---|---|---|
| `LOAD_LATEST_SAVE` | `true` | Choisissez `false` et ajoutez `SAVE_NAME: "myworld"` pour charger `saves/myworld.zip`. |
| `DLC_SPACE_AGE` | `true` | Choisissez `false` pour jouer au jeu de base. |
| `UPDATE_MODS_ON_START` | `false` | Met à jour les mods au démarrage avec vos identifiants Factorio. |
| `UPDATE_OS_ON_START` | `true` | Installe les correctifs de sécurité Ubuntu disponibles au démarrage. |
| `PUID` / `PGID` | `845` / `845` | Définit les identifiants de l’utilisateur et du groupe propriétaires des données du serveur, sauf pour `headless/`. |

Par défaut, le serveur charge la sauvegarde la plus récente ou crée un monde si `saves/` est vide. [Autres options du projet d’origine](https://github.com/factoriotools/factorio-docker#environment-variables)

## 3. Démarrage et connexion

```bash
docker compose pull
docker compose up -d
docker compose logs -f factorio
```

Ouvrez le **port UDP 34197** dans le pare-feu. Dans Factorio, connectez-vous à `your-server:34197`. Appuyez sur Ctrl+C pour quitter les journaux, puis lancez `docker compose exec factorio rcon /players count` pour connaître le nombre de joueurs.

## Mises à jour

Sauvegardez votre monde, puis exécutez ces commandes dans le répertoire du projet pour mettre Factorio à jour.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio
docker compose start factorio
```

Les anciennes versions restent dans `/opt/factorio/headless.previous.*`. Si l’index des mises à jour de sécurité Ubuntu est inaccessible, le serveur démarre avec un avertissement.

Pour mettre à jour le conteneur, exécutez `docker compose pull && docker compose up -d`. L’image `:rootless` nécessite des droits d’écriture pour `1000:1000` et reçoit les correctifs système uniquement via les mises à jour de l’image.

## Serveurs existants et Dockhand

Avant l’étape 1, arrêtez l’ancien serveur et sauvegardez `/opt/factorio`. Conservez vos réglages, le montage `/opt/factorio:/factorio`, le réseau et le port UDP. Dans Dockhand, remplacez la ligne de l’image comme indiqué ci-dessous et supprimez les éventuelles entrées `build` et `pull_policy: never`. À la place de l’étape 3, téléchargez l’image puis redéployez la stack.

```yaml
services:
  factorio:
    image: ghcr.io/fratzi/factorio-docker:latest
```

[Licence MIT](../LICENSE) · Factorio appartient à Wube Software.
