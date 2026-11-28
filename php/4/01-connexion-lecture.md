# Se connecter à MySQL et lire des données

Jusqu'ici, les données de vos pages étaient écrites dans un fichier PHP. Elles vont maintenant venir de la base `scholar`, celle du cours de base de données. Le tableau `$eleves` que vous écriviez à la main sera remplacé par le résultat d'une requête `SELECT`, et le reste de vos pages changera très peu.

## 1. PHP, PDO et MySQL

PHP et MySQL sont deux programmes distincts. Pour interroger la base, PHP ouvre une **connexion** au serveur MySQL, lui envoie des requêtes SQL, et reçoit les résultats.

PHP propose pour cela **PDO** (*PHP Data Objects*). PDO fonctionne de la même façon avec MySQL, PostgreSQL, SQLite et d'autres SGBD : seule la ligne de connexion change. Vous avez déjà vu un exemple de code PDO dans le cours de base de données.

![PHP interroge MySQL avec PDO](img/pdo-php-mysql.png "PHP interroge MySQL avec PDO"){ style="display: block; margin: 0 auto" }

### 1.1. Une première rencontre avec les objets

PDO s'utilise avec des **objets**, qui seront étudiés en plus tard. Pour l'instant, deux idées suffisent :

- `new PDO(…)` crée un objet qui représente la connexion, et on le range dans une variable, `$pdo` ;
- un objet possède ses propres fonctions, appelées **méthodes**, qu'on appelle avec une flèche `->` : `$pdo->query(…)` exécute une requête **avec** cette connexion.

```php
$resultat = $pdo->query('SELECT …');   // la méthode query() de l'objet $pdo
$lignes = $resultat->fetchAll();       // la méthode fetchAll() de l'objet $resultat
```

## 2. Avant de se connecter

Vérifiez dans phpMyAdmin que la base `scholar` est bien importée sur le serveur **MySQL** (et non MariaDB).

Pour se connecter, PHP a besoin de cinq informations :

| Information | Valeur avec WampServer |
|---|---|
| Hôte | `localhost` |
| Port | `3306` ou `3308`, selon votre installation (voir ci-dessous) |
| Nom de la base | `scholar` |
| Utilisateur | `root` |
| Mot de passe | vide par défaut |

**Le port.** WampServer installe MySQL et MariaDB. Celui des deux qui est le SGBD par défaut utilise le port `3306` ; si c'est MariaDB, MySQL utilise un autre port, en général `3308`. Le port de MySQL est indiqué dans le menu MySQL de WampServer, et sur la page de connexion de phpMyAdmin quand vous choisissez le serveur. Si le port est faux, PHP se connectera… à MariaDB, et ne trouvera pas la base `scholar`.

## 3. La connexion

### 3.1. Le code de connexion

```php
<?php
$pdo = new PDO(
    'mysql:host=localhost;port=3306;dbname=scholar;charset=utf8mb4',
    'root',
    '',
    [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]
);
```

Le premier paramètre est le **DSN** (*Data Source Name*) : il indique le type de base (`mysql:`), puis l'hôte, le port, le nom de la base et le jeu de caractères. `charset=utf8mb4` est indispensable : sans lui, les accents de `Sébastien` ou `Génétique` risquent d'arriver abîmés.

Les deux paramètres suivants sont l'utilisateur et le mot de passe. Le dernier est un tableau d'**options** :

| Option | Effet |
|---|---|
| `ATTR_ERRMODE => ERRMODE_EXCEPTION` | Une erreur SQL arrête le script avec un message clair (une **exception**), au lieu de passer inaperçue. C'est le comportement par défaut depuis PHP 8, on l'écrit pour qu'il soit visible |
| `ATTR_DEFAULT_FETCH_MODE => FETCH_ASSOC` | Chaque ligne de résultat arrive sous forme de **tableau associatif**, avec les noms des colonnes comme clés |
| `ATTR_EMULATE_PREPARES => false` | Les requêtes préparées sont réellement préparées par MySQL, et non imitées par PHP |

Les noms comme `PDO::FETCH_ASSOC` sont des **constantes** de PDO : on les écrit avec `PDO::` devant.

### 3.2. Un fichier de connexion unique

Toutes les pages ont besoin de la connexion. On place les informations dans `config.php`, et le code de connexion dans un fichier `includes/db.php` :

