# Partie II : Corrections des exercices

Toutes les corrections ont été exécutées avec PHP 8.3. Les résultats qui dépendent de la date (âges, date du jour) correspondent au 17/11/2026.

---

## Partie A : Variables, types, opérateurs et chaînes

### Exercice A.1 : Fiche d'un élève

`fiche.php` :

```php
<?php
$prenom = 'Noah';
$nom = 'Brunet';
$dateNaissance = '2003-09-07';
$ville = 'Paris';
$moyenne = 18.40;

echo '<p>' . $prenom . ' ' . $nom . ', né le ' . $dateNaissance . ', habite à ' . $ville . '. Sa moyenne est de ' . $moyenne . '.</p>';
echo "<p>$prenom $nom, né le $dateNaissance, habite à $ville. Sa moyenne est de $moyenne.</p>";
```

La moyenne `18.40` s'affiche `18.4` : PHP ne garde pas les zéros inutiles d'un `float`. Pour afficher `18,40`, il faudra `number_format()` (exercice A.3).

Erreur fréquente : utiliser `+` au lieu de `.`, par réflexe JavaScript (`TypeError: Unsupported operand types: string + string`).

### Exercice A.2 : Les types

`types.php` :

```php
<?php
$prenom = 'Noah';
$nom = 'Brunet';
$dateNaissance = '2003-09-07';
$ville = 'Paris';
$moyenne = 18.40;
$telephone = null;
$inscrit = true;
$nombreNotes = 5;
?>
<pre>
<?php
var_dump($prenom);
var_dump($nom);
var_dump($dateNaissance);
var_dump($ville);
var_dump($moyenne);
var_dump($telephone);
var_dump($inscrit);
var_dump($nombreNotes);
?>
</pre>
```

Résultat :

```
string(4) "Noah"
string(6) "Brunet"
string(10) "2003-09-07"
string(5) "Paris"
float(18.4)
NULL
bool(true)
int(5)
```

`$dateNaissance` est une chaîne : PHP n'a pas de type « date » simple. Sans la balise `<pre>`, tous les résultats s'affichent sur une seule ligne.

### Exercice A.3 : Calcul de moyenne

`moyenne.php` :

```php
<?php
$note1 = 16;
$note2 = 18.5;
$note3 = 20;
$note4 = 18;
$note5 = 19.5;

$somme = $note1 + $note2 + $note3 + $note4 + $note5;
$moyenne = $somme / 5;
$manque = 20 - $moyenne;

echo "<p>Somme des notes : $somme</p>";
echo "<p>Moyenne : $moyenne</p>";
echo '<p>Moyenne affichée : ' . number_format($moyenne, 2, ',', ' ') . ' / 20</p>';
echo '<p>Il manque ' . round($manque, 2) . ' point pour atteindre 20 de moyenne.</p>';
```

`20 - 18.4` ne vaut pas exactement `1.6` en mémoire (`1.6000000000000014`), à cause de la représentation des nombres à virgule. `echo` l'affiche déjà `1.6`, mais `round()` rend le résultat sûr. C'est l'occasion d'expliquer pourquoi on arrondit toujours avant d'afficher un calcul sur des `float`.

### Exercice A.4 : Mise en forme d'un nom

`nom.php` :

```php
<?php
$prenom = '  noah ';
$nom = 'BRUNet';

$prenomPropre = ucfirst(mb_strtolower(trim($prenom)));
$nomPropre = mb_strtoupper(trim($nom));
$nomComplet = $prenomPropre . ' ' . $nomPropre;
$initiales = mb_substr($prenomPropre, 0, 1) . '. ' . mb_substr($nomPropre, 0, 1) . '.';
$email = mb_strtolower($prenomPropre . '.' . $nomPropre) . '@mail.com';

echo "<p>Nom complet : $nomComplet</p>";
echo "<p>Initiales : $initiales</p>";
echo "<p>Email : $email</p>";
echo '<p>Longueur du nom complet : ' . mb_strlen($nomComplet) . ' caractères</p>';
```

L'ordre des fonctions compte : `trim()` d'abord, sinon `ucfirst()` s'applique à un espace. `ucfirst(mb_strtolower(…))` fonctionne ici parce que le prénom commence par une lettre sans accent ; avec `élise`, le `é` resterait en minuscule.

`mb_substr()` est préférable à `substr()` pour les initiales : avec un prénom comme `Élise`, `substr($prenom, 0, 1)` ne renverrait que le premier octet du `É`, et afficherait un caractère invalide.

### Exercice A.5 : Âge approximatif

`age.php` :

