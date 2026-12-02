# Partie II : Exercices

Les fichiers de cette partie se placent dans le dossier `C:\wamp64\www\php-cours\2-bases\`. Créez un sous-dossier par partie d'exercices : `A`, `B`, `C`, `D` et `E`. Chaque fichier s'ouvre avec une adresse du type `http://localhost/php-cours/2-bases/A/fiche.php`.

Les données utilisées viennent de la base `scholar`. Dans cette partie, elles sont écrites directement dans le code. En partie IV, elles seront lues dans la base.

---

## Partie A : Variables, types, opérateurs et chaînes

### Niveau 1

#### Exercice A.1 : Fiche d'un élève

Créez le fichier `fiche.php`. Déclarez cinq variables pour l'élève n° 13 de la base `scholar` :

| Variable | Valeur |
|---|---|
| `$prenom` | `Noah` |
| `$nom` | `Brunet` |
| `$dateNaissance` | `2003-09-07` |
| `$ville` | `Paris` |
| `$moyenne` | `18.40` |

Affichez la phrase suivante deux fois, dans deux paragraphes : la première avec la **concaténation**, la seconde avec l'**interpolation**.

```
Noah Brunet, né le 2003-09-07, habite à Paris. Sa moyenne est de 18.4.
```

#### Exercice A.2 : Les types

Créez le fichier `types.php`. Reprenez les cinq variables de l'exercice A.1 et ajoutez :

- `$telephone`, qui vaut `null` ;
- `$inscrit`, qui vaut `true` ;
- `$nombreNotes`, qui vaut `5`.

Affichez chacune des huit variables avec `var_dump()`, une par ligne, à l'intérieur d'une balise `<pre>`.

### Niveau 2

#### Exercice A.3 : Calcul de moyenne

Créez le fichier `moyenne.php`. Noah a obtenu cinq notes : `16`, `18.5`, `20`, `18` et `19.5`. Rangez-les dans cinq variables, puis affichez :

```
Somme des notes : 92
Moyenne : 18.4
Moyenne affichée : 18,40 / 20
Il manque 1.6 point pour atteindre 20 de moyenne.
```

Toutes les valeurs sont calculées. La troisième ligne utilise `number_format()`.

#### Exercice A.4 : Mise en forme d'un nom

Créez le fichier `nom.php`. Les données ont été saisies sans soin :

```php
$prenom = '  noah ';
$nom = 'BRUNet';
```

Sans modifier ces deux lignes, affichez :

```
Nom complet : Noah BRUNET
Initiales : N. B.
Email : noah.brunet@mail.com
Longueur du nom complet : 11 caractères
```

L'email est construit à partir du prénom et du nom, en minuscules.

### Niveau 3

#### Exercice A.5 : Âge approximatif

Créez le fichier `age.php`. À partir de `$dateNaissance = '2003-09-07';` :

1. extrayez l'année de naissance avec `substr()`, et convertissez-la en un entier ;
2. calculez l'âge approximatif de l'élève : année en cours moins année de naissance ;
3. affichez `Noah aura 23 ans dans l'année.`, avec l'âge calculé ;
4. extrayez de la même façon le mois et le jour, et affichez la date au format `07/09/2003`.

#### Exercice A.6 : Une note saisie à la française

Créez le fichier `saisie.php`. Une note a été saisie dans un formulaire, avec une virgule :

```php
$saisie = '14,5';
```

1. Affichez `$saisie` avec `var_dump()`.
2. Convertissez directement `$saisie` en `float` et affichez le résultat avec `var_dump()`.
3. Obtenez la bonne valeur `14.5` (type `float`), affichez-la avec `var_dump()`.
4. Affichez la note ramenée sur 10, puis sur 100 : `Sur 10 : 7.25 · Sur 100 : 72.5`.

---

## Partie B : Les structures conditionnelles

### Niveau 1

#### Exercice B.1 : Situation d'un élève

Créez le fichier `situation.php`. À partir d'une variable `$moyenne`, affichez la situation de l'élève :

| Moyenne | Situation |
|---|---|
| 16 ou plus | Excellent |
| De 12 à moins de 16 | Satisfaisant |
| De 10 à moins de 12 | Fragile |
| Moins de 10 | En difficulté |
| `null` | Pas encore de note |

