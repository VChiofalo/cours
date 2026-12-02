# Classes et objets

## 1. Pourquoi des objets ?

Le site Scholar fonctionne. Son fichier `requetes.php` contient pourtant une quarantaine de fonctions, qui reçoivent toutes `$pdo` en premier paramètre, et ses données circulent dans des tableaux associatifs : une faute de frappe dans une clé (`$eleve['frist_name']`) ne se voit qu'à l'exécution, par un avertissement.

La **programmation orientée objet** (POO) propose de regrouper, dans une même structure, des **données** et les **fonctions** qui travaillent sur ces données. Vous utilisez déjà des objets depuis la partie 4 :

| Objet | Ses données | Ses méthodes |
|---|---|---|
| `$pdo` (classe `PDO`) | La connexion au serveur MySQL | `query()`, `prepare()`, `beginTransaction()`… |
| `$requete` (classe `PDOStatement`) | Une requête préparée et son résultat | `execute()`, `fetch()`, `fetchAll()`… |
| `$e` (classe `PDOException`) | Une erreur SQL | `getMessage()`, et la propriété `errorInfo` |

Dans cette partie, vous allez écrire vos propres classes.

## 2. Classe et objet

Une **classe** est un modèle : elle décrit quelles données un objet contient et ce qu'il sait faire. Un **objet** est un exemplaire construit à partir de ce modèle, avec ses propres valeurs. On dit aussi une **instance** de la classe.

![Une classe et deux objets](img/classe-objets.png "Une classe et deux objets"){ style="display: block; margin: 0 auto" }

```php
<?php
class Eleve
{
    public string $prenom;
    public string $nom;
    public string $ville;
}

$eleve = new Eleve();          // création d'un objet
$eleve->prenom = 'Claire';
$eleve->nom = 'Lemoine';
$eleve->ville = 'Lyon';

echo $eleve->prenom;           // Claire
```

- `class Eleve { … }` déclare la classe. Son nom s'écrit en **PascalCase** : une majuscule au début de chaque mot (`Eleve`, `NoteRepository`) ;
- les variables déclarées dans la classe s'appellent des **propriétés**. Elles sont typées, comme les paramètres d'une fonction ;
- `new Eleve()` crée un nouvel objet ;
- la flèche `->` donne accès à une propriété de l'objet. Le nom de la propriété s'écrit **sans** `$` après la flèche.

Chaque objet a ses propres valeurs : modifier `$eleve1->ville` ne change pas `$eleve2->ville`.

Par convention, chaque classe est rangée dans **son propre fichier**, qui porte exactement son nom : la classe `Eleve` dans `classes/Eleve.php`.

## 3. Les méthodes

Une fonction déclarée dans une classe s'appelle une **méthode**. Elle a accès aux propriétés de l'objet sur lequel elle est appelée, grâce à la variable spéciale **`$this`** :

```php
<?php
class Eleve
{
    public string $prenom;
    public string $nom;
    public ?float $moyenne = null;

    public function nomComplet(): string
    {
        return $this->prenom . ' ' . mb_strtoupper($this->nom);
    }

    public function estAdmis(): bool
    {
        return $this->moyenne !== null && $this->moyenne >= 10;
    }
}
```

```php
<?php
$eleve = new Eleve();
$eleve->prenom = 'Claire';
$eleve->nom = 'Lemoine';
$eleve->moyenne = 17.10;

echo $eleve->nomComplet();                  // Claire LEMOINE
echo $eleve->estAdmis() ? 'oui' : 'non';    // oui
```

`$this` désigne **l'objet en cours** : appelée sur `$eleve`, la méthode lit `$eleve->prenom`. Appelée sur un autre élève, elle lit le prénom de cet autre élève.

Comparez avec la fonction `nomComplet(string $prenom, string $nom)` de la partie 2 : la méthode n'a plus besoin de paramètres, puisque l'objet connaît ses propres données.

## 4. Le constructeur

### 4.1. `__construct()`

Créer un objet vide, puis remplir ses propriétés une par une, est long, et rien n'empêche d'oublier une propriété. Le **constructeur** est une méthode spéciale, `__construct()`, appelée automatiquement par `new`. Il reçoit les valeurs de départ de l'objet :

```php
<?php
class Eleve
{
    public string $prenom;
    public string $nom;
    public ?float $moyenne;

    public function __construct(string $prenom, string $nom, ?float $moyenne = null)
    {
        $this->prenom = $prenom;
        $this->nom = $nom;
        $this->moyenne = $moyenne;
    }
}

$eleve = new Eleve('Claire', 'Lemoine', 17.10);
$autre = new Eleve('Sébastien', 'Vidal');   // moyenne : null par défaut
```

Un objet `Eleve` ne peut plus être créé sans prénom ni nom : `new Eleve()` provoque une erreur `Too few arguments to function Eleve::__construct()`.

### 4.2. La promotion des propriétés

Depuis PHP 8, on peut déclarer les propriétés **directement dans les paramètres du constructeur**, en ajoutant leur visibilité devant. PHP crée alors les propriétés et y range les valeurs reçues. Cette classe est équivalente à la précédente :

```php
<?php
class Eleve
{
    public function __construct(
        public string $prenom,
        public string $nom,
        public ?float $moyenne = null,
    ) {
    }
}
```

C'est l'écriture que nous utiliserons quand le constructeur ne fait que ranger les valeurs reçues.

## 5. La visibilité

### 5.1. `public` et `private`

Chaque propriété et chaque méthode a une **visibilité** :

| Mot-clé | Accessible depuis… |
|---|---|
| `public` | Partout : depuis la classe et depuis l'extérieur (`$eleve->prenom`) |
| `private` | Seulement depuis les méthodes de la classe elle-même (`$this->moyenne`) |

