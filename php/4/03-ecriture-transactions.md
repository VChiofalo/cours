# Écrire dans la base, gérer les erreurs SQL, utiliser les transactions

## 1. Ajouter une ligne : `INSERT`

Une requête d'écriture s'écrit exactement comme une requête de lecture préparée : des marqueurs pour les valeurs, puis `execute()`.

```php
<?php
$requete = $pdo->prepare('
    INSERT INTO note (student_id, subject_id, grade, note_date)
    VALUES (:student_id, :subject_id, :grade, :note_date)
');
$requete->execute([
    'student_id' => $studentId,
    'subject_id' => $subjectId,
    'grade' => $grade,
    'note_date' => $noteDate,
]);

$idNote = (int) $pdo->lastInsertId();
```

`lastInsertId()` renvoie la valeur `AUTO_INCREMENT` attribuée à la ligne qui vient d'être insérée. Elle est renvoyée sous forme de chaîne : on la convertit avec `(int)`. On l'utilise par exemple pour rediriger vers la page du nouvel élément.

### 1.1. Une valeur `NULL`

Pour enregistrer `NULL`, on passe la valeur PHP `null` au marqueur. Un champ de formulaire facultatif laissé vide arrive comme une chaîne vide `''` : il faut la convertir, sinon la base enregistre une chaîne vide et non une absence de valeur.

```php
<?php
$email = trim($_POST['email'] ?? '');
$email = $email === '' ? null : $email;   // champ vide → NULL dans la base
```

C'est l'équivalent PHP du `NULLIF(…, '')` vu dans le cours de base de données.

### 1.2. Enregistrer dans le schéma POST, redirection, GET

Le traitement d'un formulaire d'ajout reprend la démarche du dossier précédent : récupérer, nettoyer, vérifier, puis **enregistrer et rediriger**.

```php
<?php
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // … récupération et vérifications, qui remplissent $erreurs

    if (count($erreurs) === 0) {
        $requete = $pdo->prepare('INSERT INTO note (student_id, subject_id, grade, note_date) VALUES (?, ?, ?, ?)');
        $requete->execute([$studentId, $subjectId, $grade, $noteDate]);

        rediriger('admin/ajouter-note.php?succes=1');
    }
}
```

## 2. Modifier et supprimer : `UPDATE` et `DELETE`

```php
<?php
$requete = $pdo->prepare('UPDATE student SET email = ?, phone_number = ?, city = ? WHERE student_id = ?');
$requete->execute([$email, $telephone, $ville, $id]);
```

```php
<?php
$requete = $pdo->prepare('DELETE FROM note WHERE note_id = ?');
$requete->execute([$idNote]);
```

**N'oubliez jamais le `WHERE`.** Une requête `UPDATE student SET city = ?` sans condition modifie tous les élèves, sans message d'erreur.

### 2.1. `rowCount()` : combien de lignes ont changé

Après un `INSERT`, un `UPDATE` ou un `DELETE`, `rowCount()` renvoie le nombre de lignes concernées :

```php
<?php
$requete->execute([$idNote]);

if ($requete->rowCount() === 0) {
    // aucune note n'avait cet identifiant
}
```

Avec MySQL, un `UPDATE` qui remet exactement les mêmes valeurs compte `0` ligne modifiée : `0` ne signifie donc pas toujours que la ligne n'existe pas. `rowCount()` n'est pas fiable pour un `SELECT` : pour compter des lignes, utilisez `COUNT(*)` ou `count($lignes)`.

### 2.2. Supprimer : toujours en `POST`, avec confirmation

Une suppression **modifie** la base : elle se fait en `POST`, jamais par un simple lien. Un lien `supprimer.php?id=13` peut être déclenché sans le vouloir : un clic accidentel, un navigateur qui précharge les liens d'une page, un lien piégé envoyé par quelqu'un d'autre.

On utilise un petit formulaire, avec l'identifiant dans un champ caché :

```php
<form method="post" action="<?= BASE_URL ?>admin/supprimer-note.php">
    <input type="hidden" name="note_id" value="<?= $note['note_id'] ?>">
    <button type="submit">Supprimer</button>
</form>
```

