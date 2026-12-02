# Requêtes préparées et injection SQL

## 1. Le problème : coller une valeur dans une requête

La page `eleve.php?id=13` doit afficher l'élève dont l'identifiant est dans l'adresse. La première idée est de construire la requête en collant la valeur reçue :

```php
<?php
// NE PAS FAIRE
$id = $_GET['id'];
$requete = $pdo->query('SELECT first_name, last_name FROM student WHERE student_id = ' . $id);
```

Avec `?id=13`, la requête envoyée à MySQL est :

```sql
SELECT first_name, last_name FROM student WHERE student_id = 13
```

Tout fonctionne. Mais la valeur vient de l'adresse, et le visiteur peut y écrire **n'importe quoi**. Avec l'adresse `eleve.php?id=13 OR 1=1`, la requête devient :

```sql
SELECT first_name, last_name FROM student WHERE student_id = 13 OR 1=1
```

La condition est vraie pour toutes les lignes : la page reçoit les 42 élèves. Le visiteur n'a pas envoyé une **valeur**, il a modifié la **requête** elle-même.

### 1.1. L'injection SQL

Ce procédé s'appelle l'**injection SQL**. C'est l'une des failles les plus graves et les plus exploitées du web. En choisissant bien ce qu'il écrit, un attaquant peut :

- lire des données qui ne lui sont pas destinées, dans n'importe quelle table de la base (en ajoutant un `UNION SELECT` à la requête) : les emails des utilisateurs, leurs mots de passe hachés… ;
- contourner un formulaire de connexion, en rendant la condition sur le mot de passe toujours vraie ;
- selon les droits de l'utilisateur MySQL, modifier ou supprimer des données.

### 1.2. Même sans attaque, la requête casse

Un formulaire de recherche par nom construit sa requête par concaténation :

```php
<?php
// NE PAS FAIRE
$nom = $_GET['nom'];
$sql = "SELECT first_name, last_name FROM student WHERE last_name = '$nom'";
```

Avec le nom `N'Diaye`, élève n° 41 de la base, la requête devient :

```sql
SELECT first_name, last_name FROM student WHERE last_name = 'N'Diaye'
```

L'apostrophe de `N'Diaye` ferme la chaîne SQL trop tôt : MySQL reçoit `'N'` suivi de `Diaye'`, qu'il ne comprend pas, et répond par une erreur de syntaxe. Un élève qui existe bel et bien est introuvable. La cause est la même que pour l'injection : **la valeur est mélangée au code SQL**.

![Concaténation et requête préparée](img/requete-preparee.png "Concaténation et requête préparée"){ style="display: block; margin: 0 auto" }

## 2. La solution : les requêtes préparées

Une **requête préparée** sépare le code SQL des valeurs. La requête est envoyée d'abord, avec des emplacements vides, puis les valeurs sont envoyées à part. MySQL sait que ce qui arrive dans un emplacement est **une valeur**, jamais du code SQL.

### 2.1. Avec des points d'interrogation

```php
<?php
$requete = $pdo->prepare('SELECT first_name, last_name FROM student WHERE student_id = ?');
$requete->execute([$id]);
$eleve = $requete->fetch();
```

1. `prepare()` envoie la requête avec un **marqueur** `?` à la place de la valeur, et renvoie un objet qui représente la requête préparée ;
2. `execute()` envoie les valeurs, dans un tableau, dans l'ordre des `?` ;
3. `fetch()`, `fetchAll()` et `fetchColumn()` s'utilisent ensuite comme avec `query()`.

Avec `?id=13 OR 1=1`, MySQL reçoit la chaîne `'13 OR 1=1'` comme **une seule valeur** à comparer à `student_id` : le `OR` n'est plus du SQL, et la requête ne renverra jamais les 42 élèves. (MySQL convertit cette chaîne en nombre pour la comparer à un `INT`, et trouve l'élève 13 : c'est pourquoi on valide aussi l'identifiant avec `filter_var()`, qui refuse cette valeur.) Avec `N'Diaye`, MySQL cherche exactement le nom `N'Diaye`, apostrophe comprise, et le trouve.

Les marqueurs ne s'entourent **jamais** d'apostrophes : on écrit `WHERE last_name = ?`, pas `WHERE last_name = '?'`.

### 2.2. Avec des marqueurs nommés

Quand une requête a plusieurs valeurs, des marqueurs nommés, qui commencent par `:`, la rendent plus lisible :

```php
<?php
$requete = $pdo->prepare('
    SELECT first_name, last_name, average_grade
    FROM student
    WHERE city = :ville AND average_grade >= :moyenne_min
    ORDER BY average_grade DESC
');
$requete->execute([
    'ville' => $ville,
    'moyenne_min' => $moyenneMin,
]);
$eleves = $requete->fetchAll();
```

Les clés du tableau correspondent aux noms des marqueurs, sans les deux-points. On ne mélange pas les deux écritures dans une même requête.

Avec l'option `ATTR_EMULATE_PREPARES => false`, un même marqueur nommé ne peut pas apparaître deux fois dans une requête. Pour utiliser deux fois la même valeur, écrivez deux marqueurs (`:q1`, `:q2`) et donnez-leur la même valeur.

### 2.3. La règle

**Toute valeur qui vient de l'extérieur du code passe par un marqueur** : `$_GET`, `$_POST`, et plus tard les valeurs de session. Même une valeur déjà validée avec `filter_var()` : la requête préparée ne coûte rien, et elle protège aussi contre une validation oubliée ou incomplète.