```php
<?php
$dateNaissance = '2003-09-07';

$annee = (int) substr($dateNaissance, 0, 4);
$age = (int) date('Y') - $annee;
echo "<p>Noah aura $age ans dans l'année.</p>";

$mois = substr($dateNaissance, 5, 2);
$jour = substr($dateNaissance, 8, 2);
echo "<p>$jour/$mois/$annee</p>";
```

`date('Y')` renvoie une chaîne : la conversion `(int)` n'est pas indispensable pour la soustraction (PHP convertit seul), mais elle rend le type explicite. L'âge exact, au jour près, est l'objet de l'exercice E.5.

### Exercice A.6 : Une note saisie à la française

`saisie.php` :

```php
<?php
$saisie = '14,5';
?>
<pre>
<?php
var_dump($saisie);
var_dump((float) $saisie);

$note = (float) str_replace(',', '.', $saisie);
var_dump($note);
?>
</pre>
<p>Sur 10 : <?= $note / 2 ?> · Sur 100 : <?= $note * 5 ?></p>
```

Résultat :

```
string(4) "14,5"
float(14)
float(14.5)
Sur 10 : 7.25 · Sur 100 : 72.5
```

La conversion directe donne `14` : la lecture du nombre s'arrête à la virgule, **sans aucun message d'erreur**. C'est un piège réel des formulaires, à garder en tête pour la partie III.

---

## Partie B : Les structures conditionnelles

### Exercice B.1 : Situation d'un élève

`situation.php` :

```php
<?php
$moyenne = 17.10;

if ($moyenne === null) {
    $situation = 'Pas encore de note';
} elseif ($moyenne >= 16) {
    $situation = 'Excellent';
} elseif ($moyenne >= 12) {
    $situation = 'Satisfaisant';
} elseif ($moyenne >= 10) {
    $situation = 'Fragile';
} else {
    $situation = 'En difficulté';
}

echo "<p>Situation : $situation</p>";
```

Résultats attendus : Claire `Excellent`, Bob `Satisfaisant`, Théo `Fragile`, David `En difficulté`, Sébastien `Pas encore de note`.

Le test de `null` doit venir **en premier**. Placé en dernier, il ne serait jamais atteint : `null >= 10` vaut `false`, et Sébastien tomberait dans le `else` (`En difficulté`). Un élève qui obtient ce résultat a placé son test au mauvais endroit, ou l'a oublié.

### Exercice B.2 : Majeur ou mineur

`majeur.php` :

```php
<?php
$anneeNaissance = 2007;

$age = (int) date('Y') - $anneeNaissance;
$statut = $age >= 18 ? 'Majeur' : 'Mineur';

echo "<p>Âge approximatif : $age ans · $statut</p>";
```

En 2026 : `2007` donne 19 ans (`Majeur`), `2008` donne 18 ans (`Majeur`), `1994` donne 32 ans (`Majeur`). Avec un âge approximatif, un élève né fin 2008 est considéré comme majeur dès janvier 2026. Le calcul exact est fait en E.5.

### Exercice B.3 : Nom d'un département

`departement.php` :

```php
<?php
$departmentId = 1;

$nomDepartement = match ($departmentId) {
    1 => 'Informatique',
    2 => 'Mathématiques',
    3 => 'Biologie',
    4 => 'Chimie',
    5 => 'Physique',
    default => 'Département inconnu',
};

echo "<p>Département n° $departmentId : $nomDepartement</p>";
```

Avec la chaîne `'2'`, le résultat est `Département inconnu` : `match` compare avec `===`, et `'2'` n'est pas l'entier `2`. C'est exactement ce qui arrivera avec un identifiant lu dans l'adresse (`?id=2`), toujours reçu sous forme de chaîne : il faudra le convertir avec `(int)` avant de le comparer.

### Exercice B.4 : Coordonnées

`contact.php` :

```php
<?php
$prenom = 'Léo';
$email = null;
$telephone = '0601121314';

echo '<p>Email : ' . ($email ?? 'non renseigné') . '</p>';
echo '<p>Téléphone : ' . ($telephone ?? 'non renseigné') . '</p>';

if ($email !== null && $telephone !== null) {
    echo '<p>Coordonnées complètes</p>';
} elseif ($email === null && $telephone === null) {
    echo '<p>Aucune coordonnée</p>';
} else {
    echo '<p>Coordonnées partielles</p>';
}
```

Les parenthèses autour de `$email ?? 'non renseigné'` sont nécessaires : sans elles, PHP évalue d'abord la concaténation `'<p>Email : ' . $email`, qui n'est jamais `null`, et le texte de remplacement n'est jamais utilisé.

Écritures acceptables pour les tests : `$email !== null` ou `isset($email)`. Un test `if ($email)` fonctionne aussi ici, mais considérerait une chaîne vide comme absente.

### Exercice B.5 : Carte d'élève

`carte.php` :