Un champ `hidden` n'est pas affiché, mais il est envoyé avec le formulaire. Comme toute donnée reçue, sa valeur peut être modifiée par le visiteur : elle se valide et passe par un marqueur.

Pour une suppression importante, affichez d'abord une page de confirmation qui dit clairement ce qui va disparaître.

### 2.3. Attention aux cascades

Dans la base `scholar`, toutes les clés étrangères sont en `ON DELETE CASCADE`. Supprimer un élève supprime donc **aussi toutes ses notes et ses inscriptions**, sans erreur ni avertissement. La page de confirmation est l'endroit où le dire : « Cet élève a 5 notes et 2 inscriptions, qui seront supprimées avec lui. »

## 3. Les erreurs SQL

### 3.1. L'exception `PDOException`

Avec `ERRMODE_EXCEPTION`, une requête refusée par MySQL lance une `PDOException`. Les erreurs vues dans le cours de base de données (partie 3) arrivent donc dans votre programme. On les intercepte avec `try … catch`, et on lit le **code d'erreur MySQL** dans `$e->errorInfo[1]` :

| Code | Signification | Exemple dans `scholar` |
|---|---|---|
| `1062` | Valeur en double sur une clé primaire ou une contrainte `UNIQUE` | Inscrire deux fois un élève dans le même département (clé primaire de `student_department`) |
| `1452` | La clé étrangère désigne une ligne qui n'existe pas | Ajouter une note pour l'élève n° 999 |
| `1451` | Suppression ou modification refusée par une clé étrangère `RESTRICT` | Aucun cas dans `scholar`, où tout est en `CASCADE` ; vous le rencontrerez dans la base de votre projet |
| `1048` | Valeur `NULL` dans une colonne `NOT NULL` | Une note sans date |

```php
<?php
try {
    $requete = $pdo->prepare('INSERT INTO student_department (student_id, department_id, enrollment_date) VALUES (?, ?, ?)');
    $requete->execute([$studentId, $departmentId, date('Y-m-d')]);
    rediriger('admin/inscrire.php?succes=1');
} catch (PDOException $e) {
    if ($e->errorInfo[1] === 1062) {
        $erreurs['department_id'] = 'Cet élève est déjà inscrit dans ce département.';
    } else {
        throw $e;
    }
}
```

- `$e->errorInfo` est un tableau : `[0]` contient le code SQLSTATE (`23000` pour toutes les violations de contrainte), `[1]` le code propre à MySQL, `[2]` le message ;
- seul le cas **prévu** est transformé en message pour le visiteur. Pour toute autre erreur, `throw $e;` relance l'exception : elle n'est pas cachée, et le développeur la voit.

### 3.2. Vérifier avant, ou intercepter après ?

Pour un message clair, on peut **vérifier avant** d'écrire, par une requête `SELECT` : « cet élève existe-t-il ? », « est-il déjà inscrit ? ». C'est ce que vous faisiez en partie III avec les tableaux.

Cette vérification ne suffit pas toujours : entre le `SELECT` et l'`INSERT`, un autre utilisateur peut avoir fait la même inscription. La contrainte de la base reste la seule garantie absolue. Les deux se complètent : la vérification préalable donne un message précis dans le cas courant, le `catch` protège dans le cas rare.

### 3.3. Ne jamais afficher le message brut

`$e->getMessage()` contient des noms de tables, de colonnes, parfois des valeurs. Il est précieux pendant le développement, mais ne doit jamais être affiché aux visiteurs d'un site en ligne.

## 4. Les transactions

### 4.1. Le besoin

Dans `scholar`, la moyenne de chaque élève est stockée dans `student.average_grade`. Ajouter une note demande donc **deux** écritures :

1. `INSERT` de la note dans `note` ;
2. `UPDATE` de `average_grade` dans `student`.

