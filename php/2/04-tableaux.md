# Les tableaux

Un tableau range plusieurs valeurs dans une seule variable. C'est la structure la plus utilisée en PHP : les données d'un formulaire, une ligne de résultat d'une requête SQL et la liste complète des lignes d'un résultat sont tous des tableaux.

PHP a un seul type `array`, qui sert à deux usages :

- le tableau **indexé**, où chaque valeur a un numéro (comme les tableaux de JavaScript) ;
- le tableau **associatif**, où chaque valeur a un nom (proche des objets de JavaScript).

## 1. Les tableaux indexés

### 1.1. Créer et lire

```php
<?php
$villes = ['Paris', 'Lyon', 'Toulouse'];

echo $villes[0];   // Paris
echo $villes[2];   // Toulouse
```

Les éléments sont numérotés à partir de **0**. Le numéro d'un élément s'appelle son **indice**.

Lire un indice qui n'existe pas provoque un avertissement, et renvoie `null` :

```
Warning: Undefined array key 5 in … on line 4
```

### 1.2. Ajouter, modifier, compter

```php
<?php
$villes = ['Paris', 'Lyon', 'Toulouse'];

$villes[] = 'Rennes';      // ajout à la fin
$villes[1] = 'Marseille';  // modification de l'élément d'indice 1

echo count($villes);       // 4
```

Les crochets vides `[]` ajoutent un élément à la fin du tableau, avec l'indice suivant.

### 1.3. Afficher un tableau pour le vérifier

`echo` ne sait pas afficher un tableau : `echo $villes;` affiche seulement le mot `Array`, avec un avertissement. Pour voir le contenu d'un tableau pendant le développement, utilisez `print_r()` ou `var_dump()`, à l'intérieur d'une balise `<pre>` qui conserve les retours à la ligne :

```php
<pre><?php print_r($villes); ?></pre>
```

```
Array
(
    [0] => Paris
    [1] => Marseille
    [2] => Toulouse
    [3] => Rennes
)
```

`print_r()` est plus lisible, `var_dump()` donne en plus le type de chaque valeur.

## 2. Les tableaux associatifs

Dans un tableau associatif, chaque valeur est rangée sous un nom, appelé **clé**. La clé et la valeur sont reliées par `=>` :

```php
<?php
$eleve = [
    'first_name' => 'Alice',
    'last_name' => 'Dupont',
    'city' => 'Paris',
    'average_grade' => 14.83,
    'email' => 'alice.dupont@mail.com',
];

echo $eleve['first_name'];   // Alice
```

Ce tableau ressemble beaucoup à une ligne de la table `student` de la base `scholar` : les clés jouent le rôle des colonnes. Ce n'est pas un hasard. Chaque ligne lue dans la base arrivera dans votre programme sous cette forme exacte, avec les noms des colonnes comme clés.

La virgule après le dernier élément est facultative. Elle facilite l'ajout d'une ligne : prenez l'habitude de la mettre quand le tableau est écrit sur plusieurs lignes.

### 2.1. Ajouter, modifier, supprimer

```php
<?php
$eleve['phone_number'] = '0601020304';   // la clé n'existe pas : elle est ajoutée
$eleve['city'] = 'Lyon';                 // la clé existe : la valeur est remplacée
unset($eleve['email']);                  // la clé et sa valeur sont supprimées
```

### 2.2. Vérifier qu'une clé existe

| Fonction | Vraie si… |
|---|---|
| `isset($eleve['email'])` | la clé existe **et** sa valeur n'est pas `null` |
| `array_key_exists('email', $eleve)` | la clé existe, même avec la valeur `null` |

Dans la plupart des cas, `isset()` ou l'opérateur `??` suffisent :

```php
echo $eleve['email'] ?? 'Pas d\'adresse email';
```

### 2.3. Un tableau associatif dans une chaîne

Pour insérer la valeur d'un tableau dans une chaîne entre guillemets, entourez-la d'accolades :

```php
echo "Bienvenue {$eleve['first_name']} {$eleve['last_name']} !";
```

Sans les accolades, les apostrophes de la clé provoquent une erreur de syntaxe.

## 3. Parcourir un tableau : `foreach`

`foreach` passe sur chaque élément d'un tableau, du premier au dernier. Il n'y a ni compteur à gérer ni risque de dépasser la fin du tableau.

### 3.1. Les valeurs seulement

```php
<?php
$villes = ['Paris', 'Lyon', 'Toulouse', 'Rennes'];

foreach ($villes as $ville) {
    echo "<li>$ville</li>";
}
```

À chaque passage, `$ville` contient l'élément suivant. On lit la ligne « pour chaque élément de `$villes`, appelé `$ville` » : le tableau a un nom au pluriel, l'élément le même nom au singulier.