```php
<?php
$prenom = 'Claire';
$nom = 'Lemoine';
$ville = 'Lyon';
$email = 'claire.lemoine@mail.com';
$moyenne = 17.10;

if ($moyenne === null) {
    $classe = 'sans-note';
} elseif ($moyenne >= 12) {
    $classe = 'bien';
} elseif ($moyenne >= 10) {
    $classe = 'moyen';
} else {
    $classe = 'faible';
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Carte de <?= $prenom ?> <?= $nom ?></title>
    <style>
        body { font-family: system-ui, sans-serif; background: #eceff1; }
        .carte { width: 320px; margin: 2rem auto; padding: 1.5rem; background: #fff; border-radius: 10px; border: 4px solid; }
        .bien { border-color: #2e7d32; }
        .moyen { border-color: #ef6c00; }
        .faible { border-color: #c62828; }
        .sans-note { border-color: #9e9e9e; }
        h1 { margin: 0; }
        .ville { color: #607d8b; margin-top: 0.2rem; }
        .vide { color: #9e9e9e; }
    </style>
</head>
<body>
    <div class="carte <?= $classe ?>">
        <h1><?= $prenom ?> <?= $nom ?></h1>
        <p class="ville"><?= $ville ?></p>

        <?php if ($email !== null): ?>
            <p><a href="mailto:<?= $email ?>"><?= $email ?></a></p>
        <?php else: ?>
            <p class="vide">Email non renseigné</p>
        <?php endif; ?>

        <?php if ($moyenne !== null): ?>
            <p>Moyenne : <?= $moyenne ?> / 20</p>
        <?php else: ?>
            <p class="vide">Aucune note pour le moment</p>
        <?php endif; ?>
    </div>
</body>
</html>
```

Le choix de la classe CSS se fait dans le bloc PHP du haut, avant le HTML : le HTML reste simple, avec une seule variable `$classe` à afficher. Autre solution acceptable : un `match (true)` qui renvoie la classe.

Pour tester les autres élèves, il suffit de modifier les variables du haut.

### Exercice B.6 : Année bissextile

`bissextile.php` :

```php
<?php
$annee = 2024;

if (($annee % 4 === 0 && $annee % 100 !== 0) || $annee % 400 === 0) {
    echo "<p>$annee est bissextile.</p>";
} else {
    echo "<p>$annee n'est pas bissextile.</p>";
}
```

Résultats : 2024 bissextile, 2026 non, 1900 non (divisible par 100 mais pas par 400), 2000 oui (divisible par 400). 1900 et 2000 sont les deux cas qui révèlent une condition incomplète ou des parenthèses mal placées.

---

## Partie C : Les boucles

### Exercice C.1 : Compter

`compter.php` :

```php
<?php
echo '<p>';
for ($i = 1; $i <= 20; $i++) {
    echo $i . ' ';
}
echo '</p>';

echo '<p>';
for ($i = 3; $i <= 50; $i += 3) {
    echo $i . ' ';
}
echo '</p>';

echo '<p>';
$compte = 10;
while ($compte >= 0) {
    echo $compte . ' ';
    $compte--;
}
echo 'Partez !</p>';
```

Pour les multiples de 3, deux solutions sont correctes : un pas de 3 (`$i += 3`), ou un parcours de 1 à 50 avec un test `$i % 3 === 0`. La première est plus directe.

### Exercice C.2 : Table de multiplication

`table.php` :

```php
<?php
$nombre = 8;

echo "<h1>Table de $nombre</h1>";
echo '<ul>';
for ($i = 1; $i <= 10; $i++) {
    echo "<li>$nombre × $i = " . $nombre * $i . '</li>';
}
echo '</ul>';
```

### Exercice C.3 : Choisir une note

`select-note.php` :

```php
<form>
    <label for="note">Note</label>
    <select id="note" name="note">
        <?php for ($note = 0; $note <= 20; $note += 0.5): ?>
            <option value="<?= $note ?>"><?= number_format($note, 1, ',', '') ?></option>
        <?php endfor; ?>
    </select>
</form>
```

La liste contient 41 options, de `0,0` à `20,0`. Un pas de `0.5` est représenté exactement en mémoire, ce qui évite les surprises : avec un pas de `0.1`, la dernière valeur pourrait ne pas être exactement `20`. Les élèves les plus avancés peuvent faire la boucle sur des entiers de 0 à 40 et diviser par 2.

### Exercice C.4 : Table de Pythagore

