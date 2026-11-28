# Les fonctions, `include` et `require`

## 1. Écrire ses propres fonctions

Vous utilisez déjà des fonctions fournies par PHP : `date()`, `count()`, `round()`… Vous pouvez aussi écrire les vôtres. Une fonction regroupe des instructions sous un nom, pour les réutiliser autant de fois que nécessaire sans les recopier.

### 1.1. Déclarer et appeler une fonction

```php
<?php
function calculerMoyenne(array $notes): float
{
    $somme = array_sum($notes);
    return $somme / count($notes);
}

$moyenne = calculerMoyenne([15, 14, 15.5]);
echo round($moyenne, 2);   // 14.83
```

- `function` puis le nom de la fonction, en camelCase, qui commence par un verbe : `calculerMoyenne`, `afficherEleve`, `estMajeur`.
- Entre parenthèses, les **paramètres** : les valeurs que la fonction reçoit.
- `return` renvoie le résultat **et arrête la fonction** : les lignes placées après un `return` ne sont pas exécutées.
- Par convention, l'accolade ouvrante d'une fonction se place sur la ligne suivante (règle PSR-12).

### 1.2. Typer les paramètres et le résultat

Dans l'exemple, `array $notes` indique que `$notes` doit être un tableau, et `: float` que la fonction renvoie un nombre à virgule. Ces types ne sont pas obligatoires, mais ils ont deux avantages :

- ils documentent la fonction : on sait ce qu'elle attend et ce qu'elle renvoie sans lire son code ;
- PHP vérifie les valeurs, et s'arrête sur une erreur claire si l'on se trompe :

```
Fatal error: Uncaught TypeError: calculerMoyenne(): Argument #1 ($notes) must be of type array, string given
```

| Type | Signification |
|---|---|
| `int`, `float`, `string`, `bool`, `array` | Le type correspondant |
| `?float` | Un `float` ou `null` |
| `void` | (résultat seulement) La fonction ne renvoie rien |

Dans ce cours, toutes vos fonctions sont typées.

### 1.3. Valeur par défaut d'un paramètre

Un paramètre peut avoir une valeur par défaut, utilisée quand on ne le donne pas à l'appel. Les paramètres avec une valeur par défaut se placent **après** les autres.

```php
<?php
function formaterNote(?float $note, int $decimales = 2): string
{
    if ($note === null) {
        return 'non notée';
    }
    return number_format($note, $decimales, ',', ' ') . ' / 20';
}

echo formaterNote(14.8333);      // 14,83 / 20
echo formaterNote(14.8333, 1);   // 14,8 / 20
echo formaterNote(null);         // non notée
```

### 1.4. `return` plutôt que `echo`

Une fonction qui **calcule** quelque chose doit renvoyer le résultat avec `return`, et non l'afficher avec `echo`. Celui qui appelle la fonction décide ensuite quoi faire du résultat : l'afficher, le comparer, le ranger dans une variable, le passer à une autre fonction…

```php
// À éviter : le résultat ne peut servir qu'à être affiché, à cet endroit
function afficherMention(float $moyenne): void
{
    echo $moyenne >= 14 ? 'Bien' : 'Sans mention';
}

// Préférable : le résultat peut être affiché, testé, réutilisé
function mention(float $moyenne): string
{
    return $moyenne >= 14 ? 'Bien' : 'Sans mention';
}
```

## 2. La portée des variables

**Différence importante avec JavaScript** : une fonction PHP ne voit **pas** les variables créées en dehors d'elle.

```php
<?php
$noteMax = 20;

function surVingt(float $note): string
{
    return $note . ' / ' . $noteMax;   // Warning: Undefined variable $noteMax
}
```

À l'intérieur de la fonction, seules existent les variables reçues en paramètre et celles créées dans la fonction. Elles disparaissent à la fin de l'appel. Si une fonction a besoin d'une valeur, **passez-la en paramètre**. Pour une valeur fixe, une constante convient aussi : les constantes sont visibles partout.

```php
<?php
const NOTE_MAX = 20;

function surVingt(float $note): string
{
    return $note . ' / ' . NOTE_MAX;
}
```

Vous croiserez peut-être le mot-clé `global`, qui donne accès à une variable extérieure. Ne l'utilisez pas : la fonction dépend alors de variables cachées, et devient difficile à comprendre et à réutiliser.

