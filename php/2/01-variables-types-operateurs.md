# Variables, types, opérateurs et chaînes

Vous connaissez déjà les variables, les types et les opérateurs en JavaScript. Ce support présente leur écriture en PHP, en insistant sur ce qui **diffère** de JavaScript.

Tous les exemples s'exécutent dans un fichier `.php` ouvert par `http://localhost/…`.

## 1. Les variables

### 1.1. Créer une variable

En PHP, une variable commence **toujours** par le signe `$`. Il n'y a pas de mot-clé comme `let` ou `const` : la variable est créée au moment où on lui donne une valeur.

```php
<?php
$prenom = 'Alice';
$moyenne = 14.83;

echo $prenom;
```

On peut ensuite changer sa valeur, et même son type :

```php
$moyenne = 15.25;
$moyenne = 'non communiquée';
```

### 1.2. Règles de nommage

- Le nom commence par `$`, suivi d'une lettre ou d'un `_`, puis de lettres, chiffres ou `_`.
- PHP distingue les majuscules et les minuscules : `$prenom` et `$Prenom` sont deux variables différentes.
- Évitez les accents dans les noms de variables.
- Choisissez des noms qui disent ce que contient la variable : `$moyenneGenerale` plutôt que `$m`.

Dans ce cours, les variables s'écrivent en **camelCase** (`$dateNaissance`, `$nombreEleves`), comme en JavaScript.

### 1.3. Variable non définie

Utiliser une variable qui n'a jamais reçu de valeur provoque un avertissement :

```
Warning: Undefined variable $nom in … on line 4
```

C'est presque toujours une faute de frappe dans le nom de la variable.

## 2. Les types

| Type | Nom en PHP | Exemples |
|---|---|---|
| Entier | `int` | `42`, `-3`, `0` |
| Nombre à virgule | `float` | `14.83`, `-0.5` |
| Chaîne de caractères | `string` | `'Alice'`, `"Lyon"` |
| Booléen | `bool` | `true`, `false` |
| Absence de valeur | `null` | `null` |
| Tableau | `array` | Vu en II.D |

Les nombres à virgule s'écrivent avec un **point** : `14.83`, jamais `14,83`.

PHP n'a pas de type `undefined` comme JavaScript : l'absence de valeur s'écrit `null`. C'est aussi ce que vous obtiendrez pour une colonne `NULL` de la base de données, par exemple la moyenne d'un élève qui n'a pas encore de note.

### 2.1. `var_dump()` : voir le type et la valeur

`var_dump()` affiche le type et la valeur d'une variable. C'est l'outil de base pour comprendre ce que contient une variable quand un programme ne fait pas ce qu'on attend.

```php
<?php
$age = 21;
$moyenne = 14.83;
$ville = 'Paris';
$inscrit = true;
$telephone = null;

var_dump($age);        // int(21)
var_dump($moyenne);    // float(14.83)
var_dump($ville);      // string(5) "Paris"
var_dump($inscrit);    // bool(true)
var_dump($telephone);  // NULL
```

Pour une chaîne, le nombre entre parenthèses est sa longueur en octets (voir la partie 5.4 sur les accents).

## 3. Les constantes

Une constante est une valeur qui ne change pas pendant l'exécution. Elle s'écrit sans `$`, en majuscules par convention :

```php
<?php
const NOTE_MAX = 20;
const NOM_ECOLE = 'École Scholar';

echo NOTE_MAX;
```

Essayer de modifier une constante provoque une erreur.

## 4. Les opérateurs arithmétiques

| Opérateur | Rôle | Exemple | Résultat |
|---|---|---|---|
| `+` | Addition | `12 + 3` | `15` |
| `-` | Soustraction | `12 - 3` | `9` |
| `*` | Multiplication | `12 * 3` | `36` |
| `/` | Division | `10 / 4` | `2.5` |
| `%` | Reste de la division entière (modulo) | `10 % 4` | `2` |
| `**` | Puissance | `2 ** 3` | `8` |

La division `/` renvoie un `float` dès que le résultat n'est pas entier. Pour le quotient entier, utilisez la fonction `intdiv()` : `intdiv(10, 4)` vaut `2`.

### 4.1. Opérateurs d'affectation combinés

```php
<?php
$total = 0;
$total += 15;   // $total = $total + 15  → 15
$total -= 3;    // $total = $total - 3   → 12
$total *= 2;    // $total = $total * 2   → 24
$total /= 4;    // $total = $total / 4   → 6

$compteur = 0;
$compteur++;    // $compteur = $compteur + 1  → 1
$compteur--;    // $compteur = $compteur - 1  → 0
```

### 4.2. Arrondir un nombre

```php
<?php
$moyenne = 14.8333;

echo round($moyenne, 2);                        // 14.83
echo number_format($moyenne, 2, ',', ' ');      // 14,83
echo number_format(1234.5, 2, ',', ' ');        // 1 234,50
```

- `round(nombre, décimales)` renvoie un nombre arrondi.
- `number_format(nombre, décimales, séparateur décimal, séparateur des milliers)` renvoie une **chaîne** mise en forme pour l'affichage, à la française ici. On l'utilise au moment d'afficher, jamais pour faire des calculs.

