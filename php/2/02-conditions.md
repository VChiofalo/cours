# Les structures conditionnelles

## 1. Les opérateurs de comparaison

| Opérateur | Signification |
|---|---|
| `===` | Égal, **et du même type** |
| `!==` | Différent, ou d'un type différent |
| `==` | Égal après conversion des types |
| `!=` | Différent après conversion des types |
| `<`, `>` | Strictement inférieur, strictement supérieur |
| `<=`, `>=` | Inférieur ou égal, supérieur ou égal |

### 1.1. `==` ou `===` ?

`==` convertit les deux valeurs avant de les comparer, ce qui donne des résultats surprenants :

| Comparaison | Résultat avec `==` | Résultat avec `===` |
|---|---|---|
| `1` et `'1'` | `true` | `false` |
| `'1'` et `'01'` | `true` | `false` |
| `'10'` et `'1e1'` | `true` | `false` |
| `null` et `false` | `true` | `false` |
| `''` et `null` | `true` | `false` |
| `'0'` et `false` | `true` | `false` |

Avec `===`, deux valeurs ne sont égales que si elles ont **la même valeur et le même type**. C'est la même règle qu'en JavaScript : **utilisez toujours `===` et `!==`**, sauf raison précise.

Conséquence pratique : une valeur venue d'un formulaire est une chaîne. `$_GET['id'] === 3` est donc toujours faux, même si l'adresse contient `id=3`. Il faut d'abord convertir : `(int) $_GET['id'] === 3`. Nous y reviendrons.

## 2. Les opérateurs logiques

| Opérateur | Signification | Vrai si… |
|---|---|---|
| `&&` | ET | les deux conditions sont vraies |
| `\|\|` | OU | au moins une des conditions est vraie |
| `!` | NON | la condition est fausse |

```php
<?php
$moyenne = 15.5;
$ville = 'Lyon';

var_dump($moyenne >= 10 && $ville === 'Lyon');   // bool(true)
var_dump($moyenne >= 16 || $ville === 'Paris');  // bool(false)
var_dump(!($moyenne >= 10));                      // bool(false)
```

`&&` est prioritaire sur `||`. Dès qu'une condition mélange les deux, ajoutez des parenthèses pour la rendre lisible :

```php
($ville === 'Lyon' || $ville === 'Paris') && $moyenne >= 10
```

PHP accepte aussi `and` et `or`, mais avec une priorité différente qui provoque des erreurs difficiles à repérer. N'utilisez que `&&` et `||`.

## 3. `if`, `elseif`, `else`

```php
<?php
$moyenne = 14.83;

if ($moyenne >= 16) {
    echo 'Mention très bien';
} elseif ($moyenne >= 14) {
    echo 'Mention bien';
} elseif ($moyenne >= 12) {
    echo 'Mention assez bien';
} elseif ($moyenne >= 10) {
    echo 'Admis';
} else {
    echo 'Non admis';
}
```

- La condition s'écrit entre parenthèses, le bloc entre accolades, comme en JavaScript.
- `elseif` s'écrit en un mot. PHP accepte aussi `else if`, mais restez sur `elseif`.
- Les conditions sont testées dans l'ordre, et seul le premier bloc dont la condition est vraie est exécuté. L'ordre des `elseif` compte : ici, tester `>= 10` en premier afficherait « Admis » pour un 18.

## 4. Les valeurs considérées comme fausses

Une condition n'est pas forcément une comparaison. Toute valeur peut être testée : PHP la convertit en booléen. Ces valeurs sont considérées comme **fausses** :

| Valeur | Type |
|---|---|
| `false` | booléen |
| `0` et `0.0` | nombres |
| `''` | chaîne vide |
| `'0'` | chaîne contenant seulement le chiffre zéro |
| `null` | absence de valeur |
| `[]` | tableau vide |

Toutes les autres valeurs sont vraies, y compris `' '` (un espace) et `'0.0'`.

**Attention, différence avec JavaScript** : en PHP, la chaîne `'0'` est fausse. Un formulaire où l'on saisit `0` envoie la chaîne `'0'` : un test `if ($quantite)` la considérera comme vide.

