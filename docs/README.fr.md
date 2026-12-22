# Factorio Docker · édition Ubuntu

![Factorio Docker — Serveur sans interface graphique sous Ubuntu LTS pour AMD64 et ARM64](assets/social-preview.jpg)

[![Ubuntu runtime](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml/badge.svg?branch=master)](https://github.com/fratzi/factorio-docker/actions/workflows/ubuntu-runtime.yml)
[![Trivy](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml/badge.svg?branch=master)](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml)
[![GHCR 1.0.0](https://img.shields.io/badge/GHCR-1.0.0-1674C1?logo=docker&logoColor=white)](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker)
[![Ubuntu 26.04 LTS](https://img.shields.io/badge/Ubuntu-26.04%20LTS-E95420?logo=ubuntu&logoColor=white)](../docker/Dockerfile)
[![AMD64 and ARM64](https://img.shields.io/badge/arch-AMD64%20%7C%20ARM64-167D78)](https://github.com/fratzi/factorio-docker/pkgs/container/factorio-docker)
[![MIT](https://img.shields.io/badge/license-MIT-7657AA)](../LICENSE)

[English](../README.md) · [Deutsch](README.de.md) · **Français** · [Español](README.es.md) · [Nederlands](README.nl.md)

Ce conteneur Docker léger, basé sur Ubuntu LTS, permet d’héberger un serveur Factorio Headless sur **AMD64 et ARM64**. Il installe automatiquement les correctifs de sécurité au démarrage. Vous choisissez quand mettre Factorio à jour.

La priorité est d’**appliquer rapidement les correctifs de sécurité du système**. Par défaut, le conteneur standard installe les correctifs disponibles pour Ubuntu à chaque démarrage, sans attendre la publication d’une nouvelle image Docker.

Contrairement aux images qui intègrent une version précise de Factorio, celle-ci utilise les fichiers du jeu que vous installez sur l’hôte. **Vous mettez vous-même à jour le serveur Factorio** en relançant le [script d’installation](../install-headless.sh) et en choisissant Stable ou Experimental.

Par défaut, toutes les données persistantes sont stockées sur votre hôte dans `/opt/factorio/`.

| Répertoire | Description |
|---|---|
| `headless/` | Exécutables de Factorio Headless et fichiers du jeu |
| `config/` | Paramètres du serveur, autorisations et mot de passe RCON |
| `saves/` | Sauvegardes manuelles et automatiques |
| `mods/` | Mods installés et leurs paramètres |
| `scenarios/` | Scénarios personnalisés |
| `script-output/` | Fichiers générés par les scripts du jeu |

Vous pouvez mettre Factorio à jour à tout moment sans reconstruire l’image Docker. Votre configuration et vos sauvegardes sont conservées.

<a href="https://ko-fi.com/fratzi">
  <img src="https://storage.ko-fi.com/cdn/kofi2.png"
       height="45"
       alt="Offrez-moi un café">
</a>

## Démarrage rapide

Pour un **nouveau serveur**. Si vous avez déjà un monde, consultez d’abord [serveurs existants et stacks Compose](#dockhand-portainer-et-dockge). Il vous faut Linux, Docker Compose, Git, Bash, GNU coreutils, wget, tar et xz.

### 1. Installer Factorio Headless

```bash
git clone --depth 1 https://github.com/fratzi/factorio-docker.git
cd factorio-docker
sudo bash install-headless.sh /opt/factorio
```

Choisissez **1. Stable** (Entrée) ou **2. Experimental**. Le [script d’installation](../install-headless.sh) affiche les liens adaptés à votre processeur et vérifie [la somme de contrôle SHA-256 publiée par Wube](https://www.factorio.com/download/sha256sums/). Les deux canaux peuvent proposer la même version.

> **Experimental** — Avant de changer de canal, arrêtez le serveur et copiez vos sauvegardes en lieu sûr. Chaque joueur doit utiliser la [même version de Factorio](https://www.factorio.com/download/experimental) et des mods compatibles. Une sauvegarde créée avec une version plus récente peut devenir illisible sur Stable.

<details>
<summary>Téléchargement manuel et installation sans interaction</summary>

Pour ignorer la question, ajoutez `stable` ou `experimental` à la commande. Sans terminal, le script utilise `stable` par défaut. Choisissez à nouveau le canal à chaque mise à jour.

```bash
sudo bash install-headless.sh /opt/factorio experimental
```

Pour une installation manuelle, ignorez le script de l’étape 1. Téléchargez l’archive adaptée, vérifiez [sa somme SHA-256](https://www.factorio.com/download/sha256sums/) et extrayez-la dans un dossier `/opt/factorio/headless/` vide. Placez `bin/` et `data/` directement dans ce dossier, sans sous-dossier `factorio/`. Pour un nouveau serveur, passez à l’étape 2.

| Processeur | Stable | Experimental |
|---|---|---|
| AMD64 | [Stable](https://factorio.com/get-download/stable/headless/linux64) | [Experimental](https://factorio.com/get-download/experimental/headless/linux64) |
| ARM64 | [Stable](https://factorio.com/get-download/stable/headless/linux-arm64) | [Experimental](https://factorio.com/get-download/experimental/headless/linux-arm64) |

</details>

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

## Dockhand, Portainer et Dockge

Pour une nouvelle stack, suivez les étapes 1 et 2 sur l’hôte Docker. À la place de l’étape 3, collez l’exemple Compose ci-dessous dans [Dockhand](https://dockhand.pro/manual/), [Portainer](https://docs.portainer.io/user/docker/stacks/add) ou [Dockge](https://github.com/louislam/dockge) et déployez la stack.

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

**Serveur existant** — Arrêtez l’ancien serveur et sauvegardez `/opt/factorio`. Conservez le volume, le port UDP et le réseau. Dans `/opt/factorio`, vérifiez la présence de `headless/bin/` et `headless/data/`. Si le jeu manque, suivez l’étape 1 sur l’hôte.

Dans votre stack, modifiez la ligne `image`. Supprimez les éventuelles entrées `build` et `pull_policy: never`, puis téléchargez l’image et redéployez la stack. Ne lancez jamais deux serveurs sur les mêmes données.

```yaml
image: ghcr.io/fratzi/factorio-docker:latest
```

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

Par défaut, le serveur charge la sauvegarde la plus récente ou crée un monde si `saves/` est vide.

[Tous les paramètres du conteneur et leurs valeurs par défaut (en anglais)](parameters.md)

## Mises à jour

<details>
<summary>Sauvegarde et retour à une version précédente</summary>

**Avant la mise à jour**, conservez votre configuration Compose et notez la référence de l’image affichée par la première commande. Arrêtez le serveur, puis copiez tout le répertoire de données. Si vous gérez la stack via une interface, relevez le digest de l’image et arrêtez le serveur dans cette interface. Sur l’hôte, exécutez uniquement le deuxième bloc.

```bash
docker image inspect --format '{{range .RepoDigests}}{{println .}}{{end}}' "$(docker compose images -q factorio)"
docker compose stop factorio
```

```bash
backup=$(sudo mktemp -d /opt/factorio-backup.XXXXXXXX) &&
  sudo cp -a /opt/factorio "$backup/" && echo "$backup"
```

Notez le chemin affiché. Protégez la copie, car elle contient le jeu, les parties, les mods, les paramètres et les mots de passe. Ne continuez que si la copie a réussi.

**Pour revenir en arrière, arrêtez le serveur et choisissez une option**

- **Sauvegarde complète** — Renommez le répertoire actuel `/opt/factorio`, puis recopiez le dossier `factorio/` de la sauvegarde vers `/opt/factorio` avec `sudo cp -a`. Vous retrouverez ainsi les parties et la version du jeu correspondante. Une ancienne version peut refuser de charger une partie plus récente.
- **Fichiers du jeu uniquement** — Renommez `headless/`, puis donnez le nom `headless/` au répertoire `headless.previous.*` de votre choix. Vérifiez d’abord la compatibilité des parties et des mods.

**Redémarrage**

Si vous avez changé d’image, indiquez la référence enregistrée `ghcr.io/fratzi/factorio-docker@sha256:…` dans `image`. Pour ignorer les mises à jour au démarrage, réglez `UPDATE_OS_ON_START` et `UPDATE_MODS_ON_START` sur `"false"`. Ces options ne rétablissent pas les anciennes versions des paquets.

Exécutez `docker compose up -d` ou redéployez la stack. Vérifiez la partie et les mods avant de supprimer les anciens répertoires `headless.previous.*`. Réactivez les mises à jour de sécurité après le test.

</details>

**Factorio** — Arrêtez le serveur, copiez vos sauvegardes en lieu sûr et relancez le script depuis le dépôt. Sélectionnez le même canal pour le conserver. Redémarrez le serveur une fois l’installation réussie.

Si vous utilisez une interface de gestion, arrêtez et démarrez le serveur depuis cette interface. Sur l’hôte, exécutez uniquement le script d’installation.

```bash
docker compose stop factorio
sudo bash install-headless.sh /opt/factorio && docker compose start factorio
```

Le script conserve les anciens fichiers du jeu dans `/opt/factorio/headless.previous.*`. Sauvegardez `saves/` séparément.

**Conteneur** — Exécutez `docker compose pull && docker compose up -d` pour appliquer une nouvelle image. La publication sur GHCR n’interrompt pas les serveurs en cours d’exécution.

**Ubuntu** — L’image standard installe les correctifs de sécurité disponibles au démarrage. Aucun redémarrage automatique n’est programmé. Si l’index des mises à jour de sécurité Ubuntu est inaccessible, le serveur démarre avec un avertissement.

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

## Sécurité des conteneurs

[Signaler une vulnérabilité en privé](https://github.com/fratzi/factorio-docker/security/advisories/new). Ne publiez aucun détail sur une faille, aucun jeton ni aucun mot de passe dans une issue publique.

**RCON** — N’exposez pas le port TCP 27015 à Internet. Le client fourni utilise `127.0.0.1`. RCON fonctionne en clair. Limitez l’accès à `config/rconpw` et aux sauvegardes.

### Contrôles du dépôt

- **Dependabot** utilise le graphe de dépendances de GitHub pour signaler les vulnérabilités connues. Les alertes de logiciels malveillants sont activées pour les écosystèmes pris en charge. Dependabot vérifie chaque jour les versions des images Docker de base et des actions GitHub. Il ouvre des pull requests pour les correctifs de sécurité compatibles.
- **CodeQL** analyse le code C du client RCON et les workflows GitHub Actions. **Copilot Autofix** peut proposer des correctifs pour les alertes prises en charge.
- **Push protection** peut bloquer un envoi si GitHub y détecte un secret d’un type pris en charge.

### Images de conteneurs

[Trivy](https://github.com/fratzi/factorio-docker/actions/workflows/trivy.yml) analyse les images AMD64 et ARM64 avant leur publication. Toutes les quatre heures, GitHub Actions analyse aussi `latest`, `rootless` et `1.0.0` directement depuis GHCR.

Le journal répertorie toutes les vulnérabilités. Celles de niveau **HIGH** et celles de niveau **CRITICAL** sans correctif déclenchent un avertissement. Une vulnérabilité **CRITICAL** avec correctif ou une analyse incomplète fait échouer le contrôle. Lors de la construction, cet échec bloque la publication.

L’analyse planifiée se limite à signaler les résultats. Elle ne redémarre aucun serveur, n’installe aucune mise à jour et ne couvre pas les fichiers de Factorio montés séparément.

Après 60 jours sans activité dans le dépôt, [GitHub désactive les analyses planifiées](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule). Consultez la dernière exécution dans Actions.