`query()` reste réservé aux requêtes **entièrement écrites dans le code**, sans aucune variable.

## 3. Les cas courants

### 3.1. Afficher un élément par son identifiant

```php
<?php
$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);

$eleve = false;
if ($id !== false) {
    $requete = $pdo->prepare('
        SELECT student_id, first_name, last_name, birth_date, email, city, average_grade
        FROM student
        WHERE student_id = ?
    ');
    $requete->execute([$id]);
    $eleve = $requete->fetch();
}

if ($eleve === false) {
    pageIntrouvable("Cet élève n'existe pas.");
}
```

Quand aucune ligne ne correspond, `fetch()` renvoie **`false`** (et non `null`). C'est ainsi qu'on détecte un identifiant inconnu.

### 3.2. Une recherche avec `LIKE`

Les caractères `%` du `LIKE` font partie de la **valeur**, pas de la requête. On les ajoute en PHP :

```php
<?php
$requete = $pdo->prepare('
    SELECT student_id, first_name, last_name
    FROM student
    WHERE last_name LIKE ?
    ORDER BY last_name
');
$requete->execute(['%' . $q . '%']);
```

Avec les bases en `utf8mb4_0900_ai_ci`, la comparaison ignore déjà les majuscules et les accents : `lemo` trouve `Lemoine`, `sebastien` trouve `Sébastien`. Plus besoin de `mb_strtolower()`.

### 3.3. `LIMIT` et `OFFSET`

Les valeurs de `execute([…])` sont envoyées comme des **chaînes**. Pour `LIMIT` et `OFFSET`, qui attendent des entiers, on précise le type de chaque valeur avec `bindValue()`, avant d'appeler `execute()` sans paramètre :

```php
<?php
$parPage = 10;
$debut = ($page - 1) * $parPage;

$requete = $pdo->prepare('
    SELECT student_id, first_name, last_name, city
    FROM student
    ORDER BY last_name, first_name
    LIMIT :limite OFFSET :debut
');
$requete->bindValue('limite', $parPage, PDO::PARAM_INT);
$requete->bindValue('debut', $debut, PDO::PARAM_INT);
$requete->execute();
$eleves = $requete->fetchAll();
```

### 3.4. Une requête dont les conditions dépendent du formulaire

Un formulaire de recherche a souvent des critères facultatifs. On construit alors la liste des conditions **et** la liste des valeurs en même temps, et la requête ne contient que des marqueurs :

```php
<?php
$conditions = [];
$valeurs = [];

if ($q !== '') {
    $conditions[] = '(first_name LIKE ? OR last_name LIKE ?)';
    $valeurs[] = '%' . $q . '%';
    $valeurs[] = '%' . $q . '%';
}
if ($ville !== '') {
    $conditions[] = 'city = ?';
    $valeurs[] = $ville;
}

$sql = 'SELECT student_id, first_name, last_name, city FROM student';
if (count($conditions) > 0) {
    $sql .= ' WHERE ' . implode(' AND ', $conditions);
}
$sql .= ' ORDER BY last_name, first_name';

$requete = $pdo->prepare($sql);
$requete->execute($valeurs);
$eleves = $requete->fetchAll();
```

La requête est assemblée par concaténation, mais **seulement à partir de morceaux écrits dans le code**. Les valeurs du visiteur ne sont jamais collées : elles passent toutes par `execute()`.

## 4. Ce qu'un marqueur ne peut pas remplacer

Un marqueur remplace une **valeur**, et seulement une valeur. Il ne peut pas remplacer un nom de table, un nom de colonne, ni les mots `ASC` et `DESC`. Pour trier une liste selon la colonne choisie par le visiteur, on compare donc sa valeur à une **liste blanche**, avant de l'écrire dans la requête :

```php
<?php
$colonnesTriables = ['first_name', 'last_name', 'city', 'average_grade'];

$tri = $_GET['tri'] ?? 'last_name';
if (!in_array($tri, $colonnesTriables, true)) {
    $tri = 'last_name';
}
$ordre = ($_GET['ordre'] ?? '') === 'desc' ? 'DESC' : 'ASC';

// $tri et $ordre ne peuvent contenir que des valeurs écrites dans le code
$requete = $pdo->query("SELECT student_id, first_name, last_name, city, average_grade FROM student ORDER BY $tri $ordre");
```

## 5. Ranger les requêtes dans des fonctions

Les requêtes d'une page s'écrivent vite, et les mêmes reviennent d'une page à l'autre. On les range dans des fonctions, dans un fichier `includes/requetes.php`. La connexion `$pdo` est passée en paramètre, puisqu'une fonction ne voit pas les variables de la page :

```php
<?php
// includes/requetes.php
function trouverEleve(PDO $pdo, int $id): ?array
{
    $requete = $pdo->prepare('
        SELECT student_id, first_name, last_name, birth_date, email, phone_number, city, average_grade
        FROM student
        WHERE student_id = ?
    ');
    $requete->execute([$id]);
    $eleve = $requete->fetch();

    return $eleve === false ? null : $eleve;
}
```

```php
<?php
// eleve.php
$eleve = $id === false ? null : trouverEleve($pdo, $id);
```

La fonction `trouverEleve()` de la partie précèdente cherchait dans un tableau ; celle-ci interroge la base. Pour la page, rien ne change : elle reçoit un élève ou `null`. La partie suivante montrera comment regrouper ces fonctions dans des classes.

**Pratiquons !!** Rdv au fichier `exercices.md`, partie B, niveaux 1 à 3.

---

© Vincent Chiofalo