```php
<?php
// includes/config.php
const NOM_SITE = 'École Scholar';
const BASE_URL = '/php-cours/4-pdo/site/';

const DB_HOTE = 'localhost';
const DB_PORT = 3306;
const DB_NOM = 'scholar';
const DB_UTILISATEUR = 'root';
const DB_MOT_DE_PASSE = '';
```

```php
<?php
// includes/db.php
$pdo = new PDO(
    'mysql:host=' . DB_HOTE . ';port=' . DB_PORT . ';dbname=' . DB_NOM . ';charset=utf8mb4',
    DB_UTILISATEUR,
    DB_MOT_DE_PASSE,
    [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]
);
```

Chaque page inclut `config.php`, puis `db.php`, et dispose ensuite de `$pdo`. Le jour où le mot de passe change, un seul fichier est à modifier.

`config.php` contient maintenant un mot de passe. Dans un projet partagé avec Git, ce fichier ne doit pas être envoyé sur le dépôt : chaque poste a ses propres identifiants. On fournit à la place un fichier `config.example.php`, avec des valeurs vides, que chacun copie et complète.

### 3.3. Une connexion qui échoue : `try … catch`

Si MySQL est arrêté, ou si le mot de passe est faux, `new PDO(…)` lance une **exception** de type `PDOException`. Sans précaution, PHP affiche alors un message `Fatal error: Uncaught PDOException` qui contient des détails sur votre serveur.

Comme en JavaScript, `try … catch` permet d'intercepter une exception et de décider quoi faire :

```php
<?php
try {
    $pdo = new PDO(/* … */);
} catch (PDOException $e) {
    http_response_code(500);
    echo '<p>Le site est momentanément indisponible. Merci de réessayer plus tard.</p>';
    // En développement seulement, pour comprendre le problème :
    // echo $e->getMessage();
    exit;
}
```

- le bloc `try` contient le code qui peut échouer ;
- si une exception de type `PDOException` est lancée, PHP saute directement dans le bloc `catch`, et `$e` contient l'exception ;
- `$e->getMessage()` donne le message d'erreur. Il est utile pendant le développement, mais **ne doit jamais être affiché aux visiteurs** sur un site en ligne : il peut contenir le nom de l'utilisateur MySQL, le nom de la base ou une partie de la requête.

Messages fréquents de `getMessage()` :

| Message | Cause probable |
|---|---|
| `SQLSTATE[HY000] [2002] Aucune connexion n'a pu être établie…` | MySQL est arrêté, ou le port est faux |
| `SQLSTATE[HY000] [1045] Access denied for user 'root'@'localhost'` | Utilisateur ou mot de passe incorrect |
| `SQLSTATE[HY000] [1049] Unknown database 'scholar'` | La base n'existe pas sur ce serveur : mauvais port (MariaDB au lieu de MySQL) ou base non importée |

## 4. Lire des données

### 4.1. `query()` et `fetchAll()` : toutes les lignes

Pour une requête qui ne contient **aucune valeur venant du visiteur**, on utilise `query()` :

```php
<?php
$requete = $pdo->query('
    SELECT student_id, first_name, last_name, city, average_grade
    FROM student
    ORDER BY last_name, first_name
');
$eleves = $requete->fetchAll();
```

`fetchAll()` renvoie **toutes les lignes** du résultat dans un tableau indexé de tableaux associatifs : exactement la forme du tableau `$eleves` des parties précèdentes. Le code d'affichage que vous avez déjà écrit fonctionne sans changement :

```php
<?php foreach ($eleves as $eleve): ?>
    <tr>
        <td><?= e($eleve['first_name']) ?></td>
        <td><?= e($eleve['last_name']) ?></td>
        <td><?= e($eleve['city']) ?></td>
    </tr>
<?php endforeach; ?>
```

Si la requête ne trouve aucune ligne, `fetchAll()` renvoie un tableau vide `[]`.

### 4.2. `fetch()` : une seule ligne

`fetch()` renvoie la ligne **suivante** du résultat, sous forme de tableau associatif, ou `false` quand il n'y en a plus. On l'utilise quand la requête ne renvoie qu'une ligne :

