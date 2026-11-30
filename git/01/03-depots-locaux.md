# Création et gestion de dépôts Git locaux

## 1. Créer un dépôt : `git init`

On se place dans le dossier du projet, puis :

```bash
cd mon-projet
git init
```

```
Initialized empty Git repository in /home/eleve/mon-projet/.git/
```

Git crée un dossier caché `.git`. Votre dossier est désormais un **dépôt Git**.

> ⚠️ Lancez `git init` **dans le dossier du projet**, et une seule fois. Un `git init` dans votre dossier personnel ou sur le Bureau transformerait tout son contenu en dépôt.

Pour voir le dossier caché :

```bash
ls -a
```

## 2. Observer : `git status`

```bash
git status
```

```
On branch main modif

No commits yet

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        index.html
        style.css

nothing added to commit but untracked files present (use "git add" to track)
```

Git indique la branche courante, et l'état des fichiers : ici, deux fichiers **non suivis**. Lisez toujours les messages de `git status` : ils indiquent souvent la commande à taper ensuite.

## 3. Préparer : `git add`

```bash
# Un fichier précis
git add index.html

# Plusieurs fichiers
git add index.html style.css

# Tout le contenu du dossier courant (et des sous-dossiers)
git add .
```

```bash
git status
```

```
On branch main

No commits yet

Changes to be committed:
  (use "git rm --cached <file>..." to unstage)
        new file:   index.html
        new file:   style.css
```

Les fichiers sont dans la **zone de préparation**.

Pour retirer un fichier de la zone de préparation (sans perdre ses modifications) :

```bash
git restore --staged style.css
```

## 4. Enregistrer : `git commit`

```bash
git commit -m "Création de la page d'accueil"
```

```
[main (root-commit) 3f2a1bc] Création de la page d'accueil
 2 files changed, 48 insertions(+)
 create mode 100644 index.html
 create mode 100644 style.css
```

Sans l'option `-m`, Git ouvre l'éditeur configuré pour écrire le message.

### Écrire un bon message de commit

Le message doit permettre de comprendre **ce que fait le commit** sans lire le code.

| ❌ À éviter | ✅ Préférer |
|---|---|
| `modif` | `Ajout du formulaire de contact` |
| `fix` | `Correction du lien cassé dans le menu` |
| `azerty` | `Mise en page responsive de la galerie` |
| `j'ai fait plein de trucs` | *(plusieurs commits, un par sujet)* |

Quelques règles :

- une phrase courte (moins de 70 caractères environ) ;
- **un commit = un sujet** : si votre message contient « et », c'est peut-être deux commits ;
- faire des commits **souvent**, dès qu'une étape fonctionne.

Beaucoup d'équipes utilisent une convention de préfixes (*Conventional Commits*) :

```
feat: ajout du formulaire de contact
fix: correction du lien cassé dans le menu
style: harmonisation des couleurs du footer
docs: ajout du README
```

## 5. Le cycle de travail

Une fois le dépôt créé, on répète toujours le même cycle :

```mermaid
flowchart LR
    A[Modifier des fichiers] --> B[git status]
    B --> C[git add]
    C --> D[git commit]
    D --> A
```

## 6. Consulter l'historique : `git log`

```bash
git log
```

```
commit 8d41e7a0c2b9f1...  (HEAD -> main)
Author: Prénom Nom <prenom.nom@exemple.com>
Date:   Mon Dec 1 10:24:11 2026 +0100

    Ajout du menu de navigation

commit 3f2a1bc95e07d4...
Author: Prénom Nom <prenom.nom@exemple.com>
Date:   Mon Dec 1 10:02:47 2026 +0100

    Création de la page d'accueil
```

Une version plus compacte, très pratique :

```bash
git log --oneline --graph --all
```

```
* 8d41e7a (HEAD -> main) Ajout du menu de navigation
* 3f2a1bc Création de la page d'accueil
```

`HEAD` indique **où vous êtes** : le commit (et la branche) sur lequel vous travaillez.

> `git log` s'ouvre parfois dans un lecteur paginé : flèches pour défiler, `q` pour quitter.

## 7. Ignorer des fichiers : `.gitignore`

Certains fichiers ne doivent **pas** être versionnés :

