# Utilisation des commandes Git pour le versioning logiciel simple

Dans la partie précèdente, nous avons vu comment **enregistrer** des versions (`add`, `commit`, `push`). Voyons maintenant comment **les exploiter** : comparer, annuler, revenir en arrière et marquer des versions.

## 1. Comparer : `git diff`

`git diff` affiche les différences ligne par ligne.

```bash
# Modifications non préparées (répertoire de travail ↔ zone de préparation)
git diff

# Modifications préparées (zone de préparation ↔ dernier commit)
git diff --staged

# Différences entre deux commits
git diff 3f2a1bc 8d41e7a

# Limiter à un fichier
git diff style.css
```

```diff
diff --git a/style.css b/style.css
index 4c1e2a0..9b7f3d1 100644
--- a/style.css
+++ b/style.css
@@ -1,3 +1,4 @@
 body {
-  color: black;
+  color: #222;
+  line-height: 1.6;
 }
```

| Ligne | Signification |
|---|---|
| `-` (rouge) | ligne supprimée |
| `+` (vert) | ligne ajoutée |
| sans signe | contexte, inchangé |

```mermaid
flowchart LR
    W[Répertoire de travail] -- "git diff" --- I[Zone de préparation]
    I -- "git diff --staged" --- R[Dernier commit]
```

## 2. Explorer l'historique

### `git show` : le détail d'un commit

```bash
git show 8d41e7a
```

Affiche le message, l'auteur, la date et les modifications du commit.

### Options utiles de `git log`

```bash
# Historique compact, avec les branches
git log --oneline --graph --all

# Les commits qui concernent un fichier
git log --oneline -- index.html

# Avec le détail des modifications
git log -p

# Les commits d'un auteur
git log --author="Prénom"

# Les 5 derniers commits
git log -5
```

## 3. Désigner un commit

Plusieurs façons de désigner un commit :

| Notation | Désigne |
|---|---|
| `8d41e7a` | le commit dont le hash commence par `8d41e7a` |
| `HEAD` | le commit sur lequel on se trouve |
| `HEAD~1` | le parent de `HEAD` (un commit avant) |
| `HEAD~3` | trois commits avant `HEAD` |
| `main` | le dernier commit de la branche `main` |
| `v1.0` | le commit marqué par l'étiquette `v1.0` |

## 4. Annuler des modifications

Tout dépend de **où** se trouve la modification à annuler.

### Annuler une modification non préparée

```bash
git restore index.html
```

Le fichier revient à son état du dernier commit.

> ⚠️ Les modifications sont **définitivement perdues** : elles n'ont jamais été enregistrées par Git.

### Retirer un fichier de la zone de préparation

```bash
git restore --staged index.html
```

Le fichier reste modifié dans le répertoire de travail, il n'ira simplement pas dans le prochain commit.

### Corriger le dernier commit : `--amend`

Faute dans le message, ou fichier oublié ?

```bash
# Corriger uniquement le message
git commit --amend -m "Ajout du formulaire de contact"

# Ajouter un fichier oublié au dernier commit
git add contact.css
git commit --amend --no-edit
```

`--amend` **remplace** le dernier commit par un nouveau.

> ⚠️ À utiliser uniquement sur un commit **pas encore envoyé** (`push`). Réécrire un commit déjà partagé crée des problèmes pour les autres.

### Annuler un commit : `git revert`

`git revert` crée un **nouveau commit** qui fait l'inverse du commit ciblé. L'historique n'est pas modifié : on ajoute une correction.

```bash
git revert 5d2e8b0
```

```mermaid
gitGraph
    commit id: "A"
    commit id: "B (bug)"
    commit id: "C"
    commit id: "Revert B"
```

C'est **la méthode sûre** pour annuler un commit déjà envoyé sur GitHub.

### Revenir en arrière : `git reset`

`git reset` **déplace la branche** vers un commit précédent. Les commits suivants disparaissent de la branche.

```bash
git reset --soft HEAD~1
git reset --mixed HEAD~1   # comportement par défaut
git reset --hard HEAD~1
```