### 3.2. Les clés et les valeurs

```php
<?php
foreach ($eleve as $cle => $valeur) {
    echo "$cle : $valeur<br>";
}
```

```
first_name : Alice
last_name : Dupont
city : Paris
average_grade : 14.83
email : alice.dupont@mail.com
```

### 3.3. `foreach` dans le HTML

La syntaxe alternative existe aussi : `foreach (…):` … `endforeach;`.

```php
<ul>
    <?php foreach ($villes as $ville): ?>
        <li><?= $ville ?></li>
    <?php endforeach; ?>
</ul>
```

## 4. Les tableaux de tableaux

Un élément de tableau peut lui-même être un tableau. La forme la plus courante est un tableau **indexé** de tableaux **associatifs** : une liste d'enregistrements qui ont tous les mêmes clés.

```php
<?php
$eleves = [
    ['first_name' => 'Alice', 'last_name' => 'Dupont', 'city' => 'Paris', 'average_grade' => 14.83],
    ['first_name' => 'Bob', 'last_name' => 'Martin', 'city' => 'Toulouse', 'average_grade' => 12.35],
    ['first_name' => 'Claire', 'last_name' => 'Lemoine', 'city' => 'Lyon', 'average_grade' => 17.10],
];
```

C'est exactement la forme que prendra le résultat complet d'une requête `SELECT`: une ligne de la table devient un tableau associatif, et l'ensemble des lignes forme un tableau indexé.

![Le résultat d'une requête et le tableau de tableaux correspondant](img/tableau-de-tableaux.png "Le résultat d'une requête et le tableau de tableaux correspondant"){ style="display: block; margin: 0 auto" }

On accède à une valeur avec deux paires de crochets : le numéro de la ligne, puis le nom de la colonne.

```php
echo $eleves[1]['first_name'];   // Bob
```

Le plus souvent, on parcourt les lignes avec `foreach` pour produire un tableau HTML :

```php
<table>
    <tr>
        <th>Prénom</th>
        <th>Nom</th>
        <th>Ville</th>
        <th>Moyenne</th>
    </tr>
    <?php foreach ($eleves as $eleve): ?>
        <tr>
            <td><?= $eleve['first_name'] ?></td>
            <td><?= $eleve['last_name'] ?></td>
            <td><?= $eleve['city'] ?></td>
            <td><?= $eleve['average_grade'] ?></td>
        </tr>
    <?php endforeach; ?>
</table>
```

Ce schéma, une boucle `foreach` sur des lignes et une cellule par colonne, est celui de presque toutes les pages de liste que vous écrirez.

## 5. Fonctions utiles sur les tableaux

| Fonction | Rôle | Exemple | Résultat |
|---|---|---|---|
| `count()` | Nombre d'éléments | `count($villes)` | `4` |
| `in_array()` | La valeur est-elle présente ? | `in_array('Lyon', $villes)` | `true` |
| `array_sum()` | Somme des valeurs | `array_sum([15, 14, 15.5])` | `44.5` |
| `max()`, `min()` | Plus grande, plus petite valeur | `max([15, 14, 15.5])` | `15.5` |
| `implode()` | Assemble les valeurs en une chaîne | `implode(', ', $villes)` | `Paris, Lyon, Toulouse, Rennes` |
| `explode()` | Découpe une chaîne en tableau | `explode('-', '2004-11-04')` | `['2004', '11', '04']` |
| `array_column()` | Extrait une colonne d'un tableau de tableaux | `array_column($eleves, 'city')` | `['Paris', 'Toulouse', 'Lyon']` |
| `array_keys()` | Liste des clés | `array_keys($eleve)` | `['first_name', 'last_name', …]` |

### 5.1. Trier un tableau

| Fonction | Tri |
|---|---|
| `sort()` / `rsort()` | Par valeur, croissant / décroissant. Les clés sont renumérotées |
| `asort()` / `arsort()` | Par valeur, croissant / décroissant. Chaque valeur garde sa clé |
| `ksort()` / `krsort()` | Par clé, croissant / décroissant |

Attention : ces fonctions **modifient le tableau** qu'on leur donne, et renvoient seulement `true`. N'écrivez pas `$villes = sort($villes);` : `$villes` contiendrait alors `true`.

```php
<?php
$villes = ['Toulouse', 'Paris', 'Lyon'];
sort($villes);
print_r($villes);   // Lyon, Paris, Toulouse
```

La liste complète se trouve dans la documentation : <https://www.php.net/manual/fr/ref.array.php>.

**Pratiquons !!** Rdv au fichier `exercices.md`, Partie 04, niveaux 1 à 3.

---

© Vincent Chiofalo