```php
<?php
$telephone = null;

if ($telephone) {
    echo 'Téléphone : ' . $telephone;
} else {
    echo 'Pas de téléphone renseigné';
}
```

## 5. Écritures courtes

### 5.1. L'opérateur ternaire `? :`

Pour choisir entre deux **valeurs** selon une condition :

```php
<?php
$moyenne = 9.75;
$resultat = $moyenne >= 10 ? 'Admis' : 'Non admis';

echo $resultat;   // Non admis
```

Réservez-le aux cas simples. N'imbriquez jamais deux ternaires : utilisez un `if` ou un `match`.

### 5.2. L'opérateur `??`

`??` renvoie la valeur de gauche si elle existe et n'est pas `null`, sinon la valeur de droite :

```php
<?php
$email = null;
echo $email ?? 'Pas d\'adresse email';   // Pas d'adresse email
```

`??` ne provoque aucun avertissement si la variable n'existe pas du tout. Vous l'utiliserez sans cesse avec les formulaires et les paramètres d'adresse, qui peuvent être absents :

```php
$id = $_GET['id'] ?? null;
```

## 6. `match`

`match` (PHP 8) associe une valeur à un résultat. C'est l'équivalent d'une suite de `if … elseif`, quand on compare **une seule variable** à plusieurs valeurs :

```php
<?php
$ville = 'Lyon';

$region = match ($ville) {
    'Paris' => 'Île-de-France',
    'Lyon' => 'Auvergne-Rhône-Alpes',
    'Toulouse' => 'Occitanie',
    'Rennes' => 'Bretagne',
    default => 'Région inconnue',
};

echo $region;   // Auvergne-Rhône-Alpes
```

- Chaque ligne s'écrit `valeur => résultat`, et se termine par une virgule.
- `match` compare avec `===` : `match (1)` ne correspond pas à la branche `'1'`.
- `match` **renvoie** une valeur : on la range dans une variable ou on l'affiche.
- Plusieurs valeurs peuvent partager un résultat : `'Paris', 'Versailles' => 'Île-de-France',`.
- `default` est la branche choisie quand aucune autre ne correspond. Sans `default`, une valeur imprévue provoque une erreur `UnhandledMatchError`.

Pour tester des intervalles (des moyennes, des âges…), on utilise `match (true)` : la branche choisie est la première dont la condition vaut `true`.

```php
<?php
$moyenne = 14.83;

$mention = match (true) {
    $moyenne >= 16 => 'Très bien',
    $moyenne >= 14 => 'Bien',
    $moyenne >= 12 => 'Assez bien',
    default => 'Sans mention',
};
```

Vous rencontrerez aussi `switch` dans du code plus ancien. Il fait le même travail, mais compare avec `==` et oblige à écrire `break` à la fin de chaque cas. Préférez `match`.

## 7. Les conditions dans le HTML

Dans une page, il faut souvent afficher un morceau de HTML ou un autre selon une condition. Écrire ce HTML dans des `echo` devient vite illisible. PHP propose une **syntaxe alternative**, où l'accolade ouvrante est remplacée par `:` et l'accolade fermante par `endif;` :

```php
<?php
$prenom = 'Sébastien';
$moyenne = null;
?>
<h2><?= $prenom ?></h2>

<?php if ($moyenne === null): ?>
    <p class="info">Aucune note pour le moment.</p>
<?php elseif ($moyenne >= 10): ?>
    <p class="succes">Moyenne : <?= $moyenne ?> / 20</p>
<?php else: ?>
    <p class="alerte">Moyenne : <?= $moyenne ?> / 20</p>
<?php endif; ?>
```

Le HTML reste du HTML, avec sa coloration dans l'éditeur, et les blocs PHP ne servent qu'à choisir ce qui est affiché. **Dans le HTML, utilisez cette syntaxe ; dans du code PHP pur, gardez les accolades.**

**Pratiquons !!** Rdv au fichier `exercices.md`, Partie 02, niveaux 1 à 3.

---

© Vincent Chiofalo