```php
<?php
class Note
{
    private float $valeur;

    public function __construct(float $valeur)
    {
        $this->valeur = $valeur;
    }

    public function getValeur(): float
    {
        return $this->valeur;
    }
}

$note = new Note(15.5);
echo $note->getValeur();   // 15.5
echo $note->valeur;        // Error: Cannot access private property Note::$valeur
```

### 5.2. L'encapsulation

Rendre une propriété privée permet à la classe de **garantir** que ses données restent valides. Une note doit être comprise entre 0 et 20 : si la propriété est publique, n'importe quel code peut écrire `$note->valeur = 45;`. Si elle est privée, la seule façon de la modifier passe par une méthode de la classe, qui vérifie la valeur :

```php
<?php
class Note
{
    private float $valeur;

    public function __construct(float $valeur)
    {
        $this->setValeur($valeur);
    }

    public function getValeur(): float
    {
        return $this->valeur;
    }

    public function setValeur(float $valeur): void
    {
        if ($valeur < 0 || $valeur > 20) {
            throw new InvalidArgumentException("Une note doit être comprise entre 0 et 20 ($valeur reçu).");
        }
        $this->valeur = $valeur;
    }
}
```

- les méthodes `getValeur()` et `setValeur()` s'appellent un **accesseur** (*getter*) et un **mutateur** (*setter*) ;
- `throw new InvalidArgumentException(…)` lance une **exception**, comme PDO le fait pour une erreur SQL. Le code qui crée la note peut l'intercepter avec `try … catch` :

```php
<?php
try {
    $note = new Note(25);
} catch (InvalidArgumentException $e) {
    echo $e->getMessage();   // Une note doit être comprise entre 0 et 20 (25 reçu).
}
```

C'est le principe de l'**encapsulation** : un objet protège ses données, et on n'agit sur lui que par ses méthodes. Il devient impossible de créer une note de 25, où que ce soit dans le programme.

La règle de départ : **les propriétés sont privées**, sauf raison particulière ; seules les méthodes qui doivent servir à l'extérieur sont publiques.

### 5.3. Les propriétés en lecture seule

Une propriété déclarée `readonly` (PHP 8.1) ne peut recevoir une valeur qu'une seule fois, dans le constructeur. Elle peut être publique sans risque : on peut la lire, pas la modifier.

```php
<?php
class Matiere
{
    public function __construct(
        public readonly int $id,
        public readonly string $nom,
    ) {
    }
}

$matiere = new Matiere(3, 'Algèbre');
echo $matiere->nom;            // Algèbre
$matiere->nom = 'Géométrie';   // Error: Cannot modify readonly property Matiere::$nom
```

## 6. Constantes et méthodes statiques

### 6.1. Les constantes de classe

Une constante peut appartenir à une classe. On la lit avec le nom de la classe suivi de `::` :

```php
<?php
class Note
{
    public const MIN = 0;
    public const MAX = 20;
    // …
}

echo Note::MAX;   // 20
```

À l'intérieur de la classe, on écrit `self::MAX` : `self` désigne la classe elle-même.

### 6.2. Les méthodes statiques

Une méthode **statique** appartient à la classe, et non à un objet en particulier. Elle s'appelle avec `::`, sans créer d'objet, et n'a pas accès à `$this`.

Son usage le plus courant : une méthode qui **fabrique un objet** à partir d'une autre forme de données. Par exemple, créer un `Eleve` à partir d'une ligne lue dans la base :

```php
<?php
class Eleve
{
    public function __construct(
        public readonly int $id,
        public readonly string $prenom,
        public readonly string $nom,
        public readonly ?float $moyenne,
    ) {
    }

    public static function depuisLigne(array $ligne): self
    {
        return new self(
            $ligne['student_id'],
            $ligne['first_name'],
            $ligne['last_name'],
            $ligne['average_grade'] === null ? null : (float) $ligne['average_grade'],
        );
    }
}

$eleve = Eleve::depuisLigne($requete->fetch());
```

`self` comme type de retour signifie « un objet de cette classe ». La méthode traduit les noms des colonnes de la base en propriétés, et convertit `average_grade`, qui arrive en chaîne (IV.A). Le reste du programme manipule ensuite un objet propre.

## 7. Les objets se partagent

Un tableau passé à une fonction est **copié** : la fonction travaille sur sa propre copie. Un objet, lui, n'est **pas copié** : la fonction reçoit un accès au **même** objet, et toute modification est visible à l'extérieur.

```php
<?php
class Eleve
{
    public function __construct(
        public string $prenom,
        public string $nom,
        public string $ville,
    ) {
    }
}

function demenager(Eleve $eleve, string $ville): void
{
    $eleve->ville = $ville;
}

$claire = new Eleve('Claire', 'Lemoine', 'Lyon');
demenager($claire, 'Rennes');
echo $claire->ville;   // Rennes : l'objet d'origine a été modifié
```

Il en va de même pour l'affectation : après `$autre = $claire;`, les deux variables désignent le même objet. Pour obtenir un second objet indépendant, on utilise `clone` : `$copie = clone $claire;`.

## 8. Afficher un objet pour le vérifier

`var_dump()` et `print_r()` fonctionnent aussi avec les objets. Ils affichent la classe et toutes les propriétés, y compris les privées :

```
object(Eleve)#1 (2) {
  ["prenom"]=>
  string(6) "Claire"
  ["moyenne":"Eleve":private]=>
  float(17.1)
}
```

**Pratiquons !!** Rdv au fichier `exercices.md`, partie A, niveaux 1 à 3.

---

© Vincent Chiofalo