`pythagore.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Table de Pythagore</title>
    <style>
        table { border-collapse: collapse; }
        th, td { border: 1px solid #b0bec5; width: 2.5rem; height: 2.5rem; text-align: center; }
        th { background: #cfd8dc; }
        .carre { background: #ffe082; font-weight: bold; }
    </style>
</head>
<body>
    <table>
        <tr>
            <th>×</th>
            <?php for ($colonne = 1; $colonne <= 10; $colonne++): ?>
                <th><?= $colonne ?></th>
            <?php endfor; ?>
        </tr>
        <?php for ($ligne = 1; $ligne <= 10; $ligne++): ?>
            <tr>
                <th><?= $ligne ?></th>
                <?php for ($colonne = 1; $colonne <= 10; $colonne++): ?>
                    <?php if ($ligne === $colonne): ?>
                        <td class="carre"><?= $ligne * $colonne ?></td>
                    <?php else: ?>
                        <td><?= $ligne * $colonne ?></td>
                    <?php endif; ?>
                <?php endfor; ?>
            </tr>
        <?php endfor; ?>
    </table>
</body>
</html>
```

Variante plus courte pour la cellule : `<td<?= $ligne === $colonne ? ' class="carre"' : '' ?>>`. Elle évite de dupliquer la balise `<td>`, mais elle est moins lisible pour des débutants.

### Exercice C.5 : Remonter sa moyenne

`remonter.php` :

```php
<?php
$total = 10.5 + 9;
$nombreNotes = 2;
$noteVisee = 12;
$noteObtenue = 15;
$maximum = 50;

$moyenne = $total / $nombreNotes;
echo '<p>Moyenne de départ : ' . round($moyenne, 2) . '</p>';

$ajouts = 0;
while ($moyenne < $noteVisee && $ajouts < $maximum) {
    $total += $noteObtenue;
    $nombreNotes++;
    $ajouts++;
    $moyenne = $total / $nombreNotes;
    echo "<p>Après $ajouts note(s) de $noteObtenue : " . round($moyenne, 2) . '</p>';
}

if ($moyenne >= $noteVisee) {
    echo "<p>Il faut $ajouts notes de $noteObtenue pour atteindre $noteVisee de moyenne.</p>";
} else {
    echo "<p>Objectif impossible à atteindre en $maximum notes.</p>";
}
```

Résultats :

- note visée `12` : 2 notes de 15 ;
- note visée `14` : 9 notes de 15 (moyenne `14.05`) ;
- note obtenue `11` : la moyenne se rapproche de 11 sans jamais atteindre 12, et la protection arrête la boucle après 50 notes.

Le test final porte sur `$moyenne >= $noteVisee`, et non sur `$ajouts < $maximum` : si l'objectif est atteint exactement à la 50e note, c'est un succès.

### Exercice C.6 : Double six

`double-six.php` :

```php
<?php
// 1. Une seule expérience
$lancers = 0;
do {
    $de1 = random_int(1, 6);
    $de2 = random_int(1, 6);
    $lancers++;
} while (!($de1 === 6 && $de2 === 6));

echo "<p>Double six obtenu en $lancers lancers.</p>";

// 2. 100 expériences
$experiences = 100;
$totalLancers = 0;
$minimum = null;
$maximum = 0;

for ($e = 1; $e <= $experiences; $e++) {
    $lancers = 0;
    do {
        $de1 = random_int(1, 6);
        $de2 = random_int(1, 6);
        $lancers++;
    } while (!($de1 === 6 && $de2 === 6));

    $totalLancers += $lancers;
    if ($minimum === null || $lancers < $minimum) {
        $minimum = $lancers;
    }
    if ($lancers > $maximum) {
        $maximum = $lancers;
    }
}

echo '<p>Sur ' . $experiences . ' expériences : en moyenne ' . round($totalLancers / $experiences, 1)
    . " lancers, au minimum $minimum, au maximum $maximum.</p>";
```