- les fichiers contenant des **mots de passe ou des clés** (configuration de base de données, `.env`) ;
- les dépendances téléchargées (`vendor/` en PHP, `node_modules/` en JavaScript) : elles se réinstallent ;
- les fichiers générés automatiquement ou propres à votre machine (`.DS_Store`, `Thumbs.db`, réglages de l'éditeur).

On les liste dans un fichier `.gitignore` à la racine du dépôt :

```gitignore
# Identifiants et configuration locale
.env
config/database.php

# Dépendances
vendor/
node_modules/

# Fichiers système
.DS_Store
Thumbs.db

# Éditeurs
.vscode/
.idea/

# Tous les fichiers de log
*.log
```

| Syntaxe | Effet |
|---|---|
| `fichier.txt` | ignore ce fichier, où qu'il soit |
| `dossier/` | ignore tout le dossier |
| `*.log` | ignore tous les fichiers `.log` |
| `/fichier.txt` | ignore ce fichier uniquement à la racine |
| `!important.log` | exception : ne pas ignorer ce fichier |
| `# texte` | commentaire |

Le `.gitignore` est lui-même versionné : on l'ajoute et on le commite comme les autres fichiers.

### Mettre à disposition un modèle de configuration

Si le projet a besoin d'un fichier de configuration ignoré, on versionne un **modèle** sans les vraies valeurs :

```
config/
├── database.php           ← ignoré (vrais identifiants)
└── database.example.php   ← versionné (valeurs factices)
```

Chaque développeur copie le modèle et le complète sur sa machine.

### Un fichier déjà commité ?

Le `.gitignore` n'agit que sur les fichiers **non suivis**. Si le fichier a déjà été commité, il faut d'abord le retirer du suivi (sans le supprimer du disque) :

```bash
git rm --cached config/database.php
git commit -m "Retrait du fichier de configuration du suivi"
```

> ⚠️ Un mot de passe commité reste visible dans l'historique, même après ce retrait. Si le dépôt a été publié, **changez le mot de passe**.

Des modèles de `.gitignore` pour chaque langage existent : [github.com/github/gitignore](https://github.com/github/gitignore), ou [gitignore.io](https://www.toptal.com/developers/gitignore).

## 8. Le README

Le fichier `README.md` présente le projet. GitHub l'affiche automatiquement sur la page du dépôt. Il est écrit en **Markdown** :

```markdown
# Nom du projet

Courte description du projet.

## Technologies

- HTML / CSS
- JavaScript

## Installation

1. Cloner le dépôt
2. Ouvrir `index.html` dans un navigateur

## Auteur

Prénom Nom
```

| Markdown | Résultat |
|---|---|
| `# Titre`, `## Sous-titre` | titres |
| `**gras**`, `*italique*` | **gras**, *italique* |
| `- élément` | liste à puces |
| `1. élément` | liste numérotée |
| `` `code` `` | `code` |
| `[texte](https://...)` | lien |
| `![description](image.png)` | image |

## 9. Publier son dépôt sur GitHub

Votre dépôt existe pour l'instant uniquement sur votre machine. Pour le publier, on le relie à un **dépôt distant** (*remote*) hébergé sur GitHub.

### Créer le dépôt sur GitHub

Sur GitHub : bouton **+ → New repository**.

- Donner un nom (de préférence le même que le dossier local).
- Choisir *Public* ou *Private*.
- **Ne cocher aucune case** (ni README, ni `.gitignore`, ni licence) : votre dépôt local contient déjà le projet, le dépôt GitHub doit être **vide**.

### Relier et envoyer

GitHub affiche alors les commandes à taper, dans la section *…or push an existing repository from the command line* :

```bash
git remote add origin git@github.com:votre-pseudo/mon-projet.git
git branch -M main
git push -u origin main
```

| Commande | Rôle |
|---|---|
| `git remote add origin <adresse>` | enregistre le dépôt distant sous le nom `origin` |
| `git branch -M main` | renomme la branche courante en `main` (si elle s'appelait `master`) |
| `git push -u origin main` | envoie la branche `main` vers `origin`, et mémorise ce lien |

Grâce à `-u`, les envois suivants se font simplement avec :

```bash
git push
```

Le cycle de travail devient :

```mermaid
flowchart LR
    A[Modifier] --> B[git add]
    B --> C[git commit]
    C --> D[git push]
    D --> A
```

### Vérifier les dépôts distants

```bash
git remote -v
```

```
origin  git@github.com:votre-pseudo/mon-projet.git (fetch)
origin  git@github.com:votre-pseudo/mon-projet.git (push)
```

### Récupérer un dépôt existant : `git clone`

Pour récupérer un dépôt depuis GitHub (sur un autre ordinateur, ou le projet de quelqu'un d'autre) :

```bash
git clone git@github.com:votre-pseudo/mon-projet.git
```

Git crée un dossier `mon-projet` contenant les fichiers **et tout l'historique**. Le lien avec `origin` est déjà configuré.

> Le travail à plusieurs sur un même dépôt distant (`pull`, `fetch`, pull requests) est traité dans la partie III.

---

**Pratiquons !! Rdv au fichier `TD-heberger-ses-projets.md`**

---

© Vincent Chiofalo
