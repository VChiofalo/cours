# Gestion avancée des branches Git : création, fusion, suppression

## 1. Pourquoi des branches ?

Vous travaillez sur une nouvelle page de votre site. Elle est à moitié terminée quand on vous signale un bug urgent sur la page d'accueil. Comment corriger le bug sans livrer la page inachevée ?

Les **branches** permettent de développer plusieurs choses **en parallèle**, sans qu'elles se gênent :

```mermaid
gitGraph
    commit id: "Accueil"
    commit id: "Menu"
    branch feature/contact
    commit id: "Formulaire"
    commit id: "Validation"
    checkout main
    commit id: "Correction bug"
    checkout feature/contact
    commit id: "Style formulaire"
    checkout main
    merge feature/contact id: "Fusion"
```

- La branche `main` contient la version **stable** du projet.
- Chaque fonctionnalité est développée sur **sa propre branche**.
- Quand elle est terminée, on la **fusionne** (*merge*) dans `main`.

## 2. Ce qu'est vraiment une branche

Une branche n'est **pas une copie** du projet. C'est simplement une **étiquette mobile qui pointe vers un commit**. À chaque nouveau commit, l'étiquette de la branche courante avance.

```
                 main
                  ↓
A ──── B ──── C
                  ↑
           feature/contact
```

Juste après sa création, `feature/contact` pointe sur le même commit que `main`. Créer une branche est donc instantané, quelle que soit la taille du projet.

`HEAD` indique **la branche sur laquelle vous êtes**. Après un commit sur `feature/contact` :

```
                 main
                  ↓
A ──── B ──── C
                ╲
                  D
                  ↑
           feature/contact ← HEAD
```

## 3. Créer et changer de branche

```bash
# Lister les branches (* = branche courante)
git branch

# Créer une branche
git branch feature/contact

# Se placer sur une branche
git switch feature/contact

# Créer une branche ET s'y placer (le plus courant)
git switch -c feature/contact
```

> Ancienne syntaxe, toujours très répandue : `git checkout feature/contact` et `git checkout -b feature/contact`.

Une nouvelle branche part **du commit où vous vous trouvez**. Pour démarrer une fonctionnalité, placez-vous d'abord sur `main` :

```bash
git switch main
git switch -c feature/galerie
```

### Changer de branche modifie vos fichiers

Quand vous changez de branche, Git met à jour le répertoire de travail pour refléter le dernier commit de cette branche. Un fichier créé sur `feature/contact` **disparaît** de votre dossier quand vous revenez sur `main`… et réapparaît quand vous retournez sur `feature/contact`. Il n'est pas perdu : il est dans l'historique de la branche.

### Et les modifications non commitées ?

Si vous avez des modifications en cours, Git peut refuser de changer de branche :

```
error: Your local changes to the following files would be overwritten by checkout:
        index.html
Please commit your changes or stash them before you switch branches.
```

Deux solutions : faire un commit, ou mettre les modifications de côté avec `git stash` (vu dans la partie III).

### Nommer ses branches

On utilise des préfixes qui indiquent le type de travail :

| Préfixe | Usage | Exemple |
|---|---|---|
| `feature/` | nouvelle fonctionnalité | `feature/formulaire-contact` |
| `fix/` ou `bugfix/` | correction de bug | `fix/lien-menu` |
| `hotfix/` | correction urgente en production | `hotfix/page-blanche` |
| `docs/` | documentation | `docs/readme` |

Pas d'espaces ni d'accents, des mots séparés par des tirets.

## 4. Fusionner : `git merge`

Pour intégrer le travail d'une branche dans une autre, on se place sur la branche **qui reçoit** les modifications, puis on fusionne :

```bash
git switch main
git merge feature/contact
```

> « Je me place sur `main`, et j'y fais entrer `feature/contact`. »

Selon la situation, Git réalise deux types de fusion.

### Fusion en avance rapide (*fast-forward*)

Si `main` n'a pas bougé depuis la création de la branche, Git n'a rien à combiner : il **avance simplement l'étiquette** `main`.

```
Avant :
A ──── B                ← main
         ╲
           C ──── D     ← feature/contact

Après git merge feature/contact :
A ──── B ──── C ──── D  ← main, feature/contact
```

```
Updating 6158118..36b42a7
Fast-forward
 contact.html | 24 ++++++++++++++++++++++++
 1 file changed, 24 insertions(+)
```

### Fusion avec commit de fusion (*three-way merge*)

Si `main` a reçu d'autres commits entre-temps, les deux historiques ont **divergé**. Git combine les deux et crée un **commit de fusion**, qui a deux parents.

```mermaid
gitGraph
    commit id: "A"
    commit id: "B"
    branch feature/contact
    commit id: "C"
    commit id: "D"
    checkout main
    commit id: "E"
    merge feature/contact id: "Merge"
```

Git ouvre l'éditeur pour le message du commit de fusion, avec un message déjà rempli (`Merge branch 'feature/contact'`). Il suffit d'enregistrer et de fermer le fichier.

Pour donner directement le message :

```bash
git merge feature/contact -m "Fusion du formulaire de contact"
```

