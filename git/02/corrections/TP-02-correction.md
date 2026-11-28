# TP 02 – Branches et fusions · Correction (enseignant)

## Étape 1 – Créer le dépôt

```bash
cd ~/projets-git
git clone git@github.com:pseudo/carnet-de-voyage.git
cd carnet-de-voyage
```

```
Cloning into 'carnet-de-voyage'...
warning: You appear to have cloned an empty repository.
```

## Étape 2 – Base du site

```bash
# création de index.html et style.css
git add index.html style.css
git commit -m "Page d'accueil du carnet"
git push -u origin main
```

Le `-u` est nécessaire au premier envoi, même après un `clone`, car la branche `main` n'existe pas encore sur le dépôt vide.

## Étape 3 – Paris

```bash
git switch -c feature/paris
```

`paris.html` :

```html
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <title>Paris – Carnet de voyage</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <h1>Paris</h1>
  <p>La ville lumière.</p>
  <a href="index.html">Retour à l'accueil</a>
</body>
</html>
```

Menu de `index.html` :

```html
<ul>
  <li><a href="index.html">Accueil</a></li>
  <li><a href="paris.html">Paris</a></li>
</ul>
```

```bash
git add paris.html index.html
git commit -m "Ajout de la page Paris"

git switch main          # paris.html disparaît, le lien aussi
git switch feature/paris # tout réapparaît
```

C'est le point à faire constater : changer de branche modifie le répertoire de travail, rien n'est perdu.

## Étape 4 – Tokyo

```bash
git switch main
git switch -c feature/tokyo
# tokyo.html + lien sous Accueil
git add tokyo.html index.html
git commit -m "Ajout de la page Tokyo"

git log --oneline --graph --all
```

```
* 9893802 (HEAD -> feature/tokyo) Ajout de la page Tokyo
| * 36b42a7 (feature/paris) Ajout de la page Paris
|/
* 6158118 (origin/main, main) Page d'accueil du carnet
```

Erreur fréquente : créer `feature/tokyo` depuis `feature/paris` (oubli du `git switch main`). Dans ce cas, Tokyo contient Paris, les deux fusions seront des fast-forward et il n'y aura **pas de conflit**. Faire recommencer l'étape :

```bash
git switch main
git branch -D feature/tokyo
git switch -c feature/tokyo
```

## Étape 5 – Fusion de Paris

```bash
git switch main
git merge feature/paris
```

```
Updating 6158118..36b42a7
Fast-forward
 index.html | 1 +
 paris.html | 1 +
 2 files changed, 2 insertions(+)
 create mode 100644 paris.html
```

Fusion en **avance rapide** : `main` n'avait pas bougé depuis la création de `feature/paris`, Git a seulement avancé l'étiquette.

## Étape 6 – Fusion de Tokyo et conflit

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

Contenu de `index.html` :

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

Résolution attendue (ou *Accept Both Changes* dans VS Code) :

```html
<ul>
  <li><a href="index.html">Accueil</a></li>
  <li><a href="paris.html">Paris</a></li>
  <li><a href="tokyo.html">Tokyo</a></li>
</ul>
```

```bash
git add index.html
git commit               # message prérempli : Merge branch 'feature/tokyo'
git log --oneline --graph --all
```

```
*   c6b0178 (HEAD -> main) Merge branch 'feature/tokyo'
|\
| * 9893802 (feature/tokyo) Ajout de la page Tokyo
* | 36b42a7 (feature/paris) Ajout de la page Paris
|/
* 6158118 (origin/main) Page d'accueil du carnet
```

Le commit de fusion a deux parents : `36b42a7` (Paris, côté `main`) et `9893802` (Tokyo).

Points de vigilance :

- marqueurs oubliés dans le fichier (vérifier avec `grep -n '<<<<<<<\|>>>>>>>' index.html`) ;
- Vim ouvert par `git commit` : `:wq` pour valider le message prérempli ;
- `git commit -m` pendant une fusion fonctionne aussi.

## Étape 7 – Ménage

```bash
git branch -d feature/paris feature/tokyo
git push
```