## 3. `include` et `require`

### 3.1. Le problème

Un site compte plusieurs pages, et toutes partagent des morceaux identiques : le `<head>`, le menu, le pied de page. Les recopier dans chaque page oblige à modifier tous les fichiers dès qu'un lien du menu change. Il en va de même pour vos fonctions : il faut pouvoir les utiliser dans toutes les pages sans les recopier.

### 3.2. La solution : inclure un fichier

`require` insère le contenu d'un autre fichier PHP à l'endroit où il est appelé, et l'exécute comme s'il avait été écrit là.

Prenons un dossier qui contient :

```
2-bases/
├── includes/
│   ├── header.php
│   └── footer.php
├── index.php
└── eleves.php
```

`includes/header.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title><?= $titre ?> · Scholar</title>
</head>
<body>
    <nav>
        <a href="index.php">Accueil</a>
        <a href="eleves.php">Élèves</a>
    </nav>
    <main>
```

`includes/footer.php` :

```php
    </main>
    <footer>© <?= date('Y') ?> · École Scholar</footer>
</body>
</html>
```

`eleves.php` :

```php
<?php
$titre = 'Élèves';
require __DIR__ . '/includes/header.php';
?>

<h1>Liste des élèves</h1>
<p>…</p>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

![Une page assemblée à partir de trois fichiers](img/page-assemblee.png "Une page assemblée à partir de trois fichiers"){ style="display: block; margin: 0 auto" }

Points à retenir :

- le fichier inclus **voit les variables** de la page qui l'inclut : `header.php` utilise `$titre`, définie juste avant le `require`. C'est ce qui permet à chaque page d'avoir son propre titre ;
- le menu n'existe qu'à un seul endroit : un lien ajouté dans `header.php` apparaît sur toutes les pages ;
- les fichiers à inclure sont rangés dans un dossier à part, `includes/` : ce ne sont pas des pages qu'on ouvre directement dans le navigateur.

### 3.3. `__DIR__` : un chemin fiable

`__DIR__` contient le chemin complet du dossier du fichier en cours, par exemple `C:\wamp64\www\php-cours\2-bases`. Écrire `__DIR__ . '/includes/header.php'` donne donc un chemin qui fonctionne quel que soit l'endroit d'où le fichier est inclus. Un chemin relatif seul, comme `'includes/header.php'`, peut cesser de fonctionner dès qu'un fichier inclus en inclut lui-même un autre.

Le séparateur `/` fonctionne aussi sous Windows.

### 3.4. Les quatre variantes

| Instruction | Si le fichier est introuvable | Si le fichier a déjà été inclus |
|---|---|---|
| `include` | Avertissement, la page continue | Il est inclus une nouvelle fois |
| `require` | Erreur fatale, la page s'arrête | Il est inclus une nouvelle fois |
| `include_once` | Avertissement, la page continue | Il n'est pas inclus de nouveau |
| `require_once` | Erreur fatale, la page s'arrête | Il n'est pas inclus de nouveau |

Dans ce cours :

- **`require`** pour les morceaux de page (`header.php`, `footer.php`) : une page sans son en-tête n'a pas de sens ;
- **`require_once`** pour les fichiers qui déclarent des fonctions : déclarer deux fois la même fonction provoque une erreur fatale (`Cannot redeclare …`), et `_once` l'évite.

### 3.5. Un fichier de fonctions

Rangez vos fonctions dans un fichier à part, et incluez-le en haut de chaque page qui en a besoin :

`includes/fonctions.php` :

```php
<?php
function formaterNote(?float $note): string
{
    if ($note === null) {
        return 'non notée';
    }
    return number_format($note, 2, ',', ' ') . ' / 20';
}
```

`eleves.php` :

```php
<?php
require_once __DIR__ . '/includes/fonctions.php';

$titre = 'Élèves';
require __DIR__ . '/includes/header.php';
?>

<p>Moyenne d'Alice : <?= formaterNote(14.83) ?></p>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

L'organisation complète d'un site en plusieurs pages (dossiers, menu, navigation) sera détaillée en partie III.

**Pratiquons !!** Rdv au fichier `exercices.md`, partie 05, niveaux 1 à 3.

---

© Vincent Chiofalo