Pour forcer un commit de fusion même quand un fast-forward est possible (afin de garder une trace de la branche dans l'historique) :

```bash
git merge --no-ff feature/contact
```

## 5. Les conflits de fusion

Git combine automatiquement les modifications tant qu'elles concernent des fichiers différents, ou des parties différentes d'un même fichier. Mais si **les deux branches ont modifié les mêmes lignes**, Git ne peut pas deviner quelle version garder : c'est un **conflit**.

### Reconnaître un conflit

```bash
git merge feature/tokyo
```

```
Auto-merging index.html
CONFLICT (content): Merge conflict in index.html
Automatic merge failed; fix conflicts and then commit the result.
```

```bash
git status
```

```
On branch main
You have unmerged paths.
  (fix conflicts and run "git commit")
  (use "git merge --abort" to abort the merge)

Changes to be committed:
        new file:   tokyo.html

Unmerged paths:
  (use "git add <file>..." to mark resolution)
        both modified:   index.html
```

La fusion est **en pause**. Les fichiers sans conflit sont déjà prêts (`tokyo.html`), les fichiers en conflit attendent votre intervention (`both modified`).

### Lire les marqueurs de conflit

Git a écrit les deux versions dans le fichier, encadrées par des marqueurs :

```html
<ul>
  <li><a href="index.html">Accueil</a></li>
<<<<<<< HEAD
  <li><a href="paris.html">Paris</a></li>
=======
  <li><a href="tokyo.html">Tokyo</a></li>
>>>>>>> feature/tokyo
</ul>
```

| Marqueur | Signification |
|---|---|
| `<<<<<<< HEAD` | début de la version de la branche courante (`main`) |
| `=======` | séparation |
| `>>>>>>> feature/tokyo` | fin de la version de la branche fusionnée |

### Résoudre le conflit

1. **Éditer le fichier** pour obtenir la version finale souhaitée : garder une version, l'autre, ou un mélange des deux. **Supprimer tous les marqueurs.**

   ```html
   <ul>
     <li><a href="index.html">Accueil</a></li>
     <li><a href="paris.html">Paris</a></li>
     <li><a href="tokyo.html">Tokyo</a></li>
   </ul>
   ```

2. **Marquer le conflit comme résolu** en ajoutant le fichier :

   ```bash
   git add index.html
   ```

3. **Terminer la fusion** par un commit :

   ```bash
   git commit
   ```

   Le message du commit de fusion est déjà prérempli.

### Résoudre avec VS Code

VS Code détecte les conflits et affiche au-dessus de chaque bloc :

- **Accept Current Change** : garder la version de `HEAD` ;
- **Accept Incoming Change** : garder la version de la branche fusionnée ;
- **Accept Both Changes** : garder les deux, l'une après l'autre ;
- **Compare Changes** : afficher les deux versions côte à côte.

Il propose aussi un éditeur de fusion à trois panneaux (**Resolve in Merge Editor**).

### Abandonner la fusion

Si la situation devient confuse, on peut tout annuler et revenir à l'état d'avant le `merge` :

```bash
git merge --abort
```

### Limiter les conflits

- Faire des branches **courtes**, fusionnées rapidement.
- Faire des commits **petits et ciblés**.
- Fusionner régulièrement `main` dans sa branche pour rester à jour.
- Se répartir le travail pour éviter de modifier les mêmes fichiers en même temps.

Un conflit n'est pas une erreur : c'est Git qui vous demande de prendre une décision.

## 6. Supprimer une branche

Une fois fusionnée, une branche n'a plus d'utilité : on la supprime pour garder un dépôt lisible. Les commits, eux, sont conservés dans `main`.

```bash
git branch -d feature/contact
```

Git refuse de supprimer une branche **non fusionnée**, pour éviter de perdre du travail :

```
error: the branch 'feature/brouillon' is not fully merged.
```

Pour forcer la suppression (le travail de la branche sera perdu) :

```bash
git branch -D feature/brouillon
```

> On ne peut pas supprimer la branche sur laquelle on se trouve : placez-vous d'abord sur `main`.

## 7. Les branches et GitHub

Les branches sont **locales** : un `git push` n'envoie que la branche courante.

```bash
# Envoyer une branche sur GitHub
git push -u origin feature/contact

# Lister aussi les branches distantes
git branch -a

# Supprimer une branche sur GitHub
git push origin --delete feature/contact
```

Sur GitHub, le menu déroulant des branches (en haut à gauche de la liste des fichiers) permet de consulter chaque branche, et l'onglet **Insights → Network** affiche le graphe des branches.

## Récapitulatif

| Besoin | Commande |
|---|---|
| Lister les branches | `git branch` (`-a` pour les distantes) |
| Créer une branche et s'y placer | `git switch -c <branche>` |
| Changer de branche | `git switch <branche>` |
| Fusionner une branche dans la branche courante | `git merge <branche>` |
| Forcer un commit de fusion | `git merge --no-ff <branche>` |
| Abandonner une fusion en conflit | `git merge --abort` |
| Supprimer une branche fusionnée | `git branch -d <branche>` |
| Supprimer une branche non fusionnée | `git branch -D <branche>` |
| Envoyer une branche sur GitHub | `git push -u origin <branche>` |
| Supprimer une branche sur GitHub | `git push origin --delete <branche>` |
| Voir le graphe des branches | `git log --oneline --graph --all` |

---

**Pratiquons !! Rdv au fichier `TD-branches-et-fusions.md`**

---

© Vincent Chiofalo