Testez votre code avec les moyennes de Claire Lemoine (`17.10`), Bob Martin (`12.35`), Théo Lefevre (`10.67`), David Berger (`9.75`) et Sébastien Vidal (`null`).

#### Exercice B.2 : Majeur ou mineur

Créez le fichier `majeur.php`. À partir de `$anneeNaissance`, calculez l'âge approximatif de l'élève, puis affichez `Majeur` ou `Mineur` avec l'**opérateur ternaire**. Testez avec `2007` (Rachelle Petit), `2008` et `1994`.

### Niveau 2

#### Exercice B.3 : Nom d'un département

Créez le fichier `departement.php`. Dans la base `scholar`, les départements sont numérotés :

| `department_id` | `department_name` |
|---|---|
| 1 | Informatique |
| 2 | Mathématiques |
| 3 | Biologie |
| 4 | Chimie |
| 5 | Physique |

À partir d'une variable `$departmentId`, affichez le nom du département avec `match`. Un numéro inconnu affiche `Département inconnu`. Testez avec `1`, `5` et `9`, puis avec la chaîne `'2'`.

#### Exercice B.4 : Coordonnées

Créez le fichier `contact.php`. Pour un élève, on connaît :

```php
$prenom = 'Léo';
$email = null;
$telephone = '0601121314';
```

Affichez, en utilisant `??` :

```
Email : non renseigné
Téléphone : 0601121314
```

Ajoutez ensuite une dernière ligne qui dépend des deux valeurs :

- `Coordonnées complètes` si l'email et le téléphone sont renseignés ;
- `Aucune coordonnée` si aucun des deux ne l'est ;
- `Coordonnées partielles` sinon.

Testez les quatre combinaisons possibles.

### Niveau 3

#### Exercice B.5 : Carte d'élève

Créez le fichier `carte.php`, une page HTML complète avec un peu de CSS dans une balise `<style>`. À partir des variables `$prenom`, `$nom`, `$ville`, `$email` et `$moyenne`, la page affiche une carte :

- le prénom et le nom en titre, la ville en dessous ;
- l'email sous forme de lien `mailto:`, ou le texte `Email non renseigné` en gris s'il vaut `null` ;
- la moyenne, ou le texte `Aucune note pour le moment` si elle vaut `null` ;
- une bordure verte si la moyenne est d'au moins 12, orange si elle est d'au moins 10, rouge en dessous de 10, grise sans moyenne.

Utilisez la **syntaxe alternative** (`if: … endif;`) dans le HTML. Testez avec Claire Lemoine (`claire.lemoine@mail.com`, `17.10`), Paul Lemoine (`null`, `14.67`), David Berger (`david.berger@mail.com`, `9.75`) et Sébastien Vidal (`sebastien.vidal@mail.com`, `null`).

#### Exercice B.6 : Année bissextile

Créez le fichier `bissextile.php`. Une année est bissextile si elle est divisible par 4 mais pas par 100, ou si elle est divisible par 400. À partir de `$annee`, affichez `2024 est bissextile.` ou `2026 n'est pas bissextile.`, avec **une seule condition** `if`. Testez avec `2024`, `2026`, `1900` et `2000`.

---

## Partie C : Les boucles

### Niveau 1

#### Exercice C.1 : Compter

Créez le fichier `compter.php` qui affiche, dans trois paragraphes :

1. les nombres de 1 à 20, séparés par des espaces, avec une boucle `for` ;
2. les multiples de 3 compris entre 1 et 50, avec une boucle `for` ;
3. un compte à rebours de 10 à 0, puis `Partez !`, avec une boucle `while`.

#### Exercice C.2 : Table de multiplication

Créez le fichier `table.php`. À partir d'une variable `$nombre`, affichez sa table de multiplication de 1 à 10 dans une liste `<ul>` : `8 × 1 = 8`, `8 × 2 = 16`…

### Niveau 2

#### Exercice C.3 : Choisir une note

Créez le fichier `select-note.php`. Affichez un formulaire avec une liste déroulante `<select>` qui propose toutes les notes de 0 à 20, par pas de 0,5. Chaque `<option>` a pour valeur la note avec un point (`12.5`), et pour texte la note avec une virgule et une décimale (`12,5`). Utilisez la syntaxe alternative `for: … endfor;`.