`do … while` convient bien : il faut lancer les dés au moins une fois avant de tester. La moyenne observée tourne autour de 36 lancers (la probabilité d'un double six est de 1/36), avec de grands écarts d'une série à l'autre.

Le code de l'expérience est écrit deux fois : c'est un bon exemple à reprendre après la partie E, pour en faire une fonction `lancersJusquaDoubleSix(): int`.

---

## Partie D : Les tableaux

### Exercice D.1 : Les villes

`villes.php` :

```php
<?php
$villes = ['Paris', 'Toulouse', 'Lyon', 'Rennes'];
?>
<ul>
    <?php foreach ($villes as $ville): ?>
        <li><?= $ville ?></li>
    <?php endforeach; ?>
</ul>
<p>Nombre de villes : <?= count($villes) ?></p>

<?php
$villes[] = 'Marseille';
sort($villes);
?>
<ul>
    <?php foreach ($villes as $ville): ?>
        <li><?= $ville ?></li>
    <?php endforeach; ?>
</ul>
<p>Villes : <?= implode(', ', $villes) ?>.</p>
```

Erreur fréquente : `$villes = sort($villes);`, qui remplace le tableau par `true`. La boucle suivante provoque alors `foreach() argument must be of type array|object, true given`.

### Exercice D.2 : Fiche d'un élève

`fiche-eleve.php` :

```php
<?php
$eleve = [
    'student_id' => 3,
    'first_name' => 'Claire',
    'last_name' => 'Lemoine',
    'birth_date' => '2002-05-08',
    'average_grade' => 17.10,
    'email' => 'claire.lemoine@mail.com',
    'phone_number' => '0603040506',
    'city' => 'Lyon',
];
?>
<pre><?php print_r($eleve); ?></pre>

<p><?= "{$eleve['first_name']} {$eleve['last_name']} habite à {$eleve['city']}." ?></p>

<dl>
    <?php foreach ($eleve as $colonne => $valeur): ?>
        <dt><?= $colonne ?></dt>
        <dd><?= $valeur ?></dd>
    <?php endforeach; ?>
</dl>
```

`print_r()` affiche `17.1` pour `17.10`, comme `echo`.

### Exercice D.3 : Les notes de Claire

`notes-claire.php` :

```php
<?php
$notes = [16, 16, 18, 18, 17.5];

$nombreNotes = count($notes);
$moyenne = array_sum($notes) / $nombreNotes;

$notesAuMoins17 = 0;
foreach ($notes as $note) {
    if ($note >= 17) {
        $notesAuMoins17++;
    }
}
?>
<p>Notes : <?= implode(' · ', $notes) ?></p>
<ul>
    <li>Nombre de notes : <?= $nombreNotes ?></li>
    <li>Moyenne : <?= round($moyenne, 2) ?></li>
    <li>Meilleure note : <?= max($notes) ?></li>
    <li>Moins bonne note : <?= min($notes) ?></li>
    <li>Notes d'au moins 17 : <?= $notesAuMoins17 ?></li>
</ul>
```

Résultats : 5 notes, moyenne `17.1` (c'est la valeur stockée dans `average_grade` pour Claire), meilleure `18`, moins bonne `16`, 3 notes d'au moins 17.

### Exercice D.4 : Liste des élèves

`eleves.php` :

```php
<?php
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

$somme = 0;
$nombreAvecMoyenne = 0;
foreach ($eleves as $eleve) {
    if ($eleve['average_grade'] !== null) {
        $somme += $eleve['average_grade'];
        $nombreAvecMoyenne++;
    }
}
$moyenneClasse = $somme / $nombreAvecMoyenne;
?>
<table>
    <tr>
        <th>N°</th>
        <th>Prénom</th>
        <th>Nom</th>
        <th>Ville</th>
        <th>Moyenne</th>
    </tr>
    <?php foreach ($eleves as $eleve): ?>
        <tr>
            <td><?= $eleve['student_id'] ?></td>
            <td><?= $eleve['first_name'] ?></td>
            <td><?= $eleve['last_name'] ?></td>
            <td><?= $eleve['city'] ?></td>
            <td><?= $eleve['average_grade'] ?? '—' ?></td>
        </tr>
    <?php endforeach; ?>
</table>
<p>Nombre d'élèves : <?= count($eleves) ?></p>
<p>Moyenne de la classe : <?= round($moyenneClasse, 2) ?></p>
```

Moyenne de la classe : `13.97`, calculée sur 7 élèves. Diviser par `count($eleves)` (8) donnerait `12.22` : c'est l'erreur la plus fréquente. `average_grade ?? '—'` affiche le tiret pour Sébastien.

C'est le même calcul que `AVG(average_grade)` en SQL, qui ignore aussi les `NULL`.

### Exercice D.5 : Recherches dans la liste

`recherche.php` :

```php
<?php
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

$villeChoisie = 'Lyon';

// 1. Élèves d'une ville
$nombreDansLaVille = 0;
echo '<ul>';
foreach ($eleves as $eleve) {
    if ($eleve['city'] === $villeChoisie) {
        echo "<li>{$eleve['first_name']} {$eleve['last_name']}</li>";
        $nombreDansLaVille++;
    }
}
echo '</ul>';

if ($nombreDansLaVille === 0) {
    echo "<p>Aucun élève à $villeChoisie.</p>";
} else {
    echo "<p>$nombreDansLaVille élève(s) à $villeChoisie.</p>";
}

// 2. Meilleure moyenne
$meilleur = null;
foreach ($eleves as $eleve) {
    if ($eleve['average_grade'] === null) {
        continue;
    }
    if ($meilleur === null || $eleve['average_grade'] > $meilleur['average_grade']) {
        $meilleur = $eleve;
    }
}
echo "<p>Meilleure moyenne : {$meilleur['first_name']} {$meilleur['last_name']} ({$meilleur['average_grade']})</p>";

// 3. Nombre d'élèves par ville
$parVille = [];
foreach ($eleves as $eleve) {
    $ville = $eleve['city'];
    $parVille[$ville] = ($parVille[$ville] ?? 0) + 1;
}

echo '<ul>';
foreach ($parVille as $ville => $nombre) {
    echo "<li>$ville : $nombre</li>";
}
echo '</ul>';
```

Pour la meilleure moyenne, on garde l'élève entier dans `$meilleur`, et pas seulement sa moyenne : on a ainsi directement son nom. Autre solution acceptable : `max(array_column($eleves, 'average_grade'))`, puis une boucle pour retrouver l'élève qui a cette moyenne.

`($parVille[$ville] ?? 0) + 1` évite l'avertissement `Undefined array key` la première fois qu'une ville est rencontrée. C'est l'équivalent PHP d'un `GROUP BY city` avec `COUNT(*)`.

### Exercice D.6 : La date en français

`date-fr.php` :

```php
<?php
$jours = [1 => 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi', 'dimanche'];
$mois = [1 => 'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'];

$numeroJour = (int) date('j');
$jourDuMois = $numeroJour === 1 ? '1er' : $numeroJour;

echo '<p>Nous sommes le ' . $jours[(int) date('N')] . ' ' . $jourDuMois . ' '
    . $mois[(int) date('n')] . ' ' . date('Y') . '.</p>';
```

`[1 => 'lundi', 'mardi', …]` : la première clé est fixée à 1, les suivantes continuent automatiquement (2, 3…). Sans ce `1 =>`, il faudrait écrire `$jours[date('N') - 1]`. Les deux solutions sont correctes.

Les conversions `(int)` sont nécessaires : `date('N')` renvoie la chaîne `'2'`, et `$jours['2']` fonctionne (PHP convertit les clés qui sont des nombres écrits en chaîne), mais `$numeroJour === 1` serait toujours faux sans conversion.

### Exercice D.7 : Moyennes par matière

`matieres.php` :

```php
<?php
$notes = [
    ['subject_name' => 'Algèbre', 'grade' => 16.00, 'note_date' => '2024-11-12'],
    ['subject_name' => 'Calcul différentiel', 'grade' => 16.00, 'note_date' => '2025-02-24'],
    ['subject_name' => 'Algèbre', 'grade' => 18.00, 'note_date' => '2026-01-13'],
    ['subject_name' => 'Programmation', 'grade' => 18.00, 'note_date' => '2026-03-22'],
    ['subject_name' => 'Réseaux', 'grade' => 17.50, 'note_date' => '2026-05-30'],
];

// 1. Regroupement par matière
$parMatiere = [];
foreach ($notes as $note) {
    $parMatiere[$note['subject_name']][] = $note['grade'];
}

// 3. Tri par nom de matière (les clés)
ksort($parMatiere);
?>
<pre><?php print_r($parMatiere); ?></pre>

<table>
    <tr>
        <th>Matière</th>
        <th>Nombre de notes</th>
        <th>Moyenne</th>
    </tr>
    <?php foreach ($parMatiere as $matiere => $notesMatiere): ?>
        <tr>
            <td><?= $matiere ?></td>
            <td><?= count($notesMatiere) ?></td>
            <td><?= round(array_sum($notesMatiere) / count($notesMatiere), 2) ?></td>
        </tr>
    <?php endforeach; ?>
</table>
```

La ligne `$parMatiere[$note['subject_name']][] = $note['grade'];` est le cœur de l'exercice : elle crée la clé de la matière si elle n'existe pas, puis ajoute la note à la fin de son tableau. C'est le regroupement que fait `GROUP BY subject_name` en SQL.

Algèbre : 2 notes, moyenne 17. `ksort()` trie les clés octet par octet : une matière qui commencerait par une lettre accentuée (`Économie`) serait classée après `Z`.

---

## Partie E : Les fonctions, `include` et `require`

La correction présente l'état final du dossier `E`, après l'exercice E.6. Arborescence :

```
E/
├── includes/
│   ├── donnees.php
│   ├── fonctions.php
│   ├── footer.php
│   └── header.php
├── eleves.php
├── fonctions-test.php
├── index.php
├── notes.php
└── style.css
```

### Exercice E.1 : Premières fonctions

`fonctions-test.php` :

```php
<?php
function nomComplet(string $prenom, string $nom): string
{
    return $prenom . ' ' . mb_strtoupper($nom);
}

function estAdmis(?float $moyenne): bool
{
    return $moyenne !== null && $moyenne >= 10;
}

echo '<p>' . nomComplet('Claire', 'Lemoine') . ' : admise ? ' . (estAdmis(17.10) ? 'oui' : 'non') . '</p>';
echo '<p>' . nomComplet('David', 'Berger') . ' : admis ? ' . (estAdmis(9.75) ? 'oui' : 'non') . '</p>';
echo '<p>' . nomComplet('Sébastien', 'Vidal') . ' : admis ? ' . (estAdmis(null) ? 'oui' : 'non') . '</p>';
```

`return $moyenne !== null && $moyenne >= 10;` renvoie directement le résultat de la condition. Un `if` qui renvoie `true` ou `false` est correct aussi, mais plus long.

Les parenthèses autour du ternaire dans le `echo` sont nécessaires, pour la même raison que `??` en B.4.

### Exercice E.2 : Un en-tête et un pied de page communs

`includes/header.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title><?= $titre ?> · Scholar</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <nav>
        <a href="index.php">Accueil</a>
        <a href="eleves.php">Élèves</a>
        <a href="notes.php">Notes</a>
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

`index.php` :

```php
<?php
$titre = 'Accueil';
require __DIR__ . '/includes/header.php';
?>

<h1>Bienvenue sur le site de l'école Scholar</h1>
<p>Consultez la liste des élèves et leurs notes.</p>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

`style.css` :

```css
body {
    font-family: system-ui, sans-serif;
    margin: 0;
    color: #263238;
}

nav {
    display: flex;
    gap: 1.5rem;
    padding: 1rem 2rem;
    background: #4527a0;
}

nav a {
    color: #fff;
    text-decoration: none;
}

nav a:hover {
    text-decoration: underline;
}

main {
    padding: 1rem 2rem;
}

table {
    border-collapse: collapse;
}

th, td {
    border: 1px solid #cfd8dc;
    padding: 0.4rem 0.8rem;
    text-align: left;
}

footer {
    padding: 1rem 2rem;
    color: #607d8b;
    font-size: 0.85rem;
}
```

Points à surveiller :

- `$titre` doit être défini **avant** le `require` de l'en-tête, sinon `Warning: Undefined variable $titre` ;
- le lien vers `style.css` est relatif à la page affichée, pas au fichier `header.php` : il fonctionne parce que toutes les pages sont dans le même dossier que `style.css`. La question reviendra en partie III, avec des pages dans des sous-dossiers ;
- un élève qui ouvre `includes/header.php` directement dans le navigateur obtient une page incomplète et un avertissement sur `$titre` : ce n'est pas une page.

### Exercice E.3 : Un fichier de fonctions

`includes/fonctions.php` :

```php
<?php
function nomComplet(string $prenom, string $nom): string
{
    return $prenom . ' ' . mb_strtoupper($nom);
}

function estAdmis(?float $moyenne): bool
{
    return $moyenne !== null && $moyenne >= 10;
}

function calculerMoyenne(array $notes): ?float
{
    if (count($notes) === 0) {
        return null;
    }
    return array_sum($notes) / count($notes);
}

function formaterNote(?float $note): string
{
    if ($note === null) {
        return '—';
    }
    return number_format($note, 2, ',', ' ') . ' / 20';
}

function situation(?float $moyenne): string
{
    return match (true) {
        $moyenne === null => 'Pas encore de note',
        $moyenne >= 16 => 'Excellent',
        $moyenne >= 12 => 'Satisfaisant',
        $moyenne >= 10 => 'Fragile',
        default => 'En difficulté',
    };
}

function moyenneClasse(array $eleves): ?float
{
    $moyennes = [];
    foreach ($eleves as $eleve) {
        if ($eleve['average_grade'] !== null) {
            $moyennes[] = $eleve['average_grade'];
        }
    }
    return calculerMoyenne($moyennes);
}

function calculerAge(string $dateNaissance): int
{
    $age = (int) date('Y') - (int) substr($dateNaissance, 0, 4);

    // Anniversaire pas encore passé cette année : on retire un an
    if (date('m-d') < substr($dateNaissance, 5, 5)) {
        $age--;
    }
    return $age;
}

function genererTableau(array $lignes, array $colonnes): string
{
    $html = '<table><tr>';
    foreach ($colonnes as $titre) {
        $html .= "<th>$titre</th>";
    }
    $html .= '</tr>';

    foreach ($lignes as $ligne) {
        $html .= '<tr>';
        foreach ($colonnes as $cle => $titre) {
            $valeur = $ligne[$cle] ?? '—';
            $html .= "<td>$valeur</td>";
        }
        $html .= '</tr>';
    }

    $html .= '</table>';
    return $html;
}
```

Ce fichier contient aussi les fonctions des exercices E.4 à E.6.

`situation()` utilise `match (true)` ; le test `$moyenne === null` doit être la première branche, comme en B.1. `calculerMoyenne()` renvoie `null` pour un tableau vide : sans ce test, `count($notes)` vaudrait 0 et la division provoquerait une erreur `DivisionByZeroError`.

Si un élève inclut `fonctions.php` deux fois avec `require` (par exemple dans la page et dans `header.php`), il obtient `Cannot redeclare nomComplet()` : c'est le cas que `require_once` évite.

`notes.php` :

```php
<?php
require_once __DIR__ . '/includes/fonctions.php';

$notesClaire = [16, 16, 18, 18, 17.5];
$moyenne = calculerMoyenne($notesClaire);

$notes = [
    ['subject_name' => 'Algèbre', 'grade' => 16.00, 'note_date' => '2024-11-12'],
    ['subject_name' => 'Calcul différentiel', 'grade' => 16.00, 'note_date' => '2025-02-24'],
    ['subject_name' => 'Algèbre', 'grade' => 18.00, 'note_date' => '2026-01-13'],
    ['subject_name' => 'Programmation', 'grade' => 18.00, 'note_date' => '2026-03-22'],
    ['subject_name' => 'Réseaux', 'grade' => 17.50, 'note_date' => '2026-05-30'],
];

$titre = 'Notes';
require __DIR__ . '/includes/header.php';
?>

<h1>Notes de <?= nomComplet('Claire', 'Lemoine') ?></h1>

<ul>
    <?php foreach ($notesClaire as $note): ?>
        <li><?= formaterNote($note) ?></li>
    <?php endforeach; ?>
</ul>
<p>Moyenne : <?= formaterNote($moyenne) ?> · Situation : <?= situation($moyenne) ?></p>

<h2>Détail par matière</h2>
<?= genererTableau($notes, ['subject_name' => 'Matière', 'grade' => 'Note', 'note_date' => 'Date']) ?>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

### Exercice E.4 : La liste des élèves, en plusieurs fichiers

`includes/donnees.php` contient `<?php` suivi du tableau `$eleves` de l'exercice D.4, sans rien d'autre.


`eleves.php` :

```php
<?php
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/donnees.php';

$titre = 'Élèves';
require __DIR__ . '/includes/header.php';
?>

<h1>Liste des élèves</h1>

<table>
    <tr>
        <th>Nom complet</th>
        <th>Âge</th>
        <th>Ville</th>
        <th>Moyenne</th>
        <th>Situation</th>
    </tr>
    <?php foreach ($eleves as $eleve): ?>
        <tr>
            <td><?= nomComplet($eleve['first_name'], $eleve['last_name']) ?></td>
            <td><?= calculerAge($eleve['birth_date']) ?> ans</td>
            <td><?= $eleve['city'] ?></td>
            <td><?= formaterNote($eleve['average_grade']) ?></td>
            <td><?= situation($eleve['average_grade']) ?></td>
        </tr>
    <?php endforeach; ?>
</table>

<p>Moyenne de la classe : <?= formaterNote(moyenneClasse($eleves)) ?></p>

<h2>Version courte</h2>
<?= genererTableau($eleves, ['first_name' => 'Prénom', 'last_name' => 'Nom', 'city' => 'Ville']) ?>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

La page ne contient plus aucun calcul : elle inclut les données et les fonctions, puis affiche. En partie IV, `donnees.php` sera remplacé par une requête SQL, et le reste de la page ne changera presque pas.

`moyenneClasse()` réutilise `calculerMoyenne()` : une fonction peut en appeler une autre. Résultat : `13,97 / 20`.

### Exercice E.5 : L'âge exact

Voir `calculerAge()` dans `fonctions.php`. On compare les chaînes `date('m-d')` (par exemple `11-17`) et `substr($dateNaissance, 5, 5)` (par exemple `11-04`) : au format `MM-JJ`, l'ordre alphabétique des chaînes est aussi l'ordre chronologique, ce qui rend la comparaison avec `<` correcte.

Âges au 17/11/2026 : Alice 22, Bob 23, Claire 24, David 25, Noah 23, Paul 28, Théo 21, Sébastien 27.

Une solution avec les objets `DateTime` de PHP (`(new DateTime($dateNaissance))->diff(new DateTime())->y`) est plus courte, mais elle utilise des objets, vus en partie VI. On peut l'accepter d'un élève qui l'a trouvée dans la documentation.

### Exercice E.6 : Une fonction qui produit un tableau HTML

Voir `genererTableau()` dans `fonctions.php`, et ses deux utilisations dans `eleves.php` et `notes.php`.

La fonction construit le HTML dans une variable `$html` avec `.=`, et le renvoie : c'est la page qui l'affiche avec `<?= … ?>`. La double boucle parcourt les lignes, puis, pour chaque ligne, les colonnes demandées : les clés de `$colonnes` servent à lire la valeur, ses valeurs servent de titres.

`$ligne[$cle] ?? '—'` couvre à la fois les valeurs `null` et une clé absente.