```php
<?php
$requete = $pdo->query('SELECT first_name, last_name, average_grade FROM student ORDER BY average_grade DESC LIMIT 1');
$meilleur = $requete->fetch();

echo $meilleur['first_name'];   // Noah
```

### 4.3. `fetchColumn()` : une seule valeur

Pour une requête qui renvoie une seule valeur (un `COUNT`, un `AVG`…), `fetchColumn()` renvoie directement la première colonne de la première ligne :

```php
<?php
$nombreEleves = $pdo->query('SELECT COUNT(*) FROM student')->fetchColumn();
echo "$nombreEleves élèves";   // 42 élèves
```

On peut enchaîner les méthodes, comme ici, quand le résultat intermédiaire ne sert qu'une fois.

## 5. Les valeurs reçues de MySQL

| Type de la colonne dans MySQL | Valeur reçue en PHP | Exemple |
|---|---|---|
| `INT` | `int` | `13` |
| `DECIMAL` | **`string`** | `'14.83'` |
| `VARCHAR`, `TEXT` | `string` | `'Lyon'` |
| `DATE`, `DATETIME` | `string` | `'2003-09-07'` |
| `NULL` | `null` | `null` |

Les colonnes `DECIMAL`, comme `average_grade` ou `grade`, arrivent sous forme de **chaînes**, pour ne perdre aucune décimale. Pour un calcul ou une comparaison, convertissez-les : `(float) $eleve['average_grade']`. Pour un affichage, `number_format()` accepte directement la chaîne.

Les dates arrivent au format `AAAA-MM-JJ`.

## 6. Écrire de bonnes requêtes pour PHP

### 6.1. Nommer les colonnes, pas `SELECT *`

Listez les colonnes dont la page a besoin. La requête dit alors clairement ce que la page utilise, et elle ne transporte pas de données inutiles.

### 6.2. Des noms de colonnes uniques

Avec `FETCH_ASSOC`, les noms des colonnes deviennent les clés du tableau. Si deux colonnes du résultat portent le même nom, **la seconde écrase la première**. Dans une jointure, ou pour un calcul, donnez un nom à chaque colonne avec `AS` :

```php
<?php
$requete = $pdo->query('
    SELECT d.department_name, COUNT(sd.student_id) AS nombre_eleves
    FROM department AS d
    LEFT JOIN student_department AS sd ON sd.department_id = d.department_id
    GROUP BY d.department_id, d.department_name
    ORDER BY d.department_name
');
$departements = $requete->fetchAll();

foreach ($departements as $departement) {
    echo "{$departement['department_name']} : {$departement['nombre_eleves']} élève(s)<br>";
}
```

Sans `AS nombre_eleves`, la clé serait `COUNT(sd.student_id)`, difficile à écrire et à relire.

### 6.3. Pas de requête dans une boucle

Le cours de base de données a présenté le **problème N+1**. En PHP, il apparaît dès qu'on écrit une requête **à l'intérieur** d'une boucle :

```php
<?php
// À éviter : 1 requête pour les notes, puis 1 requête par note
$notes = $pdo->query('SELECT student_id, grade FROM note ORDER BY note_date DESC LIMIT 20')->fetchAll();

foreach ($notes as $note) {
    $eleve = $pdo->query('SELECT first_name FROM student WHERE student_id = ' . $note['student_id'])->fetch();
    echo $eleve['first_name'] . ' : ' . $note['grade'] . '<br>';
}
```

Ce code envoie 21 requêtes au serveur, et 1 001 pour afficher 1 000 notes. Une **jointure** obtient le même résultat en une seule requête :

```php
<?php
// Une seule requête
$notes = $pdo->query('
    SELECT s.first_name, n.grade
    FROM note AS n
    INNER JOIN student AS s ON s.student_id = n.student_id
    ORDER BY n.note_date DESC
    LIMIT 20
')->fetchAll();

foreach ($notes as $note) {
    echo $note['first_name'] . ' : ' . $note['grade'] . '<br>';
}
```

La règle : **une page qui affiche une liste fait une requête pour la liste, pas une requête par élément.**

(Le premier exemple a aussi un défaut de sécurité : une valeur est collée dans la requête par concaténation.)

**Pratiquons !!** Rdv au fichier `exercices.md`, partie A, niveaux 1 à 3.

---

© Vincent Chiofalo
