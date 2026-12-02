# Partie VII (bonus) : Exercices

Les quatre parties de ce fichier sont **indépendantes** : faites celles qui vous intéressent, dans l'ordre que vous voulez. Les fichiers se placent dans le dossier `C:\wamp64\www\php-cours\7-bonus\`.

- La partie A construit un nouveau site, dans `7-bonus/mvc`.
- Les parties B, C et D modifient le site de la partie VI. Copiez-le dans `7-bonus/site`, et mettez à jour `BASE_URL`. Si votre site n'est pas terminé, demandez la version de départ à votre enseignant.

---

## Partie A : Le modèle MVC

### Niveau 1

#### Exercice A.1 : Le squelette

Construisez dans `7-bonus/mvc` l'arborescence du cours.

1. **Configuration** : `config/config.php` (avec `BASE_URL` égale à `/php-cours/7-bonus/mvc/`) et `config/db.php`, repris du site.
2. **Modèle et outils** : copiez les repositories et l'entité `Eleve` de la partie VI dans `src/modeles/`, et `Authentification` et `Validateur` dans `src/outils/`.
3. **Fonctions** : `src/fonctions.php` reprend les fonctions générales du site (`e()`, `dateValide()`, `formaterDate()`, `formaterNote()`, `videEnNull()`, messages flash) et ajoute `url()`, `rediriger()` (nouvelle version) et `afficherVue()`. `pageIntrouvable()` envoie le code 404 et affiche la vue `erreurs/404`.
4. **Démarrage** : `src/init.php` inclut la configuration, la connexion, les fonctions et toutes les classes, puis démarre la session.
5. **Point d'entrée** : `index.php`, avec le routeur du cours et deux routes : `accueil` (les trois nombres de la page d'accueil) et `matieres` (les matières regroupées par département).
6. **Vues** : `layout.php`, `accueil.php`, `matieres/liste.php`, `erreurs/404.php`. Reprenez `style.css` du site.

Vérifiez que `index.php`, `index.php?page=matieres` et `index.php?page=inconnue` (404) fonctionnent, et que l'adresse `index.php?page=EleveRepository` ne fait rien d'autre qu'une 404.

### Niveau 2

#### Exercice A.2 : Élèves et connexion

