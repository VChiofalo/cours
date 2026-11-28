# TD – Héberger ses projets sur GitHub · Correction (enseignant)

## Étapes 1 et 2 – Préparer et initialiser

```bash
mkdir -p ~/projets-git
cp -r ~/Documents/cours/site-html-css ~/projets-git/
cd ~/projets-git/site-html-css

git init
```

Exemple de `.gitignore` pour le projet HTML/CSS :

```gitignore
# Fichiers système
.DS_Store
Thumbs.db

# Éditeurs
.vscode/
.idea/

# Archives
*.zip
```

```bash
git status
```

Seuls les fichiers du site et le `.gitignore` doivent apparaître en *Untracked files*.

## Étape 3 – Historique en plusieurs commits

```bash
git add .gitignore
git commit -m "Ajout du .gitignore"

git add index.html
git commit -m "Structure HTML de la page d'accueil"

git add contact.html galerie.html
git commit -m "Ajout des pages secondaires"

git add css/
git commit -m "Mise en forme CSS"

git add images/
git commit -m "Ajout des images"

git log --oneline
```

```
e41b9d2 (HEAD -> main) Ajout des images
a7c03f1 Mise en forme CSS
5d2e8b0 Ajout des pages secondaires
91fa6c3 Structure HTML de la page d'accueil
2b7d4e8 Ajout du .gitignore
```

Points à contrôler : un sujet par commit, des messages explicites, `git status` propre (*nothing to commit, working tree clean*) à la fin.

## Étape 4 – README

````markdown
# Site vitrine – Nom du projet

Site vitrine réalisé en cours de HTML/CSS (Bachelor 1). Il présente …
en trois pages : accueil, galerie et contact.

## Technologies

- HTML5
- CSS3 (Flexbox, Grid, media queries)

## Lancer le projet

Ouvrir le fichier `index.html` dans un navigateur.

## Aperçu

![Capture de la page d'accueil](docs/capture-accueil.png)

## Auteur

Prénom Nom – Bachelor 1 Informatique
````

```bash
mkdir docs
# copie de la capture d'écran dans docs/
git add README.md docs/
git commit -m "docs: ajout du README"
```

## Étape 5 – Publication

Dépôt créé sur GitHub **sans** README, `.gitignore` ni licence.

```bash
# Avec SSH
git remote add origin git@github.com:pseudo/site-html-css.git
# Ou avec HTTPS
# git remote add origin https://github.com/pseudo/site-html-css.git

git branch -M main
git push -u origin main

git remote -v
```

## Étape 6 – Modification supplémentaire

```bash
# modification d'un fichier
git status
git add README.md
git commit -m "docs: précisions sur le lancement du projet"
git push
```

`git push` suffit grâce au `-u` de l'étape précédente.

## Étape 7 – Les autres projets

### Jeu JavaScript

`.gitignore` identique, plus `node_modules/` si le projet a utilisé npm.

### Projet BDD

Structure possible :

```
projet-bdd/
├── .gitignore
├── README.md
├── docs/
│   ├── mcd.png
│   └── mld.png
└── sql/
    ├── 01-creation.sql
    └── 02-insertion.sql
```

Le README peut indiquer comment importer les scripts (ordre d'exécution, SGBD utilisé).

Si un élève a un fichier de connexion (script PHP de test, `.env`…) : l'ignorer et fournir un `*.example`.

---

## Erreurs fréquentes

### `Author identity unknown`

```
*** Please tell me who you are.
```

L'identité n'est pas configurée :

```bash
git config --global user.name "Prénom Nom"
git config --global user.email "prenom.nom@exemple.com"
```

Puis relancer le `git commit`.

### `fatal: not a git repository`

La commande est lancée en dehors du dossier du dépôt. Vérifier avec `pwd`, puis se déplacer dans le bon dossier.

### `git init` dans le mauvais dossier

Symptôme : `git status` liste tout le contenu du dossier personnel ou du Bureau. Supprimer le dossier `.git` créé par erreur (**et seulement celui-là**) :

```bash
cd ~          # le dossier où le git init a été fait par erreur
rm -rf .git
```

### Dépôt imbriqué

Un `git init` dans `~/projets-git/` puis un autre dans chaque projet : le dossier parent voit les projets comme des sous-dépôts. Supprimer le `.git` du dossier parent.

### `error: src refspec main does not match any`

Aucun commit n'a encore été fait (ou la branche ne s'appelle pas `main`). Vérifier avec `git log` et `git branch`, faire le premier commit, ou renommer avec `git branch -M main`.

### `Permission denied (publickey)`

La clé SSH n'est pas reconnue par GitHub :

- vérifier que la clé **publique** (`.pub`) a bien été ajoutée sur GitHub ;
- tester avec `ssh -T git@github.com` ;
- vérifier que l'adresse du remote est bien en `git@github.com:` (`git remote -v`).

### `Support for password authentication was removed`

L'élève a saisi son mot de passe GitHub en HTTPS. Passer par Git Credential Manager (Windows), ou basculer en SSH :

```bash
git remote set-url origin git@github.com:pseudo/site-html-css.git
```

### `remote origin already exists`

Le remote a déjà été ajouté (souvent avec une faute dans l'adresse). Le corriger :

```bash
git remote set-url origin git@github.com:pseudo/site-html-css.git
```

### `! [rejected] main -> main (fetch first)`

Le dépôt GitHub a été créé avec un README (ou une licence) : il contient un commit absent du dépôt local. Le plus simple pour des débutants : supprimer le dépôt GitHub (**Settings → Danger Zone → Delete this repository**) et le recréer vide.

Alternative :

```bash
git pull origin main --allow-unrelated-histories
# résoudre un éventuel conflit sur le README, puis
git push -u origin main
```

### Un fichier ignoré apparaît quand même sur GitHub

Il avait été commité avant l'ajout au `.gitignore` :

```bash
git rm --cached chemin/du/fichier
git commit -m "Retrait du fichier du suivi"
git push
```

S'il contenait un mot de passe : le changer, car il reste dans l'historique.

### `git log` bloqué

Le lecteur paginé est ouvert : `q` pour quitter.

### Éditeur Vim ouvert après `git commit` sans `-m`

`Échap`, puis `:q!` et Entrée pour annuler. Relancer avec `-m`, ou configurer VS Code :

```bash
git config --global core.editor "code --wait"
```

---

## Bonus – Éléments de correction

### GitHub Pages

URL attendue : `https://pseudo.github.io/site-html-css/`. Si le site s'affiche sans style ou sans images : chemins absolus (`/css/style.css`) ou casse différente (`Image.PNG` contre `image.png`). GitHub Pages est sensible à la casse et le site est servi depuis un sous-dossier : utiliser des chemins relatifs (`css/style.css`).

### README de profil

Le dépôt doit s'appeler **exactement** comme le pseudo, être public, et contenir un `README.md` à la racine. GitHub affiche un encadré « ✨ special ✨ repository » à la création quand le nom est correct.