Si la seconde échoue, la base contient une note que la moyenne ne prend pas en compte : les données sont incohérentes. Il faut que les deux requêtes réussissent ensemble, ou qu'aucune ne soit appliquée. C'est le rôle d'une **transaction**, vue dans le cours de base de données (propriétés ACID).

### 4.2. En PHP

| SQL | PDO |
|---|---|
| `START TRANSACTION` | `$pdo->beginTransaction()` |
| `COMMIT` | `$pdo->commit()` |
| `ROLLBACK` | `$pdo->rollBack()` |

```php
<?php
$pdo->beginTransaction();
try {
    $requete = $pdo->prepare('INSERT INTO note (student_id, subject_id, grade, note_date) VALUES (?, ?, ?, ?)');
    $requete->execute([$studentId, $subjectId, $grade, $noteDate]);

    $requete = $pdo->prepare('
        UPDATE student
        SET average_grade = (SELECT ROUND(AVG(grade), 2) FROM note WHERE student_id = ?)
        WHERE student_id = ?
    ');
    $requete->execute([$studentId, $studentId]);

    $pdo->commit();
} catch (PDOException $e) {
    $pdo->rollBack();
    throw $e;
}

rediriger('admin/ajouter-note.php?succes=1');
```

- tout ce qui suit `beginTransaction()` reste provisoire, et invisible pour les autres connexions ;
- `commit()` valide toutes les écritures d'un coup ;
- si une requête lance une exception, l'exécution saute dans le `catch`, et `rollBack()` annule tout ce qui a été fait depuis `beginTransaction()`. Ici, l'exception est ensuite relancée : l'erreur reste visible pour le développeur.

La moyenne est recalculée par MySQL à partir de toutes les notes de l'élève, et non en PHP : c'est plus simple, et toujours juste, même si une note a été supprimée entre-temps.

### 4.3. Plusieurs écritures qui dépendent l'une de l'autre

Une transaction sert aussi quand une écriture a besoin du résultat d'une autre. Créer un élève et l'inscrire dans un département :

```php
<?php
$pdo->beginTransaction();
try {
    $requete = $pdo->prepare('INSERT INTO student (first_name, last_name, birth_date, email, city) VALUES (?, ?, ?, ?, ?)');
    $requete->execute([$prenom, $nom, $dateNaissance, $email, $ville]);
    $idEleve = (int) $pdo->lastInsertId();

    $requete = $pdo->prepare('INSERT INTO student_department (student_id, department_id, enrollment_date) VALUES (?, ?, ?)');
    $requete->execute([$idEleve, $departmentId, date('Y-m-d')]);

    $pdo->commit();
} catch (PDOException $e) {
    $pdo->rollBack();
    throw $e;
}
```

Si l'inscription échoue (département inexistant, erreur `1452`), l'élève n'est pas créé non plus.

### 4.4. Lire puis écrire sans se faire doubler : `SELECT … FOR UPDATE`

Certaines écritures dépendent d'une valeur lue juste avant : réserver une place quand le nombre de places est limité, par exemple. Entre la lecture et l'écriture, une autre connexion peut lire la même valeur et prendre la même place.

Le cours de base de données (partie 7) a présenté la solution : dans une transaction, `SELECT … FOR UPDATE` **verrouille** les lignes lues jusqu'au `commit()` ou au `rollBack()`. Une autre connexion qui veut les lire avec `FOR UPDATE` attend son tour. En PHP, la décision se prend dans le code, **entre** la lecture et l'écriture, à l'intérieur de la transaction :

```php
<?php
$pdo->beginTransaction();
try {
    // 1. Lire en verrouillant
    $requete = $pdo->prepare('SELECT … FROM … WHERE … FOR UPDATE');
    $requete->execute([/* … */]);
    $ligne = $requete->fetch();

    // 2. Décider en PHP, à partir de la valeur lue
    // 3. Écrire en conséquence

    $pdo->commit();
} catch (PDOException $e) {
    $pdo->rollBack();
    throw $e;
}
```

**Pratiquons !!** Rdv au fichier `exercices.md`, partie C, niveaux 1 à 3.

---

© Vincent Chiofalo
