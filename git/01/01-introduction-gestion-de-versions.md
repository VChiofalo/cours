# Introduction à la gestion de versions et aux principes de base de Git

## 1. Le problème

Vous avez sûrement déjà vu (ou fait) ça :

```
projet/
├── site_v1.zip
├── site_v2.zip
├── site_v2_corrige.zip
├── site_final.zip
├── site_final_VRAI.zip
└── site_final_VRAI_v2_ok_prof.zip
```

Cette façon de faire pose plusieurs problèmes :

- **Impossible de savoir ce qui a changé** entre deux versions sans tout comparer à la main.
- **Impossible de savoir pourquoi** une modification a été faite, ni par qui.
- **Travailler à plusieurs devient un cauchemar** : on s'envoie des fichiers par mail ou sur Discord, on écrase le travail des autres, on fusionne à la main.
- **Revenir en arrière est risqué** : quelle archive contenait la version qui marchait ?

Un **logiciel de gestion de versions** (VCS, *Version Control System*) règle tous ces problèmes.

## 2. La gestion de versions

Un gestionnaire de versions enregistre **l'historique complet** d'un projet. À chaque étape importante, on enregistre une version du projet, accompagnée :

- d'un **message** qui explique ce qui a été fait ;
- de l'**auteur** de la modification ;
- de la **date**.

On peut ensuite :

- consulter l'historique ;
- comparer deux versions ;
- revenir à une version précédente ;
- développer plusieurs fonctionnalités en parallèle ;
- fusionner le travail de plusieurs personnes.

On parle aussi de **gestion de configuration** : savoir à tout moment dans quel état exact se trouve un logiciel, et comment il en est arrivé là.

## 3. Centralisé ou distribué ?

### Les gestionnaires centralisés (SVN, CVS…)

Un **serveur unique** contient l'historique. Chaque développeur récupère seulement la dernière version des fichiers.

```mermaid
flowchart TB
    S[(Serveur<br/>historique complet)]
    A[Poste A<br/>dernière version]
    B[Poste B<br/>dernière version]
    C[Poste C<br/>dernière version]
    S <--> A
    S <--> B
    S <--> C
```

Si le serveur tombe, plus personne ne peut enregistrer de version. Si le serveur est perdu, l'historique est perdu.

### Les gestionnaires distribués (Git, Mercurial…)

Chaque développeur possède **une copie complète du dépôt**, historique compris. On peut travailler hors ligne, enregistrer des versions, consulter l'historique, puis synchroniser avec les autres quand on le souhaite.

```mermaid
flowchart TB
    S[(Dépôt distant<br/>historique complet)]
    A[Poste A<br/>historique complet]
    B[Poste B<br/>historique complet]
    C[Poste C<br/>historique complet]
    S <--> A
    S <--> B
    S <--> C
```

Chaque copie est une sauvegarde complète du projet.

## 4. Git

Git a été créé en **2005 par Linus Torvalds**, le créateur de Linux, pour gérer le développement du noyau Linux (des milliers de contributeurs dans le monde entier). Il est aujourd'hui **le standard** de l'industrie : rapide, distribué, et très efficace pour gérer des branches.

### Git ≠ GitHub

C'est une confusion très fréquente.

| Git | GitHub (et GitLab, Bitbucket…) |
|---|---|
| Un **logiciel** installé sur votre machine | Un **service en ligne** qui héberge des dépôts Git |
| Fonctionne sans Internet | Nécessite Internet |
| Gère l'historique, les branches, les fusions | Ajoute une interface web, des pull requests, des tickets, de l'hébergement de sites… |
| Libre et gratuit | Entreprise (Microsoft pour GitHub) |

Git peut fonctionner sans GitHub. GitHub ne sert à rien sans Git.

## 5. Le vocabulaire de base

### Le dépôt (*repository*, ou *repo*)

C'est le projet versionné : vos fichiers **plus** un dossier caché `.git` qui contient tout l'historique. Supprimer le dossier `.git`, c'est supprimer l'historique.

### Le commit

Un **commit** est une **photo** (un *snapshot*) de l'état du projet à un instant donné. Chaque commit contient :

- l'état de tous les fichiers suivis ;
- un message ;
- un auteur et une date ;
- une référence vers le commit précédent (son **parent**) ;
- un **identifiant unique** (*hash*), par exemple `a3f9c2e81b...`, souvent abrégé en `a3f9c2e`.

Les commits s'enchaînent et forment l'**historique** :

```mermaid
gitGraph
    commit id: "Page d'accueil"
    commit id: "Ajout du menu"
    commit id: "Style du footer"
    commit id: "Correction du lien contact"
```

### La branche

Une **branche** est une ligne de développement indépendante. Elle permet de travailler sur une fonctionnalité sans toucher à la version principale (souvent appelée `main`). Nous les verrons en détail dans la suite

## 6. Les trois zones de Git

C'est **le** concept à comprendre pour bien utiliser Git. Un fichier passe par trois zones :

```mermaid
flowchart LR
    W["Répertoire de travail<br/>(working directory)<br/><i>vos fichiers</i>"]
    I["Zone de préparation<br/>(staging area / index)<br/><i>ce qui ira dans le prochain commit</i>"]
    R["Dépôt<br/>(repository)<br/><i>l'historique des commits</i>"]
    W -- "git add" --> I
    I -- "git commit" --> R
    R -- "git restore / git switch" --> W
```

1. **Le répertoire de travail** : les fichiers tels que vous les voyez et les modifiez dans votre éditeur.
2. **La zone de préparation** (*staging area*) : on y place les modifications que l'on veut inclure dans le prochain commit. C'est une salle d'attente.
3. **Le dépôt** : l'historique des commits, stocké dans `.git`.

Pourquoi une zone intermédiaire ? Pour **choisir** ce qu'on enregistre. Vous avez modifié 5 fichiers mais seulement 2 concernent la correction d'un bug ? Vous ne préparez que ces 2 fichiers, vous faites un commit « Correction du bug », puis vous vous occupez des 3 autres dans un second commit.

> **Analogie** : vous préparez un colis. Le répertoire de travail, c'est votre chambre. La zone de préparation, c'est le carton ouvert dans lequel vous mettez les objets à envoyer. Le commit, c'est fermer le carton, coller l'étiquette (le message) et l'envoyer.

## 7. Les états d'un fichier

Du point de vue de Git, un fichier peut être :

| État | Signification |
|---|---|
| **Non suivi** (*untracked*) | Git voit le fichier mais ne le versionne pas encore |
| **Modifié** (*modified*) | Le fichier suivi a changé depuis le dernier commit |
| **Préparé** (*staged*) | La modification est dans la zone de préparation |
| **Validé** (*committed*) | La modification est enregistrée dans l'historique |

```mermaid
stateDiagram-v2
    direction LR
    [*] --> NonSuivi: création du fichier
    NonSuivi --> Prepare: git add
    Valide --> Modifie: modification du fichier
    Modifie --> Prepare: git add
    Prepare --> Valide: git commit
    NonSuivi: Non suivi
    Modifie: Modifié
    Prepare: Préparé
    Valide: Validé
```

La commande `git status` affiche à tout moment l'état de vos fichiers. C'est la commande que vous taperez le plus souvent.

---

© Vincent Chiofalo
