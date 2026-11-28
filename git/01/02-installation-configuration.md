# Installation et configuration de Git

## 1. Installer Git

### Windows

1. Télécharger l'installeur sur [git-scm.com](https://git-scm.com/download/win).
2. Lancer l'installation. Les options par défaut conviennent, avec deux points d'attention :
   - **Éditeur par défaut** : choisir *Visual Studio Code* (plutôt que Vim).
   - **Nom de la branche initiale** : choisir *Override the default branch name* et saisir `main`.
3. L'installation fournit **Git Bash**, un terminal qui permet d'utiliser les mêmes commandes que sous Linux ou macOS. C'est celui que nous utiliserons.

### macOS

Git est installé avec les outils de développement d'Apple :

```bash
xcode-select --install
```

Ou, si Homebrew est installé :

```bash
brew install git
```

### Linux (Debian / Ubuntu)

```bash
sudo apt update
sudo apt install git
```

### Vérifier l'installation

```bash
git --version
```

```
git version 2.47.0
```

Le numéro peut varier, l'important est que la commande réponde.

## 2. Configurer son identité

Chaque commit enregistre un auteur. Avant le premier commit, il faut donc dire à Git qui vous êtes :

```bash
git config --global user.name "Prénom Nom"
git config --global user.email "prenom.nom@exemple.com"
```

> Utilisez **la même adresse e-mail que votre compte GitHub** : c'est grâce à elle que GitHub associe vos commits à votre profil.

## 3. Les autres réglages utiles

```bash
# Nom de la branche principale des nouveaux dépôts
git config --global init.defaultBranch main

# Éditeur utilisé par Git (messages de commit, fusions…)
git config --global core.editor "code --wait"

# Couleurs dans le terminal
git config --global color.ui auto
```

### Les fins de ligne

Windows et Linux/macOS ne terminent pas les lignes de la même façon (`CRLF` contre `LF`). Pour éviter que Git considère tous les fichiers comme modifiés quand on change de système :

```bash
# Sous Windows
git config --global core.autocrlf true

# Sous macOS / Linux
git config --global core.autocrlf input
```

## 4. Les trois niveaux de configuration

| Niveau | Option | Portée | Fichier |
|---|---|---|---|
| Système | `--system` | Tous les utilisateurs de la machine | `/etc/gitconfig` |
| Global | `--global` | Votre utilisateur, tous vos dépôts | `~/.gitconfig` |
| Local | `--local` (par défaut) | Le dépôt courant uniquement | `.git/config` |

Le niveau le plus précis l'emporte : un réglage local écrase un réglage global.

Exemple : utiliser une adresse e-mail différente pour un projet d'entreprise :

```bash
cd mon-projet-pro
git config user.email "prenom.nom@entreprise.com"
```

### Consulter la configuration

```bash
# Toute la configuration et d'où vient chaque valeur
git config --list --show-origin

# Une valeur précise
git config user.name
```

## 5. Créer son compte GitHub

1. Créer un compte sur [github.com](https://github.com).
2. Choisir un **nom d'utilisateur professionnel** : il apparaîtra sur votre CV et dans l'adresse de vos projets (`github.com/votre-pseudo`).
3. Utiliser la même adresse e-mail que dans `git config`.

## 6. S'authentifier auprès de GitHub

Depuis 2021, GitHub **n'accepte plus le mot de passe du compte** pour envoyer du code depuis le terminal. Deux solutions :

### Solution 1 : HTTPS avec le gestionnaire d'identifiants (Windows)

Git pour Windows installe **Git Credential Manager**. Au premier envoi vers GitHub, une fenêtre de navigateur s'ouvre pour vous connecter. L'autorisation est ensuite mémorisée.

C'est la solution la plus simple sous Windows : il n'y a rien à préparer.

### Solution 2 : SSH (toutes plateformes)

SSH utilise une **paire de clés** :

- une **clé privée**, qui reste sur votre ordinateur et ne se partage **jamais** ;
- une **clé publique**, que l'on donne à GitHub.

#### Générer la paire de clés

```bash
ssh-keygen -t ed25519 -C "prenom.nom@exemple.com"
```

Appuyez sur Entrée pour accepter l'emplacement par défaut. Une *passphrase* (mot de passe de la clé) vous est proposée : elle est recommandée, mais vous pouvez la laisser vide.

Deux fichiers sont créés dans le dossier `~/.ssh/` :

| Fichier | Rôle |
|---|---|
| `id_ed25519` | Clé **privée** : ne la donnez à personne |
| `id_ed25519.pub` | Clé **publique** : c'est celle-ci qu'on copie sur GitHub |

#### Ajouter la clé publique sur GitHub

1. Afficher la clé publique et la copier :

   ```bash
   cat ~/.ssh/id_ed25519.pub
   ```

2. Sur GitHub : **Settings → SSH and GPG keys → New SSH key**.
3. Donner un titre (« PC portable », par exemple) et coller la clé.

#### Tester la connexion

```bash
ssh -T git@github.com
```

À la première connexion, confirmer avec `yes`. Le message attendu :

```
Hi votre-pseudo! You've successfully authenticated, but GitHub does not provide shell access.
```

> Avec SSH, on utilise les adresses de dépôt qui commencent par `git@github.com:` plutôt que `https://github.com/`. GitHub affiche les deux sur la page de chaque dépôt (bouton **Code**).

---

© Vincent Chiofalo