| Option | Commits annulés | Zone de préparation | Fichiers |
|---|---|---|---|
| `--soft` | oui | modifications conservées, préparées | conservés |
| `--mixed` | oui | vidée | conservés (modifiés) |
| `--hard` | oui | vidée | **revenus à l'état du commit** |

```
Avant :   A ── B ── C   ← main (HEAD)

git reset HEAD~1

Après :   A ── B        ← main (HEAD)
                 ╲
                  C     (n'appartient plus à aucune branche)
```

> ⚠️ `git reset --hard` supprime les modifications des fichiers. Comme `--amend`, `reset` réécrit l'historique : à réserver aux commits **non envoyés**.

### Quelle commande choisir ?

```mermaid
flowchart TD
    Q{Où est la modification<br/>à annuler ?}
    Q -- "Fichier modifié,<br/>pas encore ajouté" --> R1["git restore fichier"]
    Q -- "Fichier ajouté<br/>avec git add" --> R2["git restore --staged fichier"]
    Q -- "Dans un commit" --> P{Commit déjà<br/>envoyé ?}
    P -- Oui --> R3["git revert hash"]
    P -- Non --> R4["git reset ou<br/>git commit --amend"]
```

## 5. Consulter une ancienne version

Pour voir le projet tel qu'il était à un commit donné :

```bash
git switch --detach 3f2a1bc
```

Les fichiers du répertoire de travail reviennent à l'état de ce commit. Git affiche un avertissement :

```
HEAD is now at 3f2a1bc Création de la page d'accueil
You are in 'detached HEAD' state...
```

**`HEAD` détachée** signifie que vous n'êtes plus sur une branche : vous regardez un commit. On peut observer et tester, mais les commits faits ici n'appartiennent à aucune branche.

Pour revenir :

```bash
git switch main
```

> On rencontre aussi l'ancienne syntaxe `git checkout 3f2a1bc`, qui fait la même chose.

Pour récupérer seulement **un fichier** dans une ancienne version :

```bash
git restore --source=3f2a1bc style.css
```

## 6. Marquer des versions : `git tag`

Une **étiquette** (*tag*) donne un nom à un commit précis, en général un numéro de version livrée.

```bash
# Étiquette annotée (recommandée) : auteur, date, message
git tag -a v1.0 -m "Première version en ligne"

# Étiqueter un commit plus ancien
git tag -a v0.9 3f2a1bc -m "Version de démonstration"

# Lister les étiquettes
git tag

# Voir le détail
git show v1.0
```

Les étiquettes ne sont pas envoyées par un simple `git push` :

```bash
# Envoyer une étiquette
git push origin v1.0

# Envoyer toutes les étiquettes
git push --tags
```

Sur GitHub, elles apparaissent dans l'onglet **Tags**, et peuvent servir à publier une **Release**.

### Le versionnage sémantique

La convention la plus répandue pour numéroter les versions est `MAJEUR.MINEUR.CORRECTIF` (*Semantic Versioning*) :

| Partie | On l'augmente quand… | Exemple |
|---|---|---|
| **MAJEUR** | les changements cassent la compatibilité | `1.4.2` → `2.0.0` |
| **MINEUR** | on ajoute une fonctionnalité | `1.4.2` → `1.5.0` |
| **CORRECTIF** | on corrige un bug | `1.4.2` → `1.4.3` |

## Récapitulatif

| Besoin | Commande |
|---|---|
| Voir les modifications en cours | `git diff`, `git diff --staged` |
| Voir le détail d'un commit | `git show <commit>` |
| Annuler une modification non préparée | `git restore <fichier>` |
| Retirer de la zone de préparation | `git restore --staged <fichier>` |
| Corriger le dernier commit (non envoyé) | `git commit --amend` |
| Annuler un commit envoyé | `git revert <commit>` |
| Revenir en arrière (non envoyé) | `git reset [--soft \| --mixed \| --hard] <commit>` |
| Consulter une ancienne version | `git switch --detach <commit>` |
| Marquer une version | `git tag -a v1.0 -m "…"` |

---

© Vincent Chiofalo
