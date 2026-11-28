# TD - Héberger ses projets sur GitHub

## Contexte

Depuis le début de l'année, vous avez réalisé plusieurs projets en classe : le site HTML/CSS, le jeu « dont vous êtes le héros » en JavaScript, la base de données… Pour l'instant, ils dorment dans un dossier de votre ordinateur.

Un recruteur, un maître de stage ou un client consultera votre profil GitHub pour voir ce que vous savez faire. L'objectif de ce TP est de **créer votre portfolio de code** : chaque projet devient un dépôt Git, publié sur GitHub, avec un historique propre et un README.

## Prérequis

- Git installé et configuré (`user.name`, `user.email`, `init.defaultBranch`).
- Un compte GitHub, avec la même adresse e-mail que dans votre configuration Git.
- Une authentification fonctionnelle : clé SSH ajoutée à GitHub, ou Git Credential Manager sous Windows.

## Étape 1 – Préparer le premier projet

Commencez par le projet **HTML/CSS**.

1. Faites une **copie** du dossier du projet dans un dossier dédié à vos dépôts, par exemple `~/projets-git/`. Vous travaillerez sur cette copie.
2. Ouvrez un terminal (Git Bash sous Windows) **dans ce dossier**.
3. Faites le ménage : supprimez les anciennes archives `.zip`, les fichiers « copie de… », les fichiers de test qui ne servent plus.

## Étape 2 – Initialiser le dépôt

1. Initialisez le dépôt Git dans le dossier du projet.
2. Créez un fichier `.gitignore` adapté au projet (fichiers système, dossier de votre éditeur…).
3. Vérifiez avec `git status` que seuls les fichiers utiles apparaissent.

## Étape 3 – Construire un historique

Plutôt qu'un unique commit « projet », découpez le projet en **plusieurs commits logiques**, comme si vous l'aviez versionné depuis le début. Par exemple :

| Commit | Fichiers |
|---|---|
| `Ajout du .gitignore` | `.gitignore` |
| `Structure HTML de la page d'accueil` | `index.html` |
| `Ajout des pages secondaires` | les autres fichiers `.html` |
| `Mise en forme CSS` | les fichiers `.css` |
| `Ajout des images` | le dossier d'images |

Adaptez le découpage à votre projet. Utilisez `git status` avant chaque `git add`, et `git log --oneline` pour contrôler le résultat.

## Étape 4 – Rédiger le README

Créez un fichier `README.md` à la racine qui contient au minimum :

- le nom du projet ;
- une description en deux ou trois phrases ;
- les technologies utilisées ;
- comment ouvrir ou lancer le projet ;
- une capture d'écran du site (placez l'image dans le dépôt, par exemple dans un dossier `docs/`).

Commitez-le.

## Étape 5 – Publier sur GitHub

1. Créez un dépôt **vide** sur GitHub, du même nom que votre projet.
2. Reliez votre dépôt local au dépôt GitHub.
3. Envoyez votre branche `main`.
4. Rafraîchissez la page du dépôt sur GitHub : vos fichiers, votre README et votre historique (lien *commits*) doivent apparaître.

## Étape 6 – Une modification de plus

Faites une petite amélioration sur le projet (une correction, un ajout dans le README…), commitez-la et envoyez-la sur GitHub. Vérifiez qu'elle apparaît en ligne.

## Étape 7 – Les autres projets

Recommencez les étapes 1 à 5 pour :

1. **Le jeu « dont vous êtes le héros »** (JavaScript).
2. **Le projet de base de données** : scripts SQL de création et d'insertion, schéma (MCD/MLD) exporté en image dans le dépôt.

> ⚠️ Avant chaque `git add`, vérifiez qu'**aucun mot de passe ni identifiant** ne se trouve dans les fichiers. Si un fichier en contient, il doit être ignoré, et remplacé par un modèle avec des valeurs factices (voir le cours, partie « `.gitignore` »).

---

## Bonus

### Bonus 1 – Mettre le site en ligne avec GitHub Pages

GitHub peut héberger gratuitement un site statique (HTML, CSS, JavaScript) directement depuis un dépôt.

1. Sur la page du dépôt du projet HTML/CSS : **Settings → Pages**.
2. Dans *Build and deployment*, choisir *Deploy from a branch*, puis la branche `main` et le dossier `/ (root)`.
3. Après quelques instants, le site est accessible à l'adresse `https://votre-pseudo.github.io/nom-du-depot/`.
4. Ajoutez ce lien dans le README.

Faites de même pour le jeu en JavaScript.

### Bonus 2 – Le README de profil

GitHub affiche un README sur votre page de profil si vous créez un dépôt **portant exactement le même nom que votre pseudo** (par exemple `votre-pseudo/votre-pseudo`).

Créez ce dépôt et rédigez un README de présentation : qui vous êtes, votre formation, les technologies que vous apprenez, et des liens vers vos projets.

### Bonus 3 – Épingler ses projets

Sur votre page de profil GitHub, utilisez **Customize your pins** pour mettre en avant vos meilleurs projets.