#### Exercice C.4 : Table de Pythagore

Créez le fichier `pythagore.php`. Affichez dans un tableau HTML les tables de multiplication de 1 à 10 :

- la première ligne et la première colonne contiennent les nombres de 1 à 10, dans des cellules `<th>` ;
- chaque autre cellule contient le produit de son numéro de ligne et de son numéro de colonne ;
- les cellules où le numéro de ligne est égal au numéro de colonne (les carrés) ont un fond coloré.

### Niveau 3

#### Exercice C.5 : Remonter sa moyenne

Créez le fichier `remonter.php`. David Berger a deux notes : `10.5` et `9`. Combien de notes de 15 doit-il obtenir pour que sa moyenne atteigne au moins 12 ? Utilisez une boucle `while`, et affichez la moyenne après chaque nouvelle note :

```
Moyenne de départ : 9.75
Après 1 note(s) de 15 : 11.5
Après 2 note(s) de 15 : 12.38
Il faut 2 notes de 15 pour atteindre 12 de moyenne.
```

Rendez le programme paramétrable : la note visée (`12`) et la note obtenue à chaque fois (`15`) sont dans des variables. Vérifiez qu'il fonctionne avec une note visée de `14`. Avec une note obtenue de `11`, la moyenne ne peut jamais atteindre 12 : protégez la boucle pour qu'elle s'arrête après 50 notes au maximum, avec le message `Objectif impossible à atteindre en 50 notes.`

#### Exercice C.6 : Double six

Créez le fichier `double-six.php`. Lancez deux dés (`random_int(1, 6)`) jusqu'à obtenir un double six. Affichez le nombre de lancers nécessaires. Répétez ensuite l'expérience 100 fois avec une boucle `for`, et affichez le nombre moyen, le plus petit et le plus grand nombre de lancers obtenus.

---

## Partie D : Les tableaux

### Niveau 1

#### Exercice D.1 : Les villes

Créez le fichier `villes.php`. À partir du tableau `$villes = ['Paris', 'Toulouse', 'Lyon', 'Rennes'];` :

1. affichez les villes dans une liste `<ul>` avec `foreach` ;
2. affichez le nombre de villes ;
3. ajoutez `Marseille`, triez le tableau par ordre alphabétique et affichez de nouveau la liste ;
4. affichez la phrase `Villes : Lyon, Marseille, Paris, Rennes, Toulouse.` avec `implode()`.

#### Exercice D.2 : Fiche d'un élève

Créez le fichier `fiche-eleve.php`. Rangez dans un tableau associatif `$eleve` la ligne de l'élève n° 3 de la table `student` :

| Colonne | Valeur |
|---|---|
| `student_id` | `3` |
| `first_name` | `Claire` |
| `last_name` | `Lemoine` |
| `birth_date` | `2002-05-08` |
| `average_grade` | `17.10` |
| `email` | `claire.lemoine@mail.com` |
| `phone_number` | `0603040506` |
| `city` | `Lyon` |

1. Affichez le tableau avec `print_r()` dans une balise `<pre>`.
2. Affichez la phrase `Claire Lemoine habite à Lyon.` avec l'interpolation.
3. Affichez toutes les colonnes dans une liste de définitions `<dl>` (`<dt>` pour la clé, `<dd>` pour la valeur) avec `foreach`.

### Niveau 2

#### Exercice D.3 : Les notes de Claire

Créez le fichier `notes-claire.php`. Les notes de Claire sont : `16`, `16`, `18`, `18` et `17.5`. Rangez-les dans un tableau, puis affichez :

- la liste des notes ;
- le nombre de notes, la moyenne (avec `array_sum()` et `count()`), la meilleure et la moins bonne note ;
- le nombre de notes supérieures ou égales à 17, calculé avec une boucle `foreach` et un compteur.

#### Exercice D.4 : Liste des élèves

Créez le fichier `eleves.php` et copiez-y ce tableau, extrait de la table `student` :