```
Deleted branch feature/paris (was 36b42a7).
Deleted branch feature/tokyo (was 9893802).
```

## Étape 8 – Rome

```bash
git switch -c feature/rome
# rome.html, sans toucher index.html
git add rome.html
git commit -m "Ajout de la page Rome"
git push -u origin feature/rome

git switch main
# modification de style.css
git commit -am "Couleur des titres"

git merge feature/rome
```

Git ouvre l'éditeur pour le message du commit de fusion (ou `git merge feature/rome -m "Merge branch 'feature/rome'"`).

```
Merge made by the 'ort' strategy.
 rome.html | 1 +
 1 file changed, 1 insertion(+)
 create mode 100644 rome.html
```

Les historiques avaient divergé (commit sur `style.css` côté `main`), mais sur des fichiers différents : Git crée un commit de fusion **sans conflit**.

```bash
# lien vers Rome dans le menu
git commit -am "Ajout du lien vers Rome dans le menu"

git branch -d feature/rome
git push origin --delete feature/rome
git push
```

Graphe final :

```
* 1a2b3c4 (HEAD -> main, origin/main) Ajout du lien vers Rome dans le menu
*   e0cd6ff Merge branch 'feature/rome'
|\
| * ceede09 Ajout de la page Rome
* | b6526e3 Couleur des titres
|/
*   c6b0178 Merge branch 'feature/tokyo'
|\
| * 9893802 Ajout de la page Tokyo
* | 36b42a7 Ajout de la page Paris
|/
* 6158118 Page d'accueil du carnet
```

## Étape 9 – Trois destinations en parallèle

```bash
git switch main
git switch -c feature/new-york    # page + lien + CSS, commit
git switch main
git switch -c feature/lisbonne    # page + lien + CSS, commit
git switch main
git switch -c feature/marrakech   # page + lien + CSS, commit

git switch main
git merge feature/new-york        # fast-forward
git merge feature/lisbonne        # conflits dans index.html ET style.css
# résolution, git add index.html style.css, git commit
git merge feature/marrakech       # nouveaux conflits dans les deux fichiers
# résolution, git add, git commit

git branch -d feature/new-york feature/lisbonne feature/marrakech
git push
```

Résultat attendu dans `style.css` : les trois règles conservées, l'une après l'autre. Faire remarquer qu'un conflit peut toucher **plusieurs fichiers** à la fois : `git status` les liste tous dans *Unmerged paths*.

---

## Bonus

### Bonus 1 – Branche abandonnée

```bash
git switch -c feature/brouillon
# ajout d'une page, commit
git switch main
git branch -d feature/brouillon
```

```
error: the branch 'feature/brouillon' is not fully merged.
hint: If you are sure you want to delete it, run 'git branch -D feature/brouillon'
```

```bash
git branch -D feature/brouillon
```

### Bonus 2 – Abandon de fusion

```bash
git switch -c fix/titre-a       # modifie le <h1>, commit
git switch main
git switch -c fix/titre-b       # modifie le <h1> autrement, commit
git switch main
git merge fix/titre-a           # fast-forward
git merge fix/titre-b           # conflit
git merge --abort
git status                      # working tree clean
git log --oneline -3            # aucun commit de fusion
```

### Bonus 3 – `--no-ff`

```bash
git switch -c feature/berlin    # page + lien, commit
git switch main
git merge --no-ff feature/berlin -m "Merge branch 'feature/berlin'"
```

Sans `--no-ff`, ce serait un fast-forward (comme Paris à l'étape 5) et la branche disparaîtrait du graphe. Avec `--no-ff`, on garde un commit de fusion qui montre qu'une fonctionnalité a été développée à part.

### Bonus 4 – Version et Release

```bash
git tag -a v1.0 -m "Première version du carnet de voyage"
git push origin v1.0
```

Release : **Releases → Draft a new release → Choose a tag : v1.0**, titre et description, **Publish release**. GitHub joint automatiquement une archive `.zip` du code source.

GitHub Pages : **Settings → Pages → Deploy from a branch → main / (root)**. URL : `https://pseudo.github.io/carnet-de-voyage/`.
