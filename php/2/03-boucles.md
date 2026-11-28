# Les boucles

Une boucle répète un bloc d'instructions. PHP propose les mêmes boucles que JavaScript : `while`, `do … while` et `for`. La boucle `foreach`, qui parcourt un tableau, est présentée avec les tableaux.

## 1. La boucle `while`

`while` répète le bloc **tant que** la condition est vraie. La condition est testée avant chaque passage.

```php
<?php
$compteur = 1;

while ($compteur <= 5) {
    echo "Passage n° $compteur<br>";
    $compteur++;
}
```

`while` convient quand on **ne connaît pas à l'avance** le nombre de répétitions. Par exemple, lancer un dé jusqu'à obtenir un 6 :

```php
<?php
$lancers = 0;
$de = 0;

while ($de !== 6) {
    $de = random_int(1, 6);   // nombre entier au hasard entre 1 et 6
    $lancers++;
    echo "Lancer $lancers : $de<br>";
}

echo "Il a fallu $lancers lancers pour obtenir un 6.";
```

### 1.1. La boucle infinie

Si la condition ne devient jamais fausse, la boucle ne s'arrête pas. C'est le cas si l'on oublie `$compteur++` dans le premier exemple. PHP finit par interrompre le script au bout d'une durée maximale (réglage `max_execution_time` de `php.ini`), avec un message `Fatal error: Maximum execution time of … seconds exceeded`.

Avant d'écrire un `while`, vérifiez que **quelque chose dans le bloc fait évoluer la condition**.

### 1.2. La boucle `do … while`

`do … while` teste la condition **après** chaque passage : le bloc est donc exécuté au moins une fois.

```php
<?php
do {
    $de = random_int(1, 6);
    echo "Lancer : $de<br>";
} while ($de !== 6);
```

Elle est rarement utilisée dans les pages web.

## 2. La boucle `for`

`for` convient quand on **connaît** le nombre de répétitions. Ses parenthèses contiennent trois parties séparées par des points-virgules :

```php
for (initialisation; condition; évolution) {
    // bloc répété
}
```

```php
<?php
for ($i = 1; $i <= 10; $i++) {
    echo "7 × $i = " . 7 * $i . '<br>';
}
```

1. `$i = 1` : exécuté une seule fois, avant le premier passage ;
2. `$i <= 10` : testé avant chaque passage ; la boucle s'arrête dès qu'il est faux ;
3. `$i++` : exécuté à la fin de chaque passage.

Le compteur peut aussi descendre, ou avancer de plusieurs unités :

```php
for ($i = 10; $i >= 0; $i -= 2) {
    echo $i . ' ';   // 10 8 6 4 2 0
}
```

## 3. `break` et `continue`

- `break` arrête la boucle immédiatement.
- `continue` passe directement au passage suivant, sans exécuter la fin du bloc.

```php
<?php
for ($i = 1; $i <= 20; $i++) {
    if ($i % 2 === 0) {
        continue;        // nombre pair : on passe au suivant
    }
    if ($i > 9) {
        break;           // au-delà de 9 : on arrête tout
    }
    echo $i . ' ';       // 1 3 5 7 9
}
```

Ces deux instructions sont utiles, mais une boucle qui en contient beaucoup devient difficile à suivre. Une condition bien écrite les rend souvent inutiles.

## 4. Les boucles imbriquées

Une boucle peut en contenir une autre. La boucle intérieure est entièrement exécutée à **chaque** passage de la boucle extérieure. C'est utile pour produire un tableau HTML, ligne par ligne puis cellule par cellule :

```php
<?php
echo '<table>';
for ($ligne = 1; $ligne <= 3; $ligne++) {
    echo '<tr>';
    for ($colonne = 1; $colonne <= 4; $colonne++) {
        echo '<td>' . $ligne * $colonne . '</td>';
    }
    echo '</tr>';
}
echo '</table>';
```

Les deux compteurs doivent avoir des noms différents : utiliser `$i` dans les deux boucles ferait tourner la boucle extérieure de façon imprévisible.

## 5. Les boucles dans le HTML

Comme pour les conditions (II.B), les boucles ont une syntaxe alternative pour le HTML : `for (…):` … `endfor;` et `while (…):` … `endwhile;`.

Exemple : une liste déroulante des années de naissance, de l'année en cours jusqu'à 1990.

```php
<?php $anneeEnCours = (int) date('Y'); ?>
<label for="annee">Année de naissance</label>
<select id="annee" name="annee">
    <?php for ($annee = $anneeEnCours; $annee >= 1990; $annee--): ?>
        <option value="<?= $annee ?>"><?= $annee ?></option>
    <?php endfor; ?>
</select>
```

Écrire ces dizaines de balises `<option>` à la main serait long, et la liste ne se mettrait pas à jour toute seule l'année prochaine. `date('Y')` renvoie une chaîne : la conversion `(int)` donne un vrai nombre à décrémenter.

**Pratiquons !!** Rdv au fichier `exercices.md`, Partie 03, niveaux 1 à 3.

---

© Vincent Chiofalo