```php
$eleves = [
    ['student_id' => 1, 'first_name' => 'Alice', 'last_name' => 'Dupont', 'birth_date' => '2004-11-04', 'city' => 'Paris', 'average_grade' => 14.83],
    ['student_id' => 2, 'first_name' => 'Bob', 'last_name' => 'Martin', 'birth_date' => '2003-01-24', 'city' => 'Toulouse', 'average_grade' => 12.35],
    ['student_id' => 3, 'first_name' => 'Claire', 'last_name' => 'Lemoine', 'birth_date' => '2002-05-08', 'city' => 'Lyon', 'average_grade' => 17.10],
    ['student_id' => 4, 'first_name' => 'David', 'last_name' => 'Berger', 'birth_date' => '2001-04-05', 'city' => 'Rennes', 'average_grade' => 9.75],
    ['student_id' => 13, 'first_name' => 'Noah', 'last_name' => 'Brunet', 'birth_date' => '2003-09-07', 'city' => 'Paris', 'average_grade' => 18.40],
    ['student_id' => 15, 'first_name' => 'Paul', 'last_name' => 'Lemoine', 'birth_date' => '1997-12-18', 'city' => 'Lyon', 'average_grade' => 14.67],
    ['student_id' => 19, 'first_name' => 'Théo', 'last_name' => 'Lefevre', 'birth_date' => '2005-01-25', 'city' => 'Toulouse', 'average_grade' => 10.67],
    ['student_id' => 37, 'first_name' => 'Sébastien', 'last_name' => 'Vidal', 'birth_date' => '1999-02-02', 'city' => 'Lyon', 'average_grade' => null],
];
```

1. Affichez les élèves dans un tableau HTML avec les colonnes : N°, Prénom, Nom, Ville, Moyenne. Une moyenne `null` s'affiche `—`.
2. Sous le tableau, affichez le nombre d'élèves.
3. Calculez et affichez la moyenne de la classe, arrondie à 2 décimales, **sans compter** les élèves qui n'ont pas de moyenne.

### Niveau 3

#### Exercice D.5 : Recherches dans la liste

Dans le fichier `recherche.php`, reprenez le tableau `$eleves` de l'exercice D.4.

1. À partir d'une variable `$villeChoisie`, affichez seulement les élèves de cette ville, puis `3 élève(s) à Lyon.`. Une ville sans élève affiche `Aucun élève à Marseille.`
2. Affichez le nom de l'élève qui a la meilleure moyenne.
3. Comptez le nombre d'élèves par ville, dans un tableau associatif dont les clés sont les villes, et affichez-le :

```
Paris : 2
Toulouse : 2
Lyon : 3
Rennes : 1
```

#### Exercice D.6 : La date en français

Créez le fichier `date-fr.php`. Avec deux tableaux, l'un pour les noms des jours et l'autre pour les noms des mois, affichez la date du jour en français :

```
Nous sommes le mardi 17 novembre 2026.
```

Utilisez `date('N')` (1 pour lundi à 7 pour dimanche), `date('j')` (jour sans zéro initial) et `date('n')` (mois sans zéro initial). Le 1er du mois s'affiche `1er`.

#### Exercice D.7 : Moyennes par matière

Créez le fichier `matieres.php`. Voici les notes de Claire Lemoine avec leur matière :

```php
$notes = [
    ['subject_name' => 'Algèbre', 'grade' => 16.00, 'note_date' => '2024-11-12'],
    ['subject_name' => 'Calcul différentiel', 'grade' => 16.00, 'note_date' => '2025-02-24'],
    ['subject_name' => 'Algèbre', 'grade' => 18.00, 'note_date' => '2026-01-13'],
    ['subject_name' => 'Programmation', 'grade' => 18.00, 'note_date' => '2026-03-22'],
    ['subject_name' => 'Réseaux', 'grade' => 17.50, 'note_date' => '2026-05-30'],
];
```

1. Regroupez les notes par matière dans un tableau associatif : chaque clé est un nom de matière, et sa valeur le tableau des notes de cette matière.
2. Affichez un tableau HTML avec, pour chaque matière : son nom, le nombre de notes, la moyenne.
3. Triez ce tableau par ordre alphabétique des matières.

---

## Partie E : Les fonctions, `include` et `require`

### Niveau 1

#### Exercice E.1 : Premières fonctions

