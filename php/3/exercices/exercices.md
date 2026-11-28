# Partie III : Exercices

Les fichiers de cette partie se placent dans le dossier `C:\wamp64\www\php-cours\3-formulaires\`, avec un sous-dossier par partie d'exercices : `A`, `B` et `C`.

## Les données communes

Les parties A et B utilisent les mêmes données, extraites de la base `scholar`. Créez le fichier `3-formulaires\commun\donnees.php` et copiez-y ce code :

```php
<?php
$eleves = [
    ['student_id' => 1, 'first_name' => 'Alice', 'last_name' => 'Dupont', 'birth_date' => '2004-11-04', 'email' => 'alice.dupont@mail.com', 'phone_number' => '0601020304', 'city' => 'Paris', 'average_grade' => 14.83],
    ['student_id' => 2, 'first_name' => 'Bob', 'last_name' => 'Martin', 'birth_date' => '2003-01-24', 'email' => 'bob.martin@mail.com', 'phone_number' => '0602030405', 'city' => 'Toulouse', 'average_grade' => 12.35],
    ['student_id' => 3, 'first_name' => 'Claire', 'last_name' => 'Lemoine', 'birth_date' => '2002-05-08', 'email' => 'claire.lemoine@mail.com', 'phone_number' => '0603040506', 'city' => 'Lyon', 'average_grade' => 17.10],
    ['student_id' => 4, 'first_name' => 'David', 'last_name' => 'Berger', 'birth_date' => '2001-04-05', 'email' => 'david.berger@mail.com', 'phone_number' => '0604050607', 'city' => 'Rennes', 'average_grade' => 9.75],
    ['student_id' => 13, 'first_name' => 'Noah', 'last_name' => 'Brunet', 'birth_date' => '2003-09-07', 'email' => 'noah.brunet@mail.com', 'phone_number' => '0603344556', 'city' => 'Paris', 'average_grade' => 18.40],
    ['student_id' => 15, 'first_name' => 'Paul', 'last_name' => 'Lemoine', 'birth_date' => '1997-12-18', 'email' => null, 'phone_number' => '0605566778', 'city' => 'Lyon', 'average_grade' => 14.67],
    ['student_id' => 17, 'first_name' => 'Rachelle', 'last_name' => 'Petit', 'birth_date' => '2007-08-19', 'email' => 'rachelle.petit@mail.com', 'phone_number' => '0607788990', 'city' => 'Paris', 'average_grade' => 13.25],
    ['student_id' => 19, 'first_name' => 'Théo', 'last_name' => 'Lefevre', 'birth_date' => '2005-01-25', 'email' => 'theo.lefevre@mail.com', 'phone_number' => '0609900112', 'city' => 'Toulouse', 'average_grade' => 10.67],
    ['student_id' => 37, 'first_name' => 'Sébastien', 'last_name' => 'Vidal', 'birth_date' => '1999-02-02', 'email' => 'sebastien.vidal@mail.com', 'phone_number' => '0612345695', 'city' => 'Lyon', 'average_grade' => null],
    ['student_id' => 41, 'first_name' => 'Ibrahima', 'last_name' => "N'Diaye", 'birth_date' => '2002-02-13', 'email' => 'ibrahima.ndiaye@mail.com', 'phone_number' => '0612345699', 'city' => 'Paris', 'average_grade' => 13.75],
];

$departements = [
    ['department_id' => 1, 'department_name' => 'Informatique'],
    ['department_id' => 2, 'department_name' => 'Mathématiques'],
    ['department_id' => 3, 'department_name' => 'Biologie'],
    ['department_id' => 4, 'department_name' => 'Chimie'],
    ['department_id' => 5, 'department_name' => 'Physique'],
];

$matieres = [
    ['subject_id' => 1, 'subject_name' => 'Programmation', 'department_id' => 1],
    ['subject_id' => 2, 'subject_name' => 'Réseaux', 'department_id' => 1],
    ['subject_id' => 3, 'subject_name' => 'Algèbre', 'department_id' => 2],
    ['subject_id' => 4, 'subject_name' => 'Calcul différentiel', 'department_id' => 2],
    ['subject_id' => 5, 'subject_name' => 'Biologie Cellulaire', 'department_id' => 3],
    ['subject_id' => 6, 'subject_name' => 'Génétique', 'department_id' => 3],
    ['subject_id' => 7, 'subject_name' => 'Chimie Organique', 'department_id' => 4],
    ['subject_id' => 8, 'subject_name' => 'Chimie Physique', 'department_id' => 4],
];
```

Dans une page du dossier `A` ou `B`, on l'inclut avec :

```php
require_once __DIR__ . '/../commun/donnees.php';
```

---

## Partie A : `GET`, `POST` et paramètres d'URL

### Niveau 1

#### Exercice A.1 : Des liens avec paramètres

1. Créez la page `bonjour.php`. Elle lit deux paramètres d'URL, `prenom` et `ville`, et affiche `Bonjour Alice, de Lyon !`. Sans prénom, elle affiche `Bonjour inconnu` ; sans ville, elle n'affiche pas la partie `, de …`.
2. Testez-la en tapant directement les adresses dans le navigateur, avec deux paramètres, un seul, puis aucun.
3. Créez la page `liens.php`, qui affiche quatre liens vers `bonjour.php` :
   - Alice, de Lyon ;
   - Noah, sans ville ;
   - Ibrahima, de Saint-Étienne ;
   - Claire, de « Paris & sa banlieue ».

   Les valeurs des deux derniers liens doivent arriver intactes dans `bonjour.php`.

#### Exercice A.2 : Choisir une ville

Créez la page `ville.php`, qui contient un formulaire en `GET` avec :

- une liste déroulante `ville` qui propose Paris, Lyon, Toulouse et Rennes ;
- un bouton `Valider`.

Le formulaire s'envoie à la page elle-même. Après l'envoi, la page affiche `Vous avez choisi : Lyon`, et la ville choisie reste sélectionnée dans la liste (attribut `selected`). Affichez aussi le contenu de `$_GET` avec `var_dump()`, et observez l'adresse dans la barre du navigateur.

### Niveau 2

#### Exercice A.3 : Recherche d'élèves

Créez la page `recherche.php`. Elle affiche un formulaire en `GET` avec :

- un champ texte `q` : un morceau du prénom ou du nom ;
- une liste déroulante `ville`, dont la première option, `Toutes les villes`, a une valeur vide.

Sous le formulaire, la page affiche le tableau des élèves qui correspondent à la recherche :

- si `q` est rempli, seuls les élèves dont le prénom **ou** le nom contient ce texte sont affichés, sans tenir compte des majuscules (`lemoine`, `LEM` et `Lem` trouvent Claire et Paul Lemoine) ;
- si une ville est choisie, seuls les élèves de cette ville sont affichés ;
- les deux critères se combinent ;
- sans aucun critère, tous les élèves sont affichés.

Affichez le nombre de résultats, ou `Aucun élève ne correspond à votre recherche.`. Après l'envoi, les champs gardent les valeurs saisies. Vérifiez qu'en copiant l'adresse d'une recherche dans un nouvel onglet, vous obtenez le même résultat.

#### Exercice A.4 : La fiche d'un élève

1. Créez la page `eleves.php`, qui affiche la liste des élèves. Chaque nom est un lien vers `eleve.php?id=…`, avec l'identifiant de l'élève.
2. Créez la page `eleve.php`, qui affiche toutes les informations de l'élève demandé : nom, date de naissance, ville, email (ou `non renseigné`), téléphone, moyenne (ou `aucune note`).
3. Si le paramètre `id` est absent, ou s'il ne correspond à aucun élève, la page affiche `Élève introuvable.` et un lien vers la liste.
4. Ajoutez sur la fiche un lien `Voir les élèves de Lyon` (avec la ville de l'élève) vers `recherche.php` de l'exercice A.3, qui affiche directement le résultat de cette recherche.

### Niveau 3

#### Exercice A.5 : Inscription à un département

Créez la page `inscription.php`, avec un formulaire en `POST` :

- une liste déroulante `student_id` des élèves (le texte affiché est le prénom et le nom, la valeur est l'identifiant) ;
- un bouton radio par département, nommés `department_id` ;
- une case à cocher par matière, nommées `matieres[]`, avec l'identifiant de la matière en valeur ;
- une case à cocher `reglement` : `J'accepte le règlement intérieur`.

Au premier affichage, la page affiche seulement le formulaire. Après l'envoi, elle affiche aussi un récapitulatif, avec les **noms** (et non les identifiants) :

```
Élève : Claire Lemoine
Département : Mathématiques
Matières choisies : Algèbre, Calcul différentiel
Règlement accepté : oui
```

Si aucun département ou aucune matière n'est choisi, le récapitulatif affiche `aucun` ou `aucune`. Pour détecter l'envoi, testez `$_SERVER['REQUEST_METHOD']`. Pour retrouver un nom à partir d'un identifiant, écrivez des fonctions.

#### Exercice A.6 : Calculer une moyenne

Créez la page `calcul-moyenne.php`, avec un formulaire en `POST` qui contient cinq champs texte nommés `notes[]`. L'utilisateur en remplit autant qu'il veut.

Après l'envoi, la page affiche la liste des notes prises en compte et leur moyenne arrondie à deux décimales. Les champs laissés vides sont ignorés, et une note saisie avec une virgule (`14,5`) est acceptée. Les valeurs saisies restent affichées dans les champs.

---

## Partie B : Valider les données, sécuriser l'affichage, rediriger

Créez dans le dossier `commun` un fichier `fonctions.php` qui contient la fonction `e()` du cours. Toutes les pages de la partie B l'incluent, et l'utilisent pour afficher chaque valeur qui vient du visiteur.

### Niveau 1

#### Exercice B.1 : Une faille XSS

1. Créez la page `message.php` avec un formulaire en `GET` qui contient un champ `pseudo`. Après l'envoi, la page affiche `Bienvenue, …` avec le pseudo saisi, **sans** `htmlspecialchars()`, et le champ garde la valeur saisie.
2. Envoyez successivement ces pseudos, et regardez à chaque fois la page et son code source (`Ctrl + U`) :
   - `<b>Alice</b>`
   - `<h1 style="color:red">Alice</h1>`
   - `<script>alert('Piégé !')</script>`
   - `Alice" style="background:red`
   - `N'Diaye`
3. Corrigez la page avec la fonction `e()`, puis renvoyez les mêmes pseudos.

#### Exercice B.2 : Une redirection

1. Créez la page `ancienne-page.php` qui redirige immédiatement vers `nouvelle-page.php`. Créez aussi `nouvelle-page.php`, qui affiche `Vous avez été redirigé.`. Ouvrez `ancienne-page.php` et observez l'adresse dans la barre du navigateur. Dans les outils de développement (`F12`), onglet **Réseau**, retrouvez les deux requêtes et leur code de réponse.
2. Ajoutez une ligne `<p>Redirection en cours…</p>` en HTML **avant** le bloc PHP de `ancienne-page.php`. Regardez dans `phpinfo()` la valeur de `output_buffering`. Si elle n'est pas à `0`, passez-la à `Off` dans `php.ini` le temps de l'exercice, redémarrez les services, et rechargez `ancienne-page.php`. Lisez le message d'erreur, puis remettez la page dans un état correct et `output_buffering` à sa valeur d'origine.
3. Supprimez le `exit` qui suit le `header()`, et ajoutez après lui une ligne qui écrit dans un fichier : `file_put_contents(__DIR__ . '/trace.txt', date('H:i:s') . "\n", FILE_APPEND);`. Rechargez `ancienne-page.php` plusieurs fois, et regardez le contenu de `trace.txt`. Remettez le `exit`, supprimez `trace.txt`, rechargez, et regardez de nouveau.

### Niveau 2

#### Exercice B.3 : Formulaire de contact

Créez la page `contact.php`, avec un formulaire en `POST` :

| Champ | Règles |
|---|---|
| `nom` | Obligatoire, entre 2 et 50 caractères |
| `email` | Obligatoire, adresse email valide |
| `sujet` | Obligatoire, l'une des valeurs `information`, `inscription`, `reclamation` (liste déroulante) |
| `message` | Obligatoire, entre 10 et 1000 caractères (`<textarea>`) |

- Chaque erreur s'affiche sous le champ concerné, et les valeurs saisies sont conservées.
- Si tout est correct, la page redirige vers `merci.php?nom=…`, qui affiche `Merci Alice, votre message a bien été envoyé.`. Un `F5` sur cette page ne doit pas renvoyer le formulaire.
- Pour tester la validation PHP, ajoutez l'attribut `novalidate` à la balise `<form>` : le navigateur ne bloque plus l'envoi, et seules vos vérifications PHP s'appliquent.

#### Exercice B.4 : Ajouter une note

Créez la page `ajouter-note.php`, avec un formulaire en `POST` :

| Champ | Type | Règles |
|---|---|---|
| `student_id` | Liste déroulante des élèves | Obligatoire, identifiant d'un élève qui existe |
| `subject_id` | Liste déroulante des matières | Obligatoire, identifiant d'une matière qui existe |
| `grade` | Champ texte | Obligatoire, nombre entre 0 et 20, virgule ou point acceptés |
| `note_date` | Champ date | Obligatoire, date valide, pas dans le futur |

- Les erreurs s'affichent sous chaque champ, et les valeurs saisies sont conservées, y compris l'élève et la matière choisis dans les listes.
- Si tout est correct, la page redirige vers `ajouter-note.php?succes=1`, qui affiche `La note a bien été enregistrée.` au-dessus d'un formulaire vide. Les données ne sont pas encore enregistrées : ce sera dans le dossier 4.

### Niveau 3

#### Exercice B.5 : Création de compte

Créez la page `creer-compte.php`, avec un formulaire en `POST` :

| Champ | Règles |
|---|---|
| `email` | Obligatoire, valide, et qui n'est pas déjà l'email d'un élève de `$eleves` (`Cette adresse est déjà utilisée.`) |
| `mot_de_passe` | Au moins 8 caractères, dont au moins une majuscule, une minuscule et un chiffre |
| `confirmation` | Identique au mot de passe |
| `birth_date` | Date valide ; la personne doit avoir au moins 15 ans |

- Le mot de passe et sa confirmation ne sont **jamais** réaffichés dans les champs après une erreur.
- Pour vérifier la présence d'une majuscule, d'une minuscule ou d'un chiffre, utilisez `preg_match()`, qui teste un motif dans une chaîne : `preg_match('/[A-Z]/', $motDePasse)` renvoie `1` si la chaîne contient au moins une lettre majuscule, `0` sinon. Les motifs `/[a-z]/` et `/[0-9]/` fonctionnent de la même façon.
- Pour l'âge, réutilisez votre fonction `calculerAge()`.
- Si tout est correct, la page redirige vers `compte-cree.php`, qui affiche `Votre compte a été créé.`.

#### Exercice B.6 : Résister aux données piégées

Reprenez la page `ajouter-note.php` de l'exercice B.4. Ajoutez `novalidate` au formulaire, puis envoyez-lui chacune des données suivantes. Pour modifier la valeur d'une option de liste déroulante, utilisez l'inspecteur des outils de développement (clic droit sur la liste, **Inspecter**, puis double-clic sur l'attribut `value` d'une option).

| Test | Résultat attendu |
|---|---|
| Note `abc` | Erreur sur la note |
| Note `-3` | Erreur sur la note |
| Note `20,5` | Erreur sur la note |
| Note `14,5` | Acceptée |
| Note vide | Erreur sur la note |
| Élève dont la valeur a été remplacée par `999` | Erreur sur l'élève |
| Matière dont la valeur a été remplacée par `abc` | Erreur sur la matière |
| Date `2026-02-30` (modifiez le type du champ en `text`) | Erreur sur la date |
| Date du lendemain | Erreur sur la date |
| Date `<b>hier</b>` (champ en `text`) | Erreur sur la date, et le texte réaffiché sans être interprété |

Corrigez votre page jusqu'à ce que tous les tests donnent le résultat attendu. Aucun test ne doit produire de message `Warning` ou `Deprecated` de PHP.

---

## Partie C : Organiser un site en plusieurs pages

Les exercices de cette partie construisent un seul site, dans le dossier `3-formulaires\C\site\`. La constante `BASE_URL` vaut donc `/php-cours/3-formulaires/C/site/`.

### Niveau 1

#### Exercice C.1 : Le squelette du site

Créez l'arborescence suivante :

```
site/
├── index.php
├── eleves.php
├── eleve.php
├── matieres.php
├── includes/
│   ├── config.php
│   ├── fonctions.php
│   ├── donnees.php
│   ├── header.php
│   └── footer.php
└── css/
    └── style.css
```

- `config.php` définit `NOM_SITE` et `BASE_URL`.
- `fonctions.php` contient `e()`, `rediriger()` et `trouverEleve()`.
- `donnees.php` est une copie de `commun/donnees.php`.
- `header.php` et `footer.php` suivent le modèle du cours. Le menu contient : Accueil, Élèves, Matières. Le lien de la page en cours a la classe `actif`, mise en évidence en CSS.
- `index.php` affiche un titre de bienvenue et le nombre d'élèves, de départements et de matières.
- `eleves.php` affiche la liste des élèves, avec un lien vers la fiche de chacun.
- `eleve.php` affiche la fiche de l'élève demandé, comme en A.4.
- `matieres.php` affiche les matières **regroupées par département** : un titre `<h2>` par département, suivi de la liste de ses matières. Un département sans matière affiche `Aucune matière pour le moment.`.

Toutes les pages respectent la structure du cours : la logique en haut, l'affichage en bas.

### Niveau 2

#### Exercice C.2 : Une page d'administration

1. Copiez la page `ajouter-note.php` de l'exercice B.4 dans un dossier `site/admin/`, et adaptez-la au site : inclusions avec `__DIR__`, en-tête et pied de page communs, redirection avec `rediriger()`.
2. Ajoutez au menu un lien `Ajouter une note`, qui pointe vers cette page.
3. Vérifiez que la feuille de style, tous les liens du menu et la redirection fonctionnent depuis la page `admin/ajouter-note.php`, comme depuis les autres pages.

#### Exercice C.3 : Recherche et fiche reliées

1. Ajoutez au site la page `recherche.php` de l'exercice A.3, avec son entrée dans le menu.
2. Dans `eleve.php`, un identifiant invalide ou inconnu affiche une page `Élève introuvable` dans le gabarit du site, avec le code HTTP 404. Vérifiez le code dans l'onglet **Réseau** des outils de développement.
3. Sur la fiche d'un élève, le lien `Voir les élèves de …` mène à la page de recherche avec la bonne ville déjà sélectionnée.
4. Dans le tableau de résultats de la recherche, chaque nom est un lien vers la fiche de l'élève.

### Niveau 3

#### Exercice C.4 : Une page 404 réutilisable

Ajoutez dans `fonctions.php` une fonction `pageIntrouvable(string $message): void` qui envoie le code 404, affiche le gabarit du site avec le message reçu et un lien vers l'accueil, puis arrête le script. Pour que la fonction puisse afficher l'en-tête, elle doit définir elle-même `$titre` et `$pageActive` avant le `require`.

Utilisez-la dans `eleve.php`, puis créez une page `matiere.php?id=…` qui affiche une matière, son département et la liste des autres matières du même département, et qui utilise aussi `pageIntrouvable()`. Dans `matieres.php`, chaque matière devient un lien vers sa page.

#### Exercice C.5 : La pagination

Dans `eleves.php`, affichez les élèves par pages de 3, avec le paramètre `page` : `eleves.php?page=2`.

- Sans paramètre, ou avec une valeur qui n'est pas un entier positif, la page 1 est affichée.
- Un numéro de page trop grand affiche `pageIntrouvable()`.
- Sous le tableau : un lien `Précédent` (sauf sur la page 1), les numéros de toutes les pages (celui de la page en cours n'est pas un lien), un lien `Suivant` (sauf sur la dernière page).
- La fonction `array_slice($tableau, $debut, $longueur)` renvoie une partie d'un tableau.

#### Exercice C.6 : Trier la liste

Dans `eleves.php`, chaque titre de colonne (Prénom, Nom, Ville, Moyenne) devient un lien qui trie la liste par cette colonne, par exemple `eleves.php?tri=city&ordre=asc`. Cliquer une seconde fois sur la colonne déjà triée inverse l'ordre.

- Le paramètre `tri` n'accepte que les quatre colonnes affichées, et `ordre` que `asc` ou `desc`. Toute autre valeur est remplacée par un tri par nom, croissant.
- Pour trier un tableau de tableaux selon une colonne, utilisez cette ligne, où `$colonne` contient le nom de la colonne :

  ```php
  usort($eleves, fn($a, $b) => $a[$colonne] <=> $b[$colonne]);
  ```

  Pour l'ordre décroissant, `array_reverse()` renvoie le tableau inversé.
- La pagination de l'exercice C.5 continue de fonctionner : les liens de pages conservent le tri, et les liens de tri ramènent à la page 1.