## 5. Les chaînes de caractères

### 5.1. Apostrophes ou guillemets

Une chaîne s'écrit entre apostrophes `'…'` ou entre guillemets `"…"`. La différence est importante :

- entre **apostrophes**, le texte est pris tel quel ;
- entre **guillemets**, les variables sont remplacées par leur valeur. C'est l'**interpolation**.

```php
<?php
$prenom = 'Alice';

echo 'Bonjour $prenom';   // Bonjour $prenom
echo "Bonjour $prenom";   // Bonjour Alice
```

Pour éviter toute ambiguïté sur la fin du nom de la variable, on peut l'entourer d'accolades :

```php
echo "Bonjour {$prenom} !";
```

Les accolades deviendront indispensables avec les tableaux.

### 5.2. Les caractères spéciaux

Pour écrire dans une chaîne le caractère qui la délimite, on le précède d'un antislash `\` : c'est l'**échappement**.

```php
echo 'Je m\'appelle Alice';
echo "Elle a dit : \"Bonjour\"";
```

Entre guillemets seulement, quelques séquences ont un sens particulier :

| Séquence | Résultat |
|---|---|
| `\n` | Retour à la ligne (dans le code source de la page, pas à l'écran : à l'écran, c'est `<br>` en HTML) |
| `\t` | Tabulation |
| `\$` | Le caractère `$`, sans interpolation |

En pratique : utilisez les **apostrophes** par défaut, et les **guillemets** quand la chaîne contient une variable ou une apostrophe.

### 5.3. La concaténation : le point `.`

En PHP, on assemble deux chaînes avec le **point** `.`, et non avec `+` comme en JavaScript.

```php
<?php
$prenom = 'Alice';
$nom = 'Dupont';

$nomComplet = $prenom . ' ' . $nom;      // Alice Dupont
echo 'Élève : ' . $nomComplet;

$message = 'Bonjour';
$message .= ' et bienvenue';            // Bonjour et bienvenue
```

L'erreur classique des élèves qui viennent de JavaScript :

```php
echo 'Total : ' + 15;
```

PHP essaie alors d'**additionner** la chaîne `'Total : '` et le nombre `15`, et s'arrête sur une erreur :

```
Fatal error: Uncaught TypeError: Unsupported operand types: string + int
```

### 5.4. Fonctions utiles sur les chaînes

| Fonction | Rôle | Exemple | Résultat |
|---|---|---|---|
| `strlen()` | Longueur en octets | `strlen('Lyon')` | `4` |
| `mb_strlen()` | Longueur en caractères | `mb_strlen('Hélène')` | `6` |
| `mb_strtoupper()` | Majuscules | `mb_strtoupper('Hélène')` | `HÉLÈNE` |
| `mb_strtolower()` | Minuscules | `mb_strtolower('DUPONT')` | `dupont` |
| `ucfirst()` | Première lettre en majuscule | `ucfirst('paris')` | `Paris` |
| `trim()` | Retire les espaces au début et à la fin | `trim('  Lyon ')` | `Lyon` |
| `str_replace()` | Remplace un texte par un autre | `str_replace('-', '/', '2004-11-04')` | `2004/11/04` |
| `substr()` | Extrait une partie | `substr('Dupont', 0, 3)` | `Dup` |
| `str_contains()` | Contient un texte ? | `str_contains('Lemoine', 'moi')` | `true` |

**Les accents.** Les fonctions sans `mb_` comptent des **octets**, et un caractère accentué en UTF-8 occupe deux octets : `strlen('Hélène')` vaut `8`, et `strtoupper('Hélène')` donne `HéLèNE`. Dès qu'un texte peut contenir des accents, utilisez les versions `mb_` (*multibyte*). Pour la même raison, `ucfirst('élise')` laisse le `é` en minuscule.

Vous trouverez toutes les fonctions sur les chaînes dans la documentation : <https://www.php.net/manual/fr/ref.strings.php>.

## 6. Conversions de types

PHP convertit souvent les types de lui-même, quand une opération l'exige :

```php
<?php
var_dump('12' + 3);    // int(15)       la chaîne '12' est convertie en nombre
var_dump('12' . 3);    // string(3) "123"  le nombre 3 est converti en chaîne
```

On peut aussi forcer une conversion en écrivant le type voulu entre parenthèses :

```php
<?php
var_dump((int) '12');      // int(12)
var_dump((int) '12abc');   // int(12)
var_dump((int) 'abc');     // int(0)
var_dump((float) '14.5');  // float(14.5)
var_dump((float) '14,5');  // float(14)    la virgule arrête la lecture du nombre
var_dump((string) 42);     // string(2) "42"
```

Ces conversions prendront toute leur importance avec les formulaires : **tout ce qu'envoie un formulaire arrive sous forme de chaîne**, y compris un âge ou une note. Il faudra vérifier, puis convertir.

**Pratiquons !!** Rdv au fichier `exercices.md`, Partie 01, niveaux 1 à 3.

---

© Vincent Chiofalo