Créez le fichier `fonctions-test.php`. Écrivez et testez deux fonctions typées :

- `nomComplet(string $prenom, string $nom): string`, qui renvoie par exemple `Claire LEMOINE` ;
- `estAdmis(?float $moyenne): bool`, qui renvoie `true` si la moyenne est d'au moins 10, et `false` si elle est inférieure à 10 ou `null`.

Affichez le résultat de chaque fonction pour Claire Lemoine (`17.10`), David Berger (`9.75`) et Sébastien Vidal (`null`). Pour afficher un booléen, utilisez le ternaire : `estAdmis(…) ? 'oui' : 'non'`.

#### Exercice E.2 : Un en-tête et un pied de page communs

Créez le petit site suivant :

```
E/
├── includes/
│   ├── header.php
│   └── footer.php
├── index.php
├── eleves.php
└── notes.php
```

- `header.php` contient le début de la page HTML, un `<title>` qui utilise une variable `$titre`, et un menu avec un lien vers chacune des trois pages.
- `footer.php` contient un pied de page `© 2026 · École Scholar`, l'année étant calculée, et la fin de la page HTML.
- Chacune des trois pages définit son titre, inclut l'en-tête et le pied de page avec `require` et `__DIR__`, et affiche un titre `<h1>` différent.
- Ajoutez une feuille de style `style.css`, liée dans `header.php`, pour mettre en forme le menu.

Vérifiez que le titre de l'onglet change d'une page à l'autre, et qu'un lien ajouté dans `header.php` apparaît sur les trois pages.

### Niveau 2

#### Exercice E.3 : Un fichier de fonctions

Créez `includes/fonctions.php` avec les fonctions de l'exercice E.1, et ajoutez-y :

- `calculerMoyenne(array $notes): ?float`, qui renvoie la moyenne d'un tableau de notes, ou `null` si le tableau est vide ;
- `formaterNote(?float $note): string`, qui renvoie `17,10 / 20`, ou `—` pour `null` ;
- `situation(?float $moyenne): string`, qui renvoie la situation de l'exercice B.1, avec un `match`.

Dans `notes.php`, incluez ce fichier avec `require_once` et affichez les notes de Claire (exercice D.3), leur moyenne et la situation de Claire, en utilisant ces fonctions.

#### Exercice E.4 : La liste des élèves, en plusieurs fichiers

1. Déplacez le tableau `$eleves` de l'exercice D.4 dans un fichier `includes/donnees.php`.
2. Dans `eleves.php`, incluez `donnees.php` et `fonctions.php`, et affichez le tableau HTML des élèves avec les colonnes : Nom complet, Ville, Moyenne, Situation. Toutes les valeurs passent par vos fonctions.
3. Ajoutez dans `fonctions.php` une fonction `moyenneClasse(array $eleves): ?float` qui renvoie la moyenne de la classe sans compter les élèves sans moyenne, et affichez-la sous le tableau.

### Niveau 3

#### Exercice E.5 : L'âge exact

Ajoutez dans `fonctions.php` une fonction `calculerAge(string $dateNaissance): int` qui renvoie l'âge exact, au jour près, d'une personne née à la date donnée (format `AAAA-MM-JJ`). Un élève né le 2004-11-04 a 22 ans le 17/11/2026, mais un élève né le 2004-11-20 n'en a que 21.

Ajoutez une colonne Âge au tableau de `eleves.php`.

#### Exercice E.6 : Une fonction qui produit un tableau HTML

Ajoutez dans `fonctions.php` une fonction :

```php
function genererTableau(array $lignes, array $colonnes): string
```

- `$lignes` est un tableau de tableaux associatifs, comme `$eleves` ;
- `$colonnes` associe chaque clé à afficher à son titre de colonne, par exemple `['first_name' => 'Prénom', 'city' => 'Ville']` ;
- la fonction **renvoie** le code HTML complet du tableau (`<table>`, une ligne de titres, une ligne par élément), sans rien afficher elle-même. Une valeur `null` s'affiche `—`.

Utilisez-la dans `eleves.php` pour afficher une seconde version de la liste, avec seulement le prénom, le nom et la ville, puis dans `notes.php` pour afficher les notes de Claire par matière (tableau `$notes` de l'exercice D.7).