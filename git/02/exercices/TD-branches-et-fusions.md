# TD Branches et fusions : le carnet de voyage

## Contexte

Vous créez un petit site « carnet de voyage » : une page d'accueil avec un menu, et une page par destination. Chaque destination est développée sur **sa propre branche**, puis fusionnée dans `main`.

Le contenu des pages importe peu : l'objectif est de manipuler les branches, les fusions et les conflits. Restez sobres sur le HTML et concentrez-vous sur Git.

> Pendant tout le TP, tapez régulièrement `git status` et `git log --oneline --graph --all` pour suivre ce qui se passe.

## Étape 1 – Créer le dépôt

1. Sur GitHub, créez un dépôt **vide** nommé `carnet-de-voyage`.
2. Clonez-le sur votre machine, dans votre dossier de dépôts.
3. Placez-vous dans le dossier cloné.

Git signale que vous avez cloné un dépôt vide : c'est normal.

## Étape 2 – La base du site sur `main`

1. Créez le fichier `index.html` suivant :

   ```html
   <!DOCTYPE html>
   <html lang="fr">
   <head>
     <meta charset="UTF-8">
     <title>Carnet de voyage</title>
     <link rel="stylesheet" href="style.css">
   </head>
   <body>
     <h1>Mon carnet de voyage</h1>
     <nav>
       <ul>
         <li><a href="index.html">Accueil</a></li>
       </ul>
     </nav>
   </body>
   </html>
   ```

2. Créez un fichier `style.css` avec une première règle de votre choix.
3. Commitez ces deux fichiers sur `main`, puis envoyez-les sur GitHub.

## Étape 3 – Première destination

1. Créez une branche `feature/paris` et placez-vous dessus.
2. Créez une page `paris.html` (un titre et un paragraphe suffisent, avec un lien de retour vers l'accueil).
3. Dans `index.html`, ajoutez un lien vers `paris.html` dans le menu, **juste sous le lien Accueil**.
4. Commitez.
5. Revenez sur `main` et observez le contenu du dossier et de `index.html`. Revenez sur `feature/paris` et observez à nouveau.

## Étape 4 – Deuxième destination

1. Revenez sur `main`.
2. Créez une branche `feature/tokyo` **à partir de `main`**.
3. Créez une page `tokyo.html`.
4. Dans `index.html`, ajoutez un lien vers `tokyo.html` dans le menu, **lui aussi juste sous le lien Accueil**.
5. Commitez.

Affichez le graphe des branches : `feature/paris` et `feature/tokyo` partent toutes les deux du même commit.

## Étape 5 – Fusionner Paris

1. Placez-vous sur `main`.
2. Fusionnez `feature/paris`.
3. Observez le message de Git (*Fast-forward*) et le graphe.

## Étape 6 – Fusionner Tokyo… et résoudre le conflit

1. Toujours sur `main`, fusionnez `feature/tokyo`.
2. Git signale un conflit. Utilisez `git status` pour identifier le fichier concerné.
3. Ouvrez le fichier, repérez les marqueurs de conflit et résolvez-le : le menu final doit contenir **les trois liens** (Accueil, Paris, Tokyo), sans aucun marqueur.
4. Marquez le conflit comme résolu et terminez la fusion.
5. Ouvrez `index.html` dans un navigateur : les deux liens doivent fonctionner.
6. Affichez le graphe : repérez le commit de fusion et ses deux parents.

## Étape 7 – Faire le ménage

1. Supprimez les branches `feature/paris` et `feature/tokyo`.
2. Envoyez `main` sur GitHub.
3. Sur GitHub, consultez l'historique des commits et le graphe (**Insights → Network**).

## Étape 8 – Une fusion sans conflit

1. Créez une branche `feature/rome` à partir de `main`, avec une page `rome.html`. **Ne touchez pas** à `index.html` pour l'instant. Commitez.
2. Envoyez la branche `feature/rome` sur GitHub et vérifiez qu'elle apparaît dans la liste des branches du dépôt.
3. Revenez sur `main` et modifiez `style.css` (couleur des titres, par exemple). Commitez.
4. Fusionnez `feature/rome` dans `main`.
5. Comparez avec les étapes 5 et 6 : il n'y a pas de conflit, mais ce n'est pas un fast-forward non plus.
6. Ajoutez le lien vers Rome dans le menu, directement sur `main`, et commitez.
7. Supprimez la branche `feature/rome` en local **et** sur GitHub, puis envoyez `main`.

## Étape 9 – Trois destinations en parallèle

Créez trois branches à partir de `main` : `feature/new-york`, `feature/lisbonne` et `feature/marrakech`. Sur chacune :

- créez la page de la destination ;
- ajoutez son lien dans le menu de `index.html` ;
- ajoutez une règle CSS dans `style.css`, à la fin du fichier.

Fusionnez ensuite les trois branches dans `main`, l'une après l'autre, en résolvant les conflits. Supprimez les branches et envoyez le résultat sur GitHub.

---

## Bonus

### Bonus 1 – Une branche abandonnée

1. Créez une branche `feature/brouillon`, ajoutez-y une page et commitez.
2. Revenez sur `main` et essayez de supprimer la branche avec `git branch -d`. Lisez le message de Git.
3. Supprimez-la pour de bon.

### Bonus 2 – Abandonner une fusion

1. Provoquez un nouveau conflit avec deux branches qui modifient le même titre `<h1>` de `index.html`.
2. Pendant le conflit, au lieu de le résoudre, annulez la fusion.
3. Vérifiez avec `git status` et `git log` que vous êtes revenu à l'état d'avant la fusion. Résolvez ensuite le conflit pour de bon.

### Bonus 3 – Garder la trace des branches

Créez une branche `feature/berlin`, ajoutez-y la page et son lien, puis fusionnez-la avec l'option `--no-ff`. Comparez le graphe obtenu avec celui de l'étape 5.

### Bonus 4 – Livrer une version

1. Placez une étiquette annotée `v1.0` sur le dernier commit de `main`, et envoyez-la sur GitHub.
2. Sur GitHub, créez une **Release** à partir de cette étiquette (**Releases → Draft a new release**), avec une courte description des destinations disponibles.
3. Publiez le site avec GitHub Pages.