1. Ajoutez la route `matiere` (fiche d'une matière) au `MatiereControleur`.
2. Créez `EleveControleur` avec les méthodes `liste()` (pagination et tri) et `fiche()`, et leurs vues. La fiche reprend les sections de `sections-eleve.php`.
3. Créez `ConnexionControleur`, avec les méthodes `connexion()` (formulaire et traitement) et `deconnexion()`.
4. Adaptez `Authentification::exigerRole()` : un accès refusé envoie le code 403 et affiche la vue `erreurs/403`, dans le gabarit.
5. Le menu du gabarit s'adapte au rôle de l'utilisateur, comme dans le site.

Après la connexion, l'utilisateur revient à la page demandée, comme en partie V.

#### Exercice A.3 : Les notes

Créez `NoteControleur` avec deux méthodes :

- `ajouter()` : la route `ajouter-note`, avec le formulaire de la partie VI et la classe `Validateur`. Après l'enregistrement, message flash et redirection vers la même route ;
- `supprimer()` : la route `supprimer-note`, qui traite le petit formulaire de suppression de la fiche d'un élève, puis redirige vers cette fiche.

Les deux routes sont réservées aux enseignants et aux administrateurs.

### Niveau 3

#### Exercice A.4 : Des routes plus précises

1. Ajoutez à chaque route la **méthode HTTP** acceptée : `GET`, `POST`, ou les deux. Par exemple :

   ```php
   'supprimer-note' => [NoteControleur::class, 'supprimer', ['POST']],
   ```

   Une route appelée avec une méthode qui n'est pas dans sa liste répond avec le code **405** (« méthode non autorisée ») et une vue `erreurs/405`. Vérifiez qu'ouvrir `index.php?page=supprimer-note` dans le navigateur donne une 405.
2. Ajoutez la route `mon-espace`, réservée aux élèves.
3. Ajoutez un fichier `.htaccess` contenant `Require all denied` dans `config/`, `src/` et `vues/`, et vérifiez que l'adresse de `config/config.php` répond 403.

---

## Partie B : POO avancée

### Niveau 1

#### Exercice B.1 : Un repository parent

1. Créez la classe abstraite `Repository`, avec :
   - le constructeur, qui range `$pdo` dans une propriété `protected` ;
   - les méthodes `protected` `trouverUn()` et `trouverTous()` du cours ;
   - la méthode abstraite `table()` et la méthode publique `compter()` du cours.
2. Faites hériter tous les repositories de `Repository`. Supprimez leurs constructeurs et leurs méthodes `compter()`, et écrivez leur méthode `table()`.
3. Simplifiez les méthodes de lecture des repositories avec `trouverUn()` et `trouverTous()`.

Le site doit fonctionner exactement comme avant. Vérifiez aussi qu'un `new Repository($pdo)` provoque une erreur, et qu'un repository sans méthode `table()` en provoque une autre.

### Niveau 2

#### Exercice B.2 : Des exports CSV

1. Créez l'interface `ExportCsv` du cours, et deux classes qui l'implémentent :
   - `ExportEleves` : prénom, nom, ville et moyenne de tous les élèves ;
   - `ExportNotes` : date, élève, matière et note de toutes les notes, de la plus récente à la plus ancienne.
2. Créez la page `admin/export.php?type=eleves` (ou `notes`), réservée aux enseignants et aux administrateurs. Elle choisit la classe d'export selon le paramètre `type`, à l'aide d'une liste blanche, et appelle la fonction `envoyerCsv()` du cours. Un type inconnu affiche une 404.
3. Ajoutez un lien `Exporter en CSV` sur la liste des élèves, et ouvrez les fichiers téléchargés avec Excel ou LibreOffice. Les accents et le nom `N'Diaye` doivent s'afficher correctement.

#### Exercice B.3 : Des exceptions à vous

1. Créez la classe `ElementIntrouvable`, qui **hérite** de la classe `Exception` de PHP, sans rien y ajouter.
2. Ajoutez à `EleveRepository` une méthode `obtenir(int $id): Eleve`, qui renvoie l'élève ou **lance** une `ElementIntrouvable` avec le message `L'élève n° 999 n'existe pas.`. Faites de même pour `MatiereRepository::obtenir()` et `NoteRepository::obtenir()`.
3. Dans `init.php`, déclarez un gestionnaire d'exceptions avec `set_exception_handler()` : une `ElementIntrouvable` qui n'a été interceptée nulle part affiche la page 404 avec son message ; toute autre exception envoie le code 500 et affiche `Une erreur est survenue.`.
4. Dans les pages qui affichaient une 404 pour un identifiant inconnu, remplacez `trouver()` et le test du `null` par `obtenir()`.

`set_exception_handler()` reçoit une fonction anonyme, comme `spl_autoload_register()` dans le cours :

```php
set_exception_handler(function (Throwable $e): void {
    // …
});
```

`Throwable` désigne toutes les exceptions et toutes les erreurs de PHP. `$e instanceof ElementIntrouvable` vaut `true` si l'exception est de cette classe, ou d'une classe qui en hérite.

### Niveau 3

#### Exercice B.4 : Espaces de noms et chargement automatique

1. Rangez les classes dans des sous-dossiers de `classes/`, avec un espace de noms qui leur correspond :

   | Dossier | Espace de noms | Classes |
   |---|---|---|
   | `classes/Repository/` | `Scholar\Repository` | `Repository` et tous les repositories |
   | `classes/Entite/` | `Scholar\Entite` | `Eleve` |
   | `classes/Outil/` | `Scholar\Outil` | `Authentification`, `Validateur` |
   | `classes/Export/` | `Scholar\Export` | `ExportCsv`, `ExportEleves`, `ExportNotes` |
   | `classes/Exception/` | `Scholar\Exception` | `ElementIntrouvable` |

2. Remplacez toutes les lignes `require_once` des classes, dans `init.php`, par le chargement automatique du cours.
3. Ajoutez les lignes `use` nécessaires dans les classes et dans les pages. N'oubliez pas les classes de PHP (`PDO`, `PDOException`, `Exception`…) dans les fichiers qui ont un espace de noms.

Le site doit fonctionner exactement comme avant.

---

## Partie C : L'envoi de fichiers

Avant les exercices C.3 et C.4, ajoutez la colonne `photo` à la table `student`, dans phpMyAdmin :

```sql
ALTER TABLE student ADD COLUMN photo VARCHAR(255) NULL;
```

Préparez aussi trois fichiers de test : une petite image JPEG ou PNG, une image de plus de 1 Mo, et un fichier texte renommé `faux.jpg`.

### Niveau 1

#### Exercice C.1 : Un premier envoi

Créez la page `7-bonus/C/envoi.php`, en dehors du site, avec un formulaire d'envoi d'un fichier `photo`.

1. Après l'envoi, affichez `$_FILES` avec `var_dump()`.
2. Déplacez le fichier dans un dossier `C/uploads/`, **en gardant son nom d'origine**, et affichez-le dans une balise `<img>`.
3. Supprimez l'attribut `enctype` du formulaire, envoyez de nouveau, et observez `$_FILES` et `$_POST`.
4. Remettez l'attribut. Envoyez `faux.jpg` : la page le range comme une image. Affichez `$_FILES['photo']['type']`.

Cette page est volontairement **dangereuse** : ne la gardez pas sur un serveur en ligne.

#### Exercice C.2 : Un envoi sûr

Créez la page `7-bonus/C/envoi-sur.php`, qui applique toutes les vérifications du cours :

- erreur d'envoi et absence de fichier ;
- taille de 1 Mo au plus ;
- type réel parmi JPEG, PNG et WebP, avec `finfo` ;
- nom aléatoire et extension déduite du type réel.

Chaque refus affiche un message clair. Testez avec les trois fichiers préparés.

### Niveau 2

#### Exercice C.3 : La photo d'un élève

Dans le site :

1. Ajoutez la propriété `photo` (facultative) à l'entité `Eleve` et à la requête de `EleveRepository::trouver()`, et une méthode `EleveRepository::modifierPhoto(int $id, ?string $photo): void`.
2. Écrivez dans `fonctions.php` une fonction `enregistrerImage(array $fichier, string $dossier): string`, qui fait les vérifications de l'exercice C.2, range le fichier et renvoie son nouveau nom. En cas de problème, elle lance une `InvalidArgumentException` avec le message à afficher.
3. Créez la page `admin/photo-eleve.php?id=…`, réservée aux administrateurs, avec un formulaire d'envoi. Après l'envoi, la nouvelle photo est enregistrée, **l'ancienne est supprimée du disque**, puis la page redirige vers la fiche avec un message flash.
4. Sur la fiche de l'élève, affichez la photo ; sans photo, affichez à la place un cercle avec les initiales de l'élève (en CSS, sans image). Ajoutez un lien `Changer la photo` pour les administrateurs.

### Niveau 3

#### Exercice C.4 : Ne rien laisser traîner

1. Sur la page `admin/photo-eleve.php`, ajoutez un bouton `Supprimer la photo` (formulaire `POST`), qui supprime le fichier et remet la colonne à `NULL`.
2. Quand un élève est supprimé, sa photo est supprimée du disque.
3. Placez dans `uploads/eleves/` le fichier `.htaccess` du cours. Copiez ensuite dans ce dossier un fichier `test.php` contenant `<?php echo 'exécuté';`, et ouvrez son adresse : la réponse doit être 403. Supprimez `test.php`.

---

## Partie D : La protection CSRF

### Niveau 1

#### Exercice D.1 : L'attaque

1. Créez le dossier `7-bonus/piege/`, et dans ce dossier une page `index.html` qui contient le formulaire piégé du cours. Il vise `admin/supprimer-note.php` de votre site, avec `note_id` égal à `104` (la dernière note de la base d'origine, une note d'Ibrahima N'Diaye). Utilisez l'adresse complète du site dans l'attribut `action`.
2. Connectez-vous au site avec un compte enseignant, puis ouvrez, **dans le même navigateur**, `http://localhost/php-cours/7-bonus/piege/`.
3. Vérifiez sur la fiche d'Ibrahima N'Diaye que la note a disparu.

#### Exercice D.2 : Le jeton

1. Ajoutez les fonctions `jetonCsrf()`, `champCsrf()` et `verifierCsrf()` du cours dans `fonctions.php`.
2. Dans `init.php`, vérifiez le jeton pour **toutes** les requêtes `POST`.
3. Ajoutez `champCsrf()` dans **tous** les formulaires `POST` du site. Pour n'en oublier aucun, cherchez `method="post"` dans tous les fichiers (`Ctrl + Maj + F` dans VS Code).
4. Vérifiez que tout le site fonctionne comme avant, puis rejouez l'attaque de l'exercice D.1 avec une autre note (`103`, par exemple) : la requête doit être refusée avec le code 403, et la note doit être toujours là.

### Niveau 2

#### Exercice D.3 : Les options du cookie de session

1. Démarrez la session avec les options `cookie_httponly` et `cookie_samesite` du cours. Vérifiez dans les outils de développement que le cookie `PHPSESSID` porte bien les deux attributs.
2. Dans la console des outils de développement, tapez `document.cookie` : le cookie de session n'apparaît pas.
3. Pour observer l'effet de `SameSite` seul, mettez **temporairement** en commentaire la vérification du jeton dans `init.php`. Connectez-vous à `http://localhost/…`, puis ouvrez la page piégée par l'adresse `http://127.0.0.1/php-cours/7-bonus/piege/`. Pour le navigateur, `localhost` et `127.0.0.1` sont deux sites différents : le cookie n'est pas envoyé, et la requête arrive comme celle d'un visiteur non connecté. Remettez ensuite la vérification du jeton.

### Niveau 3

#### Exercice D.4 : Un jeton qui se renouvelle

1. Le jeton est renouvelé à chaque connexion et à chaque déconnexion : un jeton obtenu avant la connexion ne doit plus être accepté après.
2. Le jeton expire au bout de 2 heures : `jetonCsrf()` en génère un nouveau quand le précédent est trop ancien. Rangez pour cela l'heure de création du jeton dans la session.
3. Un jeton refusé n'affiche plus un simple texte, mais une page dans le gabarit du site, avec le code 403, un message qui explique que le formulaire a expiré, et un lien vers l'accueil.

Pour tester l'expiration sans attendre 2 heures, réduisez temporairement la durée à 30 secondes.
