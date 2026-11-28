# Partie IV : Corrections des exercices

**Tests.** Je n'avais pas de serveur MySQL à disposition. Les corrections ont donc été exécutées avec PHP 8.3 sur une copie SQLite de la base `scholar`, avec un serveur PHP local, en `GET` et en `POST` : lectures, recherche, pagination, ajouts, modifications, suppressions en cascade, et annulation d'une transaction. Les points propres à MySQL n'ont pas pu être exécutés et sont à vérifier sur WampServer :

- la requête `SELECT VERSION()` ;
- les codes d'erreur `1062` et `1452`. Leur traitement a été testé avec le code d'erreur équivalent de SQLite ;
- la recherche insensible aux accents (`sebastien` → `Sébastien`), qui repose sur la collation `utf8mb4_0900_ai_ci`.

Avec MySQL, les colonnes `DECIMAL` arrivent avec leurs zéros (`'17.00'`) ; les affichages bruts des exercices de la partie A montrent donc `17.00` là où le test SQLite affichait `17`.

Les identifiants de la correction sont ceux de `config.php` (`root`, mot de passe vide, port `3306`) : à adapter au port de MySQL sur les postes.

---

## Partie A : Se connecter à MySQL et lire des données

Les pages des dossiers `A` et `B` incluent `config.php` et `db.php` du site (exercice A.4). Avant d'avoir fait A.4, un élève peut écrire la connexion directement dans chaque page.


### Exercice A.1 : Tester la connexion

`A/connexion.php` :

```php
<?php
require_once __DIR__ . '/../site/includes/config.php';

try {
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
} catch (PDOException $e) {
    http_response_code(500);
    echo '<p>Le site est momentanément indisponible. Merci de réessayer plus tard.</p>';
    // Pendant le développement seulement :
    // echo '<p>' . $e->getMessage() . '</p>';
    exit;
}

$version = $pdo->query('SELECT VERSION()')->fetchColumn();
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Test de connexion</title>
</head>
<body>
    <p>Connexion réussie à MySQL <?= htmlspecialchars($version) ?></p>
</body>
</html>
```

Messages attendus dans `notes.txt` (le texte exact dépend de la version de MySQL et de la langue de Windows) :

| Erreur provoquée | Message |
|---|---|
| Mot de passe incorrect | `SQLSTATE[HY000] [1045] Access denied for user 'root'@'localhost' (using password: YES)` |
| Port où rien ne répond | `SQLSTATE[HY000] [2002] Aucune connexion n'a pu être établie car l'ordinateur cible l'a expressément refusée` |
| Port de MariaDB | `SQLSTATE[HY000] [1049] Unknown database 'scholar'` si la base n'a été importée que dans MySQL. Si une base `scholar` existe aussi dans MariaDB, la connexion réussit, et `SELECT VERSION()` affiche une version de MariaDB |
| Base `scolar` | `SQLSTATE[HY000] [1049] Unknown database 'scolar'` |

Le cas du port de MariaDB est le plus trompeur : le message parle d'une base inconnue alors qu'elle est bien visible dans phpMyAdmin, ou la connexion réussit avec le mauvais serveur. `SELECT VERSION()` permet de le repérer immédiatement.

### Exercice A.2 : Les départements

`A/departements.php` :

```php
<?php
require_once __DIR__ . '/../site/includes/config.php';
require_once __DIR__ . '/../site/includes/db.php';

$departements = $pdo->query('SELECT department_name FROM department ORDER BY department_name')->fetchAll();

$nombreDepartements = $pdo->query('SELECT COUNT(*) FROM department')->fetchColumn();
$nombreMatieres = $pdo->query('SELECT COUNT(*) FROM subject')->fetchColumn();
$nombreEleves = $pdo->query('SELECT COUNT(*) FROM student')->fetchColumn();
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Départements</title>
</head>
<body>
    <h1>Départements</h1>
    <ul>
        <?php foreach ($departements as $departement): ?>
            <li><?= htmlspecialchars($departement['department_name']) ?></li>
        <?php endforeach; ?>
    </ul>
    <p><?= $nombreDepartements ?> départements, <?= $nombreMatieres ?> matières, <?= $nombreEleves ?> élèves.</p>
</body>
</html>
```

`fetchColumn()` renvoie le nombre sous forme d'entier avec MySQL 8 et PHP 8.1 ou plus ; l'afficher directement ne pose aucun problème. Les noms viennent de la base : ils passent par `htmlspecialchars()`.

### Exercice A.3 : Matières et inscriptions

`A/matieres.php` :

```php
<?php
require_once __DIR__ . '/../site/includes/config.php';
require_once __DIR__ . '/../site/includes/db.php';

$matieres = $pdo->query('
    SELECT s.subject_name, d.department_name
    FROM subject AS s
    INNER JOIN department AS d ON d.department_id = s.department_id
    ORDER BY d.department_name, s.subject_name
')->fetchAll();

$inscriptions = $pdo->query('
    SELECT d.department_name, COUNT(sd.student_id) AS nombre_eleves
    FROM department AS d
    LEFT JOIN student_department AS sd ON sd.department_id = d.department_id
    GROUP BY d.department_id, d.department_name
    ORDER BY nombre_eleves DESC, d.department_name
')->fetchAll();
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Matières et inscriptions</title>
</head>
<body>
    <h1>Matières</h1>
    <table>
        <tr>
            <th>Département</th>
            <th>Matière</th>
        </tr>
        <?php foreach ($matieres as $matiere): ?>
            <tr>
                <td><?= htmlspecialchars($matiere['department_name']) ?></td>
                <td><?= htmlspecialchars($matiere['subject_name']) ?></td>
            </tr>
        <?php endforeach; ?>
    </table>

    <h1>Élèves inscrits par département</h1>
    <table>
        <tr>
            <th>Département</th>
            <th>Élèves inscrits</th>
        </tr>
        <?php foreach ($inscriptions as $ligne): ?>
            <tr>
                <td><?= htmlspecialchars($ligne['department_name']) ?></td>
                <td><?= $ligne['nombre_eleves'] ?></td>
            </tr>
        <?php endforeach; ?>
    </table>
</body>
</html>
```

Résultat du second tableau : Informatique 12, Mathématiques 11, Biologie 10, Chimie 8, Physique 0.

Erreurs fréquentes :

- `INNER JOIN` au lieu de `LEFT JOIN` : Physique disparaît ;
- `COUNT(*)` au lieu de `COUNT(sd.student_id)` : Physique affiche `1`, car la ligne produite par le `LEFT JOIN` est comptée ;
- l'alias `AS nombre_eleves` oublié : la clé du tableau devient `COUNT(sd.student_id)`.

### Exercice A.4 : Le site passe à la base de données

`includes/config.php` :

```php
<?php
const NOM_SITE = 'École Scholar';

// Adresse de la racine du site, depuis http://localhost
const BASE_URL = '/php-cours/4-pdo/site/';

// Connexion à la base de données
const DB_HOTE = 'localhost';
const DB_PORT = 3306;
const DB_NOM = 'scholar';
const DB_UTILISATEUR = 'root';
const DB_MOT_DE_PASSE = '';
```

`includes/db.php` :

```php
<?php
try {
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
} catch (PDOException $e) {
    http_response_code(500);
    echo '<p>Le site est momentanément indisponible. Merci de réessayer plus tard.</p>';
    exit;
}
```

Les versions de `index.php`, `matieres.php` et `eleves.php` attendues à cet exercice écrivent leurs requêtes directement dans la page, avec `$pdo->query()`. Les versions finales de la correction (plus bas) appellent les fonctions de `requetes.php` (exercice B.6), mais les requêtes sont les mêmes.

Pour `matieres.php`, deux requêtes suffisent : les départements, puis toutes les matières. Le regroupement se fait en PHP, comme en partie III. Une requête des matières **par département**, dans la boucle, serait un cas de N+1.

Pour `eleves.php` à cette étape, la requête lit les 42 élèves, et `usort()` et `array_slice()` de la partie III continuent de trier et de paginer. `average_grade` arrive maintenant en chaîne, mais le tri par moyenne reste correct : quand l'opérateur `<=>` compare deux chaînes qui contiennent des nombres, PHP les compare comme des nombres (`'9.75'` est bien avant `'18.40'`). L'exercice B.5 confie de toute façon le tri à MySQL.

### Exercice A.5 : Le problème N+1

`A/dernieres-notes.php` :

```php
<?php
require_once __DIR__ . '/../site/includes/config.php';
require_once __DIR__ . '/../site/includes/db.php';

// Version volontairement maladroite : des requêtes dans la boucle (problème N+1)
$nombreRequetes = 0;

$notes = $pdo->query('
    SELECT student_id, subject_id, grade, note_date
    FROM note
    ORDER BY note_date DESC
    LIMIT 20
')->fetchAll();
$nombreRequetes++;

$lignes = [];
foreach ($notes as $note) {
    $requete = $pdo->prepare('SELECT first_name, last_name FROM student WHERE student_id = ?');
    $requete->execute([$note['student_id']]);
    $eleve = $requete->fetch();
    $nombreRequetes++;

    $requete = $pdo->prepare('SELECT subject_name FROM subject WHERE subject_id = ?');
    $requete->execute([$note['subject_id']]);
    $matiere = $requete->fetch();
    $nombreRequetes++;

    $lignes[] = [
        'first_name' => $eleve['first_name'],
        'last_name' => $eleve['last_name'],
        'subject_name' => $matiere['subject_name'],
        'grade' => $note['grade'],
        'note_date' => $note['note_date'],
    ];
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Dernières notes (N+1)</title>
</head>
<body>
    <h1>Les 20 dernières notes</h1>
    <table>
        <tr>
            <th>Élève</th>
            <th>Matière</th>
            <th>Note</th>
            <th>Date</th>
        </tr>
        <?php foreach ($lignes as $ligne): ?>
            <tr>
                <td><?= htmlspecialchars($ligne['first_name'] . ' ' . $ligne['last_name']) ?></td>
                <td><?= htmlspecialchars($ligne['subject_name']) ?></td>
                <td><?= $ligne['grade'] ?></td>
                <td><?= $ligne['note_date'] ?></td>
            </tr>
        <?php endforeach; ?>
    </table>
    <p>Nombre de requêtes : <?= $nombreRequetes ?></p>
</body>
</html>
```

`A/dernieres-notes-jointure.php` :

```php
<?php
require_once __DIR__ . '/../site/includes/config.php';
require_once __DIR__ . '/../site/includes/db.php';

$nombreRequetes = 0;

$lignes = $pdo->query('
    SELECT st.first_name, st.last_name, su.subject_name, n.grade, n.note_date
    FROM note AS n
    INNER JOIN student AS st ON st.student_id = n.student_id
    INNER JOIN subject AS su ON su.subject_id = n.subject_id
    ORDER BY n.note_date DESC
    LIMIT 20
')->fetchAll();
$nombreRequetes++;
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Dernières notes (jointure)</title>
</head>
<body>
    <h1>Les 20 dernières notes</h1>
    <table>
        <tr>
            <th>Élève</th>
            <th>Matière</th>
            <th>Note</th>
            <th>Date</th>
        </tr>
        <?php foreach ($lignes as $ligne): ?>
            <tr>
                <td><?= htmlspecialchars($ligne['first_name'] . ' ' . $ligne['last_name']) ?></td>
                <td><?= htmlspecialchars($ligne['subject_name']) ?></td>
                <td><?= $ligne['grade'] ?></td>
                <td><?= $ligne['note_date'] ?></td>
            </tr>
        <?php endforeach; ?>
    </table>
    <p>Nombre de requêtes : <?= $nombreRequetes ?></p>
</body>
</html>
```

Résultats : **41 requêtes** pour la première version (1 + 20 × 2), **1 requête** pour la seconde, pour exactement le même tableau. Avec 1 000 notes, la première version enverrait 2 001 requêtes.

Dans la première version, les requêtes de la boucle sont bien des requêtes préparées : le problème N+1 n'est pas une question de sécurité, mais de nombre de requêtes.

### Exercice A.6 : Statistiques

`A/statistiques.php` :

```php
<?php
require_once __DIR__ . '/../site/includes/config.php';
require_once __DIR__ . '/../site/includes/db.php';

// 1. Toutes les notes
$global = $pdo->query('SELECT COUNT(*) AS nombre_notes, AVG(grade) AS moyenne FROM note')->fetch();

// 2. Par matière
$parMatiere = $pdo->query('
    SELECT s.subject_name,
           COUNT(n.note_id) AS nombre_notes,
           AVG(n.grade) AS moyenne,
           MIN(n.grade) AS note_min,
           MAX(n.grade) AS note_max
    FROM subject AS s
    LEFT JOIN note AS n ON n.subject_id = s.subject_id
    GROUP BY s.subject_id, s.subject_name
    ORDER BY s.subject_name
')->fetchAll();

// 3. Les 5 meilleures moyennes
$meilleurs = $pdo->query('
    SELECT first_name, last_name, average_grade
    FROM student
    WHERE average_grade IS NOT NULL
    ORDER BY average_grade DESC
    LIMIT 5
')->fetchAll();

// 4. Élèves par ville
$parVille = $pdo->query('
    SELECT city, COUNT(*) AS nombre_eleves
    FROM student
    GROUP BY city
    ORDER BY nombre_eleves DESC, city
')->fetchAll();

// Mise en forme : les DECIMAL et les AVG arrivent en chaîne
function note(?string $valeur): string
{
    return $valeur === null ? '—' : number_format((float) $valeur, 2, ',', ' ');
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Statistiques</title>
</head>
<body>
    <h1>Statistiques</h1>

    <p><?= $global['nombre_notes'] ?> notes, moyenne générale : <?= note($global['moyenne']) ?> / 20</p>

    <h2>Par matière</h2>
    <table>
        <tr>
            <th>Matière</th>
            <th>Notes</th>
            <th>Moyenne</th>
            <th>Min</th>
            <th>Max</th>
        </tr>
        <?php foreach ($parMatiere as $ligne): ?>
            <tr>
                <td><?= htmlspecialchars($ligne['subject_name']) ?></td>
                <td><?= $ligne['nombre_notes'] ?></td>
                <td><?= note($ligne['moyenne']) ?></td>
                <td><?= note($ligne['note_min']) ?></td>
                <td><?= note($ligne['note_max']) ?></td>
            </tr>
        <?php endforeach; ?>
    </table>

    <h2>Les 5 meilleures moyennes</h2>
    <ol>
        <?php foreach ($meilleurs as $eleve): ?>
            <li><?= htmlspecialchars($eleve['first_name'] . ' ' . $eleve['last_name']) ?> : <?= note($eleve['average_grade']) ?></li>
        <?php endforeach; ?>
    </ol>

    <h2>Élèves par ville</h2>
    <ul>
        <?php foreach ($parVille as $ligne): ?>
            <li><?= htmlspecialchars($ligne['city']) ?> : <?= $ligne['nombre_eleves'] ?></li>
        <?php endforeach; ?>
    </ul>
</body>
</html>
```

Résultats avec les données d'origine : 104 notes, moyenne générale `14,58 / 20` ; meilleure moyenne Noah Brunet (`18,40`), puis Charlotte Dupuis, Isabelle Marchand, Claire Lemoine et Frédéric Vallet (ces deux derniers à égalité, `17,10`) ; 11 élèves à Lyon et à Paris, 10 à Rennes et à Toulouse.

`AVG()` renvoie un nombre avec de nombreuses décimales, en chaîne : l'arrondi se fait à l'affichage, avec `number_format()`. On peut aussi arrondir dans la requête avec `ROUND(AVG(grade), 2)`.

`LEFT JOIN` depuis `subject` garantit qu'une matière sans note apparaîtrait quand même, avec 0 note et `—` pour la moyenne. Avec les données de `scholar`, toutes les matières ont des notes.

---

## Partie B : Requêtes préparées et injection SQL

### Exercice B.1 : Une faille d'injection SQL

Observations avec `faille.php` :

| Saisie | Requête envoyée | Résultat |
|---|---|---|
| `Lemoine` | `… LIKE '%Lemoine%' …` | Les 5 élèves Lemoine |
| `N'Diaye` | `… LIKE '%N'Diaye%' …` | Erreur de syntaxe SQL : l'apostrophe ferme la chaîne |
| `x' OR 1=1 OR '` | `… LIKE '%x' OR 1=1 OR '%' …` | Les 42 élèves : la condition est toujours vraie |
| `x' UNION SELECT email, phone_number FROM student -- ` | `… LIKE '%x' UNION SELECT email, phone_number FROM student -- %' …` | Les emails et les téléphones de tous les élèves s'affichent à la place des noms |

Le quatrième essai est le plus important à commenter. La page n'a jamais été prévue pour afficher des emails, mais la requête modifiée lit une autre colonne et la page l'affiche sans le savoir. La même technique lit n'importe quelle table de la base : par exemple celle des comptes et de leurs mots de passe hachés, en partie V. `-- ` (avec l'espace) met en commentaire la fin de la requête d'origine, ce qui supprime l'apostrophe en trop et le `ORDER BY`.

`B/faille-corrigee.php` :

```php
<?php
require_once __DIR__ . '/../site/includes/config.php';
require_once __DIR__ . '/../site/includes/db.php';

$nom = $_GET['nom'] ?? '';
$eleves = [];

if ($nom !== '') {
    $sql = 'SELECT first_name, last_name FROM student WHERE last_name LIKE ? ORDER BY last_name';
    $requete = $pdo->prepare($sql);
    $requete->execute(['%' . $nom . '%']);
    $eleves = $requete->fetchAll();
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Recherche (version corrigée)</title>
</head>
<body>
    <form method="get">
        <label for="nom">Nom</label>
        <input type="text" id="nom" name="nom" value="<?= htmlspecialchars($nom) ?>">
        <button type="submit">Rechercher</button>
    </form>

    <p>Requête envoyée : <code><?= htmlspecialchars($sql ?? '') ?></code></p>

    <ul>
        <?php foreach ($eleves as $eleve): ?>
            <li><?= htmlspecialchars($eleve['first_name'] ?? '') ?> <?= htmlspecialchars($eleve['last_name'] ?? '') ?></li>
        <?php endforeach; ?>
    </ul>
</body>
</html>
```

Avec la requête préparée : `Lemoine` donne les 5 mêmes élèves, `N'Diaye` trouve Ibrahima, et les deux saisies piégées ne trouvent personne. Elles sont cherchées telles quelles dans les noms. La requête affichée ne change plus : seule la valeur varie.

La page d'origine contenait aussi `htmlspecialchars(… ?? '')` : sans ce `?? ''`, les emails `NULL` renvoyés par l'injection provoquaient un message `Deprecated`.

### Exercice B.2 : La fiche d'un élève

Voir `eleve.php` et `trouverEleve()` dans `requetes.php`, plus bas. Résultats : `id=41` affiche Ibrahima N'Diaye ; `id=999`, `id=abc` et `id=13 OR 1=1` répondent avec le code 404. Pour la dernière adresse, c'est `filter_var()` qui refuse la valeur, avant même la requête.

### Exercice B.3 : La recherche

Voir `recherche.php`, `listerVilles()` et `rechercherEleves()`.

- `fetchAll(PDO::FETCH_COLUMN)` renvoie un tableau simple des valeurs de la première colonne (`['Lyon', 'Paris', …]`), au lieu d'un tableau de tableaux. C'est une option de `fetchAll()` qui n'a pas été présentée dans le cours : la solution avec `fetchAll()` et `$ville['city']` dans la boucle est tout aussi correcte ;
- le texte recherché est utilisé deux fois (prénom et nom) : deux `?` et deux valeurs, ou deux marqueurs nommés différents. Un même marqueur nommé utilisé deux fois provoque une erreur `Invalid parameter number` avec `ATTR_EMULATE_PREPARES => false` ;
- avec la collation `utf8mb4_0900_ai_ci`, `sebastien` trouve `Sébastien` sans aucun traitement en PHP. Les `mb_strtolower()` de la partie III ne sont plus nécessaires.

### Exercice B.4 : Une fiche élève complète

`eleve.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/db.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/requetes.php';

$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
$eleve = $id === false ? null : trouverEleve($pdo, $id);

if ($eleve === null) {
    pageIntrouvable('Cet élève n\'existe pas.');
}

$departements = departementsEleve($pdo, $id);
$notes = notesEleve($pdo, $id);
$moyennes = moyennesParMatiereEleve($pdo, $id);

$titre = $eleve['first_name'] . ' ' . $eleve['last_name'];
$pageActive = 'eleves';
require __DIR__ . '/includes/header.php';
?>

<h1><?= e($eleve['first_name']) ?> <?= e($eleve['last_name']) ?></h1>

<?php if (isset($_GET['modifie'])): ?>
    <p class="succes">Les informations ont été mises à jour.</p>
<?php endif; ?>
<?php if (isset($_GET['note_supprimee'])): ?>
    <p class="succes">La note a été supprimée.</p>
<?php endif; ?>

<ul>
    <li>Date de naissance : <?= formaterDate($eleve['birth_date']) ?></li>
    <li>Ville : <?= e($eleve['city']) ?></li>
    <li>Email : <?= e($eleve['email'] ?? 'non renseigné') ?></li>
    <li>Téléphone : <?= e($eleve['phone_number'] ?? 'non renseigné') ?></li>
    <li>Moyenne : <?= $eleve['average_grade'] === null ? 'aucune note' : formaterNote($eleve['average_grade']) . ' / 20' ?></li>
</ul>

<p class="actions">
    <a href="<?= BASE_URL ?>recherche.php?ville=<?= urlencode($eleve['city']) ?>">Voir les élèves de <?= e($eleve['city']) ?></a>
    <a href="<?= BASE_URL ?>admin/modifier-eleve.php?id=<?= $eleve['student_id'] ?>">Modifier</a>
    <a href="<?= BASE_URL ?>admin/supprimer-eleve.php?id=<?= $eleve['student_id'] ?>">Supprimer l'élève</a>
</p>

<h2>Départements</h2>
<?php if (count($departements) === 0): ?>
    <p class="info">Cet élève n'est inscrit dans aucun département.</p>
<?php else: ?>
    <ul>
        <?php foreach ($departements as $departement): ?>
            <li><?= e($departement['department_name']) ?>, depuis le <?= formaterDate($departement['enrollment_date']) ?></li>
        <?php endforeach; ?>
    </ul>
<?php endif; ?>

<h2>Notes</h2>
<?php if (count($notes) === 0): ?>
    <p class="info">Aucune note pour le moment.</p>
<?php else: ?>
    <table>
        <tr>
            <th>Date</th>
            <th>Matière</th>
            <th>Note</th>
            <th></th>
        </tr>
        <?php foreach ($notes as $note): ?>
            <tr>
                <td><?= formaterDate($note['note_date']) ?></td>
                <td><a href="<?= BASE_URL ?>matiere.php?id=<?= $note['subject_id'] ?>"><?= e($note['subject_name']) ?></a></td>
                <td><?= formaterNote($note['grade']) ?></td>
                <td>
                    <form class="en-ligne" method="post" action="<?= BASE_URL ?>admin/supprimer-note.php">
                        <input type="hidden" name="note_id" value="<?= $note['note_id'] ?>">
                        <button type="submit">Supprimer</button>
                    </form>
                </td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>

<h2>Moyennes par matière</h2>
<?php if (count($moyennes) === 0): ?>
    <p class="info">Aucune moyenne à calculer.</p>
<?php else: ?>
    <table>
        <tr>
            <th>Matière</th>
            <th>Nombre de notes</th>
            <th>Moyenne</th>
        </tr>
        <?php foreach ($moyennes as $ligne): ?>
            <tr>
                <td><a href="<?= BASE_URL ?>matiere.php?id=<?= $ligne['subject_id'] ?>"><?= e($ligne['subject_name']) ?></a></td>
                <td><?= $ligne['nombre_notes'] ?></td>
                <td><?= formaterNote($ligne['moyenne']) ?></td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>

<p><a href="<?= BASE_URL ?>eleves.php">Retour à la liste des élèves</a></p>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

`matiere.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/db.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/requetes.php';

$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
$matiere = $id === false ? null : trouverMatiere($pdo, $id);

if ($matiere === null) {
    pageIntrouvable('Cette matière n\'existe pas.');
}

$autresMatieres = $matiere['department_id'] === null
    ? []
    : autresMatieresDuDepartement($pdo, $matiere['department_id'], $id);
$eleves = elevesDeLaMatiere($pdo, $id);

$titre = $matiere['subject_name'];
$pageActive = 'matieres';
require __DIR__ . '/includes/header.php';
?>

<h1><?= e($matiere['subject_name']) ?></h1>
<p>Département : <?= e($matiere['department_name'] ?? 'aucun') ?></p>

<h2>Autres matières du département</h2>
<?php if (count($autresMatieres) === 0): ?>
    <p class="info">Aucune autre matière.</p>
<?php else: ?>
    <ul>
        <?php foreach ($autresMatieres as $autre): ?>
            <li><a href="<?= BASE_URL ?>matiere.php?id=<?= $autre['subject_id'] ?>"><?= e($autre['subject_name']) ?></a></li>
        <?php endforeach; ?>
    </ul>
<?php endif; ?>

<h2>Élèves notés dans cette matière</h2>
<?php if (count($eleves) === 0): ?>
    <p class="info">Aucune note dans cette matière.</p>
<?php else: ?>
    <table>
        <tr>
            <th>Élève</th>
            <th>Nombre de notes</th>
            <th>Moyenne dans la matière</th>
        </tr>
        <?php foreach ($eleves as $eleve): ?>
            <tr>
                <td><a href="<?= BASE_URL ?>eleve.php?id=<?= $eleve['student_id'] ?>"><?= e($eleve['first_name']) ?> <?= e($eleve['last_name']) ?></a></td>
                <td><?= $eleve['nombre_notes'] ?></td>
                <td><?= formaterNote($eleve['moyenne']) ?></td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>

<p><a href="<?= BASE_URL ?>matieres.php">Toutes les matières</a></p>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

Trois requêtes pour les trois sections de la fiche, sans aucune requête dans une boucle. La fiche de Claire Lemoine montre 2 départements (Mathématiques depuis le 04/09/2023, Informatique depuis le 12/01/2026), 5 notes et 4 matières, dont Algèbre avec 2 notes et une moyenne de 17.

La version finale de `eleve.php` contient aussi les liens et les formulaires des exercices C.2 et C.4. `formaterDate()` et `formaterNote()` sont dans `fonctions.php`.

Dans `matiere.php`, la matière est lue avec un `LEFT JOIN` sur le département : dans `scholar`, `subject.department_id` peut être `NULL`. Le test `$matiere['department_id'] === null` évite alors de chercher les « autres matières » d'un département inexistant.

### Exercice B.5 : Pagination et tri par MySQL

`eleves.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/db.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/requetes.php';

$libellesColonnes = [
    'first_name' => 'Prénom',
    'last_name' => 'Nom',
    'city' => 'Ville',
    'average_grade' => 'Moyenne',
];

// Tri : liste blanche
$tri = $_GET['tri'] ?? 'last_name';
$ordre = $_GET['ordre'] ?? 'asc';
if (!array_key_exists($tri, $libellesColonnes) || !in_array($ordre, ['asc', 'desc'], true)) {
    $tri = 'last_name';
    $ordre = 'asc';
}

// Pagination
$parPage = 10;
$nombrePages = (int) ceil(compterEleves($pdo) / $parPage);

$page = filter_var($_GET['page'] ?? '', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
if ($page === false) {
    $page = 1;
}
if ($page > $nombrePages) {
    pageIntrouvable("La page $page n'existe pas.");
}

$eleves = listerEleves($pdo, $tri, $ordre, $parPage, ($page - 1) * $parPage);

function lienPage(int $numero, string $tri, string $ordre): string
{
    return BASE_URL . 'eleves.php?' . http_build_query(['tri' => $tri, 'ordre' => $ordre, 'page' => $numero]);
}

$titre = 'Élèves';
$pageActive = 'eleves';
require __DIR__ . '/includes/header.php';
?>

<h1>Liste des élèves</h1>

<?php if (isset($_GET['supprime'])): ?>
    <p class="succes">L'élève a été supprimé.</p>
<?php endif; ?>

<table>
    <tr>
        <?php foreach ($libellesColonnes as $colonne => $libelle): ?>
            <?php
            $ordreDuLien = ($colonne === $tri && $ordre === 'asc') ? 'desc' : 'asc';
            $fleche = $colonne === $tri ? ($ordre === 'asc' ? ' ▲' : ' ▼') : '';
            ?>
            <th>
                <a href="<?= BASE_URL ?>eleves.php?<?= http_build_query(['tri' => $colonne, 'ordre' => $ordreDuLien]) ?>">
                    <?= $libelle . $fleche ?>
                </a>
            </th>
        <?php endforeach; ?>
    </tr>
    <?php foreach ($eleves as $eleve): ?>
        <tr>
            <td><a href="<?= BASE_URL ?>eleve.php?id=<?= $eleve['student_id'] ?>"><?= e($eleve['first_name']) ?></a></td>
            <td><?= e($eleve['last_name']) ?></td>
            <td><?= e($eleve['city']) ?></td>
            <td><?= formaterNote($eleve['average_grade']) ?></td>
        </tr>
    <?php endforeach; ?>
</table>

<nav class="pagination">
    <?php if ($page > 1): ?>
        <a href="<?= lienPage($page - 1, $tri, $ordre) ?>">Précédent</a>
    <?php endif; ?>

    <?php for ($numero = 1; $numero <= $nombrePages; $numero++): ?>
        <?php if ($numero === $page): ?>
            <strong><?= $numero ?></strong>
        <?php else: ?>
            <a href="<?= lienPage($numero, $tri, $ordre) ?>"><?= $numero ?></a>
        <?php endif; ?>
    <?php endfor; ?>

    <?php if ($page < $nombrePages): ?>
        <a href="<?= lienPage($page + 1, $tri, $ordre) ?>">Suivant</a>
    <?php endif; ?>
</nav>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

Voir aussi `listerEleves()` et la constante `COLONNES_TRIABLES` dans `requetes.php`.

- 42 élèves par pages de 10 : 5 pages, la dernière avec 2 élèves ;
- `ORDER BY $tri $ordre, last_name, first_name` : la colonne choisie, puis le nom et le prénom pour départager les égalités. Sans ce second critère, l'ordre des élèves de même ville peut changer d'une page à l'autre, et un élève peut apparaître sur deux pages ou sur aucune ;
- la liste blanche est vérifiée **deux fois** : dans la page, pour choisir les valeurs des liens, et dans la fonction, qui ne fait confiance à personne pour ce qu'elle écrit dans sa requête. C'est la seule partie de la requête construite à partir d'une donnée du visiteur ;
- MySQL trie `average_grade` comme un nombre, puisque c'est un `DECIMAL` : le problème de tri de l'exercice A.4 disparaît. Les `NULL` sont en tête dans l'ordre croissant et à la fin dans l'ordre décroissant.

### Exercice B.6 : Plus de SQL dans les pages

`includes/requetes.php` :

```php
<?php
// ---------------------------------------------------------------------
// Accueil
// ---------------------------------------------------------------------

function compterEleves(PDO $pdo): int
{
    return (int) $pdo->query('SELECT COUNT(*) FROM student')->fetchColumn();
}

function compterDepartements(PDO $pdo): int
{
    return (int) $pdo->query('SELECT COUNT(*) FROM department')->fetchColumn();
}

function compterMatieres(PDO $pdo): int
{
    return (int) $pdo->query('SELECT COUNT(*) FROM subject')->fetchColumn();
}

// ---------------------------------------------------------------------
// Élèves
// ---------------------------------------------------------------------

// Colonnes autorisées pour le tri (liste blanche)
const COLONNES_TRIABLES = ['first_name', 'last_name', 'city', 'average_grade'];

function listerEleves(PDO $pdo, string $tri, string $ordre, int $limite, int $debut): array
{
    // Par sécurité, la fonction vérifie elle-même ce qui sera écrit dans la requête
    if (!in_array($tri, COLONNES_TRIABLES, true)) {
        $tri = 'last_name';
    }
    $ordre = $ordre === 'desc' ? 'DESC' : 'ASC';

    $requete = $pdo->prepare("
        SELECT student_id, first_name, last_name, city, average_grade
        FROM student
        ORDER BY $tri $ordre, last_name, first_name
        LIMIT :limite OFFSET :debut
    ");
    $requete->bindValue('limite', $limite, PDO::PARAM_INT);
    $requete->bindValue('debut', $debut, PDO::PARAM_INT);
    $requete->execute();

    return $requete->fetchAll();
}

// Pour les listes déroulantes
function listerElevesParNom(PDO $pdo): array
{
    return $pdo->query('
        SELECT student_id, first_name, last_name
        FROM student
        ORDER BY last_name, first_name
    ')->fetchAll();
}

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

function eleveExiste(PDO $pdo, int $id): bool
{
    $requete = $pdo->prepare('SELECT COUNT(*) FROM student WHERE student_id = ?');
    $requete->execute([$id]);
    return (int) $requete->fetchColumn() === 1;
}

function departementsEleve(PDO $pdo, int $idEleve): array
{
    $requete = $pdo->prepare('
        SELECT d.department_id, d.department_name, sd.enrollment_date
        FROM student_department AS sd
        INNER JOIN department AS d ON d.department_id = sd.department_id
        WHERE sd.student_id = ?
        ORDER BY sd.enrollment_date
    ');
    $requete->execute([$idEleve]);
    return $requete->fetchAll();
}

function notesEleve(PDO $pdo, int $idEleve): array
{
    $requete = $pdo->prepare('
        SELECT n.note_id, n.grade, n.note_date, s.subject_id, s.subject_name
        FROM note AS n
        INNER JOIN subject AS s ON s.subject_id = n.subject_id
        WHERE n.student_id = ?
        ORDER BY n.note_date DESC
    ');
    $requete->execute([$idEleve]);
    return $requete->fetchAll();
}

function moyennesParMatiereEleve(PDO $pdo, int $idEleve): array
{
    $requete = $pdo->prepare('
        SELECT s.subject_id, s.subject_name, COUNT(*) AS nombre_notes, ROUND(AVG(n.grade), 2) AS moyenne
        FROM note AS n
        INNER JOIN subject AS s ON s.subject_id = n.subject_id
        WHERE n.student_id = ?
        GROUP BY s.subject_id, s.subject_name
        ORDER BY s.subject_name
    ');
    $requete->execute([$idEleve]);
    return $requete->fetchAll();
}

// ---------------------------------------------------------------------
// Recherche
// ---------------------------------------------------------------------

function listerVilles(PDO $pdo): array
{
    // FETCH_COLUMN : un tableau simple des valeurs de la première colonne
    return $pdo->query('SELECT DISTINCT city FROM student ORDER BY city')->fetchAll(PDO::FETCH_COLUMN);
}

function rechercherEleves(PDO $pdo, string $q, string $ville): array
{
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
    return $requete->fetchAll();
}

// ---------------------------------------------------------------------
// Départements et matières
// ---------------------------------------------------------------------

function listerDepartements(PDO $pdo): array
{
    return $pdo->query('SELECT department_id, department_name FROM department ORDER BY department_name')->fetchAll();
}

function departementExiste(PDO $pdo, int $id): bool
{
    $requete = $pdo->prepare('SELECT COUNT(*) FROM department WHERE department_id = ?');
    $requete->execute([$id]);
    return (int) $requete->fetchColumn() === 1;
}

function listerMatieres(PDO $pdo): array
{
    return $pdo->query('SELECT subject_id, subject_name, department_id FROM subject ORDER BY subject_name')->fetchAll();
}

function matiereExiste(PDO $pdo, int $id): bool
{
    $requete = $pdo->prepare('SELECT COUNT(*) FROM subject WHERE subject_id = ?');
    $requete->execute([$id]);
    return (int) $requete->fetchColumn() === 1;
}

function trouverMatiere(PDO $pdo, int $id): ?array
{
    $requete = $pdo->prepare('
        SELECT s.subject_id, s.subject_name, s.department_id, d.department_name
        FROM subject AS s
        LEFT JOIN department AS d ON d.department_id = s.department_id
        WHERE s.subject_id = ?
    ');
    $requete->execute([$id]);
    $matiere = $requete->fetch();

    return $matiere === false ? null : $matiere;
}

function autresMatieresDuDepartement(PDO $pdo, int $idDepartement, int $idMatiere): array
{
    $requete = $pdo->prepare('
        SELECT subject_id, subject_name
        FROM subject
        WHERE department_id = ? AND subject_id <> ?
        ORDER BY subject_name
    ');
    $requete->execute([$idDepartement, $idMatiere]);
    return $requete->fetchAll();
}

function elevesDeLaMatiere(PDO $pdo, int $idMatiere): array
{
    $requete = $pdo->prepare('
        SELECT st.student_id, st.first_name, st.last_name, COUNT(*) AS nombre_notes, ROUND(AVG(n.grade), 2) AS moyenne
        FROM note AS n
        INNER JOIN student AS st ON st.student_id = n.student_id
        WHERE n.subject_id = ?
        GROUP BY st.student_id, st.first_name, st.last_name
        ORDER BY moyenne DESC, st.last_name
    ');
    $requete->execute([$idMatiere]);
    return $requete->fetchAll();
}

// ---------------------------------------------------------------------
// Notes
// ---------------------------------------------------------------------

function trouverNote(PDO $pdo, int $id): ?array
{
    $requete = $pdo->prepare('SELECT note_id, student_id, subject_id, grade, note_date FROM note WHERE note_id = ?');
    $requete->execute([$id]);
    $note = $requete->fetch();

    return $note === false ? null : $note;
}

function mettreAJourMoyenne(PDO $pdo, int $idEleve): void
{
    // Sans note, AVG renvoie NULL : la moyenne redevient NULL
    $requete = $pdo->prepare('
        UPDATE student
        SET average_grade = (SELECT ROUND(AVG(grade), 2) FROM note WHERE student_id = ?)
        WHERE student_id = ?
    ');
    $requete->execute([$idEleve, $idEleve]);
}

function ajouterNote(PDO $pdo, int $idEleve, int $idMatiere, float $note, string $date): int
{
    $pdo->beginTransaction();
    try {
        $requete = $pdo->prepare('INSERT INTO note (student_id, subject_id, grade, note_date) VALUES (?, ?, ?, ?)');
        $requete->execute([$idEleve, $idMatiere, $note, $date]);
        $idNote = (int) $pdo->lastInsertId();

        mettreAJourMoyenne($pdo, $idEleve);

        $pdo->commit();
    } catch (PDOException $e) {
        $pdo->rollBack();
        throw $e;
    }

    return $idNote;
}

function supprimerNote(PDO $pdo, int $idNote, int $idEleve): void
{
    $pdo->beginTransaction();
    try {
        $requete = $pdo->prepare('DELETE FROM note WHERE note_id = ?');
        $requete->execute([$idNote]);

        mettreAJourMoyenne($pdo, $idEleve);

        $pdo->commit();
    } catch (PDOException $e) {
        $pdo->rollBack();
        throw $e;
    }
}

// ---------------------------------------------------------------------
// Écritures sur les élèves
// ---------------------------------------------------------------------

function modifierEleve(PDO $pdo, int $id, ?string $email, ?string $telephone, string $ville): void
{
    $requete = $pdo->prepare('UPDATE student SET email = ?, phone_number = ?, city = ? WHERE student_id = ?');
    $requete->execute([$email, $telephone, $ville, $id]);
}

function estInscrit(PDO $pdo, int $idEleve, int $idDepartement): bool
{
    $requete = $pdo->prepare('SELECT COUNT(*) FROM student_department WHERE student_id = ? AND department_id = ?');
    $requete->execute([$idEleve, $idDepartement]);
    return (int) $requete->fetchColumn() > 0;
}

function inscrireEleve(PDO $pdo, int $idEleve, int $idDepartement, string $date): void
{
    $requete = $pdo->prepare('INSERT INTO student_department (student_id, department_id, enrollment_date) VALUES (?, ?, ?)');
    $requete->execute([$idEleve, $idDepartement, $date]);
}

function compterNotesEtInscriptions(PDO $pdo, int $idEleve): array
{
    $requete = $pdo->prepare('
        SELECT
            (SELECT COUNT(*) FROM note WHERE student_id = :id1) AS nombre_notes,
            (SELECT COUNT(*) FROM student_department WHERE student_id = :id2) AS nombre_inscriptions
    ');
    $requete->execute(['id1' => $idEleve, 'id2' => $idEleve]);
    return $requete->fetch();
}

function supprimerEleve(PDO $pdo, int $id): int
{
    // Les notes et les inscriptions sont supprimées par ON DELETE CASCADE
    $requete = $pdo->prepare('DELETE FROM student WHERE student_id = ?');
    $requete->execute([$id]);
    return $requete->rowCount();
}

function ajouterEleve(PDO $pdo, array $eleve, int $idDepartement): int
{
    $pdo->beginTransaction();
    try {
        $requete = $pdo->prepare('
            INSERT INTO student (first_name, last_name, birth_date, email, phone_number, city)
            VALUES (:first_name, :last_name, :birth_date, :email, :phone_number, :city)
        ');
        $requete->execute($eleve);
        $idEleve = (int) $pdo->lastInsertId();

        inscrireEleve($pdo, $idEleve, $idDepartement, date('Y-m-d'));

        $pdo->commit();
    } catch (PDOException $e) {
        $pdo->rollBack();
        throw $e;
    }

    return $idEleve;
}
```

Ce fichier est l'état final, après la partie C. À la fin de l'exercice B.6, il contient seulement les fonctions de lecture.

Toutes les fonctions reçoivent `$pdo` en premier paramètre : une fonction ne voit pas les variables de la page. La partie VI rangera ces fonctions dans des classes, une par table, qui garderont la connexion dans une propriété.

`trouverEleve()` et `trouverMatiere()` renvoient `null` plutôt que `false` quand rien n'est trouvé : les pages n'ont pas à connaître ce détail de PDO, et le type de retour `?array` le documente.

### Les autres fichiers du site

`includes/fonctions.php` :

```php
<?php
function e(?string $texte): string
{
    return htmlspecialchars($texte ?? '');
}

function rediriger(string $chemin): void
{
    header('Location: ' . BASE_URL . $chemin);
    exit;
}

function dateValide(string $date): bool
{
    $morceaux = explode('-', $date);
    if (count($morceaux) !== 3) {
        return false;
    }
    $annee = (int) $morceaux[0];
    $mois = (int) $morceaux[1];
    $jour = (int) $morceaux[2];

    // La date doit exister, et être écrite exactement au format AAAA-MM-JJ
    return checkdate($mois, $jour, $annee)
        && sprintf('%04d-%02d-%02d', $annee, $mois, $jour) === $date;
}

// 2025-09-01 → 01/09/2025
function formaterDate(string $date): string
{
    $morceaux = explode('-', $date);
    return $morceaux[2] . '/' . $morceaux[1] . '/' . $morceaux[0];
}

// Les DECIMAL arrivent en chaîne : '14.83' → 14,83
function formaterNote(?string $note): string
{
    if ($note === null) {
        return '—';
    }
    return number_format((float) $note, 2, ',', ' ');
}

// Champ facultatif : chaîne vide → null
function videEnNull(string $valeur): ?string
{
    return $valeur === '' ? null : $valeur;
}

function pageIntrouvable(string $message): void
{
    http_response_code(404);

    // Variables utilisées par header.php : elles doivent exister dans la fonction
    $titre = 'Page introuvable';
    $pageActive = '';
    require __DIR__ . '/header.php';
    ?>
    <h1>Page introuvable</h1>
    <p><?= e($message) ?></p>
    <p><a href="<?= BASE_URL ?>">Retour à l'accueil</a></p>
    <?php
    require __DIR__ . '/footer.php';
    exit;
}
```

`includes/header.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title><?= e($titre) ?> · <?= NOM_SITE ?></title>
    <link rel="stylesheet" href="<?= BASE_URL ?>css/style.css">
</head>
<body>
    <header>
        <a class="logo" href="<?= BASE_URL ?>"><?= NOM_SITE ?></a>
        <nav>
            <a href="<?= BASE_URL ?>" class="<?= $pageActive === 'accueil' ? 'actif' : '' ?>">Accueil</a>
            <a href="<?= BASE_URL ?>eleves.php" class="<?= $pageActive === 'eleves' ? 'actif' : '' ?>">Élèves</a>
            <a href="<?= BASE_URL ?>matieres.php" class="<?= $pageActive === 'matieres' ? 'actif' : '' ?>">Matières</a>
            <a href="<?= BASE_URL ?>recherche.php" class="<?= $pageActive === 'recherche' ? 'actif' : '' ?>">Recherche</a>
            <a href="<?= BASE_URL ?>admin/ajouter-note.php" class="<?= $pageActive === 'ajouter-note' ? 'actif' : '' ?>">Ajouter une note</a>
            <a href="<?= BASE_URL ?>admin/inscrire.php" class="<?= $pageActive === 'inscrire' ? 'actif' : '' ?>">Inscrire</a>
            <a href="<?= BASE_URL ?>admin/ajouter-eleve.php" class="<?= $pageActive === 'ajouter-eleve' ? 'actif' : '' ?>">Nouvel élève</a>
        </nav>
    </header>
    <main>
```

`index.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/db.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/requetes.php';

$nombreEleves = compterEleves($pdo);
$nombreDepartements = compterDepartements($pdo);
$nombreMatieres = compterMatieres($pdo);

$titre = 'Accueil';
$pageActive = 'accueil';
require __DIR__ . '/includes/header.php';
?>

<h1>Bienvenue à l'<?= NOM_SITE ?></h1>
<ul>
    <li><?= $nombreEleves ?> élèves</li>
    <li><?= $nombreDepartements ?> départements</li>
    <li><?= $nombreMatieres ?> matières</li>
</ul>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

`matieres.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/db.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/requetes.php';

$departements = listerDepartements($pdo);
$matieres = listerMatieres($pdo);

// Regroupement en PHP : deux requêtes au total, quel que soit le nombre de départements
$matieresParDepartement = [];
foreach ($departements as $departement) {
    $matieresParDepartement[$departement['department_id']] = [];
}
foreach ($matieres as $matiere) {
    $matieresParDepartement[$matiere['department_id']][] = $matiere;
}

$titre = 'Matières';
$pageActive = 'matieres';
require __DIR__ . '/includes/header.php';
?>

<h1>Matières</h1>

<?php foreach ($departements as $departement): ?>
    <h2><?= e($departement['department_name']) ?></h2>
    <?php $liste = $matieresParDepartement[$departement['department_id']]; ?>
    <?php if (count($liste) === 0): ?>
        <p>Aucune matière pour le moment.</p>
    <?php else: ?>
        <ul>
            <?php foreach ($liste as $matiere): ?>
                <li>
                    <a href="<?= BASE_URL ?>matiere.php?id=<?= $matiere['subject_id'] ?>"><?= e($matiere['subject_name']) ?></a>
                </li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
<?php endforeach; ?>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

`recherche.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/db.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/requetes.php';

$q = trim($_GET['q'] ?? '');
$villeChoisie = $_GET['ville'] ?? '';

$villes = listerVilles($pdo);
$resultats = rechercherEleves($pdo, $q, $villeChoisie);

$titre = 'Recherche';
$pageActive = 'recherche';
require __DIR__ . '/includes/header.php';
?>

<h1>Recherche d'élèves</h1>

<form method="get">
    <label for="q">Nom ou prénom</label>
    <input type="text" id="q" name="q" value="<?= e($q) ?>">

    <label for="ville">Ville</label>
    <select id="ville" name="ville">
        <option value="">Toutes les villes</option>
        <?php foreach ($villes as $ville): ?>
            <option value="<?= e($ville) ?>" <?= $ville === $villeChoisie ? 'selected' : '' ?>><?= e($ville) ?></option>
        <?php endforeach; ?>
    </select>

    <button type="submit">Rechercher</button>
</form>

<?php if (count($resultats) === 0): ?>
    <p>Aucun élève ne correspond à votre recherche.</p>
<?php else: ?>
    <p><?= count($resultats) ?> élève(s) trouvé(s).</p>
    <table>
        <tr>
            <th>Nom</th>
            <th>Ville</th>
        </tr>
        <?php foreach ($resultats as $eleve): ?>
            <tr>
                <td>
                    <a href="<?= BASE_URL ?>eleve.php?id=<?= $eleve['student_id'] ?>">
                        <?= e($eleve['first_name']) ?> <?= e($eleve['last_name']) ?>
                    </a>
                </td>
                <td><?= e($eleve['city']) ?></td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

`footer.php` est inchangé depuis la partie III. `style.css` reprend celui de la partie III, avec quelques classes en plus (`.info`, `.actions`, `form.en-ligne`, `.danger`).

---

## Partie C : Écrire dans la base, gérer les erreurs SQL, utiliser les transactions

### Exercice C.1 : Ajouter une note

`admin/ajouter-note.php` :

```php
<?php
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/db.php';
require_once __DIR__ . '/../includes/fonctions.php';
require_once __DIR__ . '/../includes/requetes.php';

$eleves = listerElevesParNom($pdo);
$matieres = listerMatieres($pdo);

$erreurs = [];
$valeurs = ['student_id' => '', 'subject_id' => '', 'grade' => '', 'note_date' => ''];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    foreach ($valeurs as $champ => $vide) {
        $valeurs[$champ] = trim($_POST[$champ] ?? '');
    }

    $studentId = filter_var($valeurs['student_id'], FILTER_VALIDATE_INT);
    if ($studentId === false || !eleveExiste($pdo, $studentId)) {
        $erreurs['student_id'] = 'Choisissez un élève dans la liste.';
    }

    $subjectId = filter_var($valeurs['subject_id'], FILTER_VALIDATE_INT);
    if ($subjectId === false || !matiereExiste($pdo, $subjectId)) {
        $erreurs['subject_id'] = 'Choisissez une matière dans la liste.';
    }

    $grade = filter_var(str_replace(',', '.', $valeurs['grade']), FILTER_VALIDATE_FLOAT, [
        'options' => ['min_range' => 0, 'max_range' => 20],
    ]);
    if ($grade === false) {
        $erreurs['grade'] = 'La note doit être un nombre entre 0 et 20.';
    }

    if (!dateValide($valeurs['note_date'])) {
        $erreurs['note_date'] = 'La date n\'est pas valide.';
    } elseif ($valeurs['note_date'] > date('Y-m-d')) {
        $erreurs['note_date'] = 'La date ne peut pas être dans le futur.';
    }

    if (count($erreurs) === 0) {
        // Insertion et mise à jour de la moyenne, dans une transaction (C.5)
        $idNote = ajouterNote($pdo, $studentId, $subjectId, $grade, $valeurs['note_date']);
        rediriger('admin/ajouter-note.php?note=' . $idNote);
    }
}

// Message de succès après la redirection
$noteAjoutee = null;
$idNoteAjoutee = filter_var($_GET['note'] ?? '', FILTER_VALIDATE_INT);
if ($idNoteAjoutee !== false) {
    $noteAjoutee = trouverNote($pdo, $idNoteAjoutee);
}

$titre = 'Ajouter une note';
$pageActive = 'ajouter-note';
require __DIR__ . '/../includes/header.php';
?>

<h1>Ajouter une note</h1>

<?php if ($noteAjoutee !== null): ?>
    <p class="succes">
        La note n° <?= $noteAjoutee['note_id'] ?> a bien été enregistrée.
        <a href="<?= BASE_URL ?>eleve.php?id=<?= $noteAjoutee['student_id'] ?>">Voir la fiche de l'élève</a>
    </p>
<?php endif; ?>

<form method="post" novalidate>
    <p>
        <label for="student_id">Élève</label>
        <select id="student_id" name="student_id">
            <option value="">Choisissez…</option>
            <?php foreach ($eleves as $eleve): ?>
                <option value="<?= $eleve['student_id'] ?>" <?= (string) $eleve['student_id'] === $valeurs['student_id'] ? 'selected' : '' ?>>
                    <?= e($eleve['last_name'] . ' ' . $eleve['first_name']) ?>
                </option>
            <?php endforeach; ?>
        </select>
        <?php if (isset($erreurs['student_id'])): ?>
            <span class="erreur"><?= $erreurs['student_id'] ?></span>
        <?php endif; ?>
    </p>

    <p>
        <label for="subject_id">Matière</label>
        <select id="subject_id" name="subject_id">
            <option value="">Choisissez…</option>
            <?php foreach ($matieres as $matiere): ?>
                <option value="<?= $matiere['subject_id'] ?>" <?= (string) $matiere['subject_id'] === $valeurs['subject_id'] ? 'selected' : '' ?>>
                    <?= e($matiere['subject_name']) ?>
                </option>
            <?php endforeach; ?>
        </select>
        <?php if (isset($erreurs['subject_id'])): ?>
            <span class="erreur"><?= $erreurs['subject_id'] ?></span>
        <?php endif; ?>
    </p>

    <p>
        <label for="grade">Note sur 20</label>
        <input type="text" id="grade" name="grade" value="<?= e($valeurs['grade']) ?>">
        <?php if (isset($erreurs['grade'])): ?>
            <span class="erreur"><?= $erreurs['grade'] ?></span>
        <?php endif; ?>
    </p>

    <p>
        <label for="note_date">Date</label>
        <input type="date" id="note_date" name="note_date" value="<?= e($valeurs['note_date']) ?>" max="<?= date('Y-m-d') ?>">
        <?php if (isset($erreurs['note_date'])): ?>
            <span class="erreur"><?= $erreurs['note_date'] ?></span>
        <?php endif; ?>
    </p>

    <button type="submit">Enregistrer</button>
</form>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

La version finale appelle `ajouterNote()`, qui contient la transaction de l'exercice C.5. À l'exercice C.1, l'insertion est une simple requête préparée, suivie de `$idNote = (int) $pdo->lastInsertId();`.

- `eleveExiste()` et `matiereExiste()` remplacent les `in_array()` de la partie III ;
- le message de succès relit la note dans la base à partir de l'identifiant reçu dans l'adresse, plutôt que d'afficher le paramètre tel quel : un identifiant inventé n'affiche rien ;
- avec les données d'origine, la première note ajoutée porte le n° 105.

### Exercice C.2 : Modifier un élève

`admin/modifier-eleve.php` :

```php
<?php
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/db.php';
require_once __DIR__ . '/../includes/fonctions.php';
require_once __DIR__ . '/../includes/requetes.php';

$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
$eleve = $id === false ? null : trouverEleve($pdo, $id);

if ($eleve === null) {
    pageIntrouvable('Cet élève n\'existe pas.');
}

$erreurs = [];
// Valeurs de départ : celles de la base
$email = $eleve['email'] ?? '';
$telephone = $eleve['phone_number'] ?? '';
$ville = $eleve['city'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = trim($_POST['email'] ?? '');
    $telephone = trim($_POST['phone_number'] ?? '');
    $ville = trim($_POST['city'] ?? '');

    if ($email !== '' && filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
        $erreurs['email'] = "L'adresse email n'est pas valide.";
    }

    if ($telephone !== '' && preg_match('/^0[0-9]{9}$/', $telephone) !== 1) {
        $erreurs['phone_number'] = 'Le téléphone doit contenir 10 chiffres et commencer par 0.';
    }

    if ($ville === '') {
        $erreurs['city'] = 'La ville est obligatoire.';
    } elseif (mb_strlen($ville) > 50) {
        $erreurs['city'] = 'La ville ne doit pas dépasser 50 caractères.';
    }

    if (count($erreurs) === 0) {
        modifierEleve($pdo, $id, videEnNull($email), videEnNull($telephone), $ville);
        rediriger('eleve.php?id=' . $id . '&modifie=1');
    }
}

$titre = 'Modifier ' . $eleve['first_name'] . ' ' . $eleve['last_name'];
$pageActive = 'eleves';
require __DIR__ . '/../includes/header.php';
?>

<h1>Modifier <?= e($eleve['first_name']) ?> <?= e($eleve['last_name']) ?></h1>

<form method="post" novalidate>
    <p>
        <label for="email">Email</label>
        <input type="email" id="email" name="email" value="<?= e($email) ?>">
        <?php if (isset($erreurs['email'])): ?>
            <span class="erreur"><?= $erreurs['email'] ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="phone_number">Téléphone</label>
        <input type="text" id="phone_number" name="phone_number" value="<?= e($telephone) ?>">
        <?php if (isset($erreurs['phone_number'])): ?>
            <span class="erreur"><?= $erreurs['phone_number'] ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="city">Ville</label>
        <input type="text" id="city" name="city" value="<?= e($ville) ?>">
        <?php if (isset($erreurs['city'])): ?>
            <span class="erreur"><?= $erreurs['city'] ?></span>
        <?php endif; ?>
    </p>
    <p class="actions">
        <button type="submit">Enregistrer</button>
        <a href="<?= BASE_URL ?>eleve.php?id=<?= $id ?>">Annuler</a>
    </p>
</form>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

- les variables du formulaire partent des valeurs de la base, puis sont remplacées par les valeurs reçues après l'envoi ;
- `videEnNull()` (dans `fonctions.php`) transforme un champ vide en `NULL`. Sans elle, la base contiendrait des chaînes vides, et la fiche afficherait un email vide au lieu de `non renseigné` ;
- l'identifiant de l'élève vient de l'adresse (`?id=`) et reste dans l'adresse lors de l'envoi, car le formulaire n'a pas d'attribut `action`. Il est validé et l'élève relu à chaque requête, `GET` comme `POST`.

### Exercice C.3 : Inscrire un élève dans un département

`admin/inscrire.php` :

```php
<?php
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/db.php';
require_once __DIR__ . '/../includes/fonctions.php';
require_once __DIR__ . '/../includes/requetes.php';

$eleves = listerElevesParNom($pdo);
$departements = listerDepartements($pdo);

$erreurs = [];
$valeurs = ['student_id' => '', 'department_id' => '', 'enrollment_date' => date('Y-m-d')];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    foreach ($valeurs as $champ => $defaut) {
        $valeurs[$champ] = trim($_POST[$champ] ?? '');
    }

    $studentId = filter_var($valeurs['student_id'], FILTER_VALIDATE_INT);
    if ($studentId === false || !eleveExiste($pdo, $studentId)) {
        $erreurs['student_id'] = 'Choisissez un élève dans la liste.';
    }

    $departmentId = filter_var($valeurs['department_id'], FILTER_VALIDATE_INT);
    if ($departmentId === false || !departementExiste($pdo, $departmentId)) {
        $erreurs['department_id'] = 'Choisissez un département dans la liste.';
    }

    if (!dateValide($valeurs['enrollment_date'])) {
        $erreurs['enrollment_date'] = 'La date n\'est pas valide.';
    }

    // Vérification préalable : message clair dans le cas courant
    if (count($erreurs) === 0 && estInscrit($pdo, $studentId, $departmentId)) {
        $erreurs['department_id'] = 'Cet élève est déjà inscrit dans ce département.';
    }

    if (count($erreurs) === 0) {
        try {
            inscrireEleve($pdo, $studentId, $departmentId, $valeurs['enrollment_date']);
            rediriger('eleve.php?id=' . $studentId);
        } catch (PDOException $e) {
            // Garantie de la base : la clé primaire (student_id, department_id)
            if ($e->errorInfo[1] === 1062) {
                $erreurs['department_id'] = 'Cet élève est déjà inscrit dans ce département.';
            } else {
                throw $e;
            }
        }
    }
}

$titre = 'Inscrire un élève';
$pageActive = 'inscrire';
require __DIR__ . '/../includes/header.php';
?>

<h1>Inscrire un élève dans un département</h1>

<form method="post" novalidate>
    <p>
        <label for="student_id">Élève</label>
        <select id="student_id" name="student_id">
            <option value="">Choisissez…</option>
            <?php foreach ($eleves as $eleve): ?>
                <option value="<?= $eleve['student_id'] ?>" <?= (string) $eleve['student_id'] === $valeurs['student_id'] ? 'selected' : '' ?>>
                    <?= e($eleve['last_name'] . ' ' . $eleve['first_name']) ?>
                </option>
            <?php endforeach; ?>
        </select>
        <?php if (isset($erreurs['student_id'])): ?>
            <span class="erreur"><?= $erreurs['student_id'] ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="department_id">Département</label>
        <select id="department_id" name="department_id">
            <option value="">Choisissez…</option>
            <?php foreach ($departements as $departement): ?>
                <option value="<?= $departement['department_id'] ?>" <?= (string) $departement['department_id'] === $valeurs['department_id'] ? 'selected' : '' ?>>
                    <?= e($departement['department_name']) ?>
                </option>
            <?php endforeach; ?>
        </select>
        <?php if (isset($erreurs['department_id'])): ?>
            <span class="erreur"><?= $erreurs['department_id'] ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="enrollment_date">Date d'inscription</label>
        <input type="date" id="enrollment_date" name="enrollment_date" value="<?= e($valeurs['enrollment_date']) ?>">
        <?php if (isset($erreurs['enrollment_date'])): ?>
            <span class="erreur"><?= $erreurs['enrollment_date'] ?></span>
        <?php endif; ?>
    </p>
    <button type="submit">Inscrire</button>
</form>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

Le test demandé : avec la vérification préalable en commentaire, inscrire Claire Lemoine (n° 3) en Mathématiques produit l'erreur `1062` sur la clé primaire `(student_id, department_id)`, et le `catch` affiche le même message. Si un élève obtient une page d'erreur `Uncaught PDOException … 1062 Duplicate entry '3-2' for key 'student_department.PRIMARY'`, c'est que son `catch` n'existe pas ou ne teste pas le bon code.

### Exercice C.4 : Supprimer

`admin/supprimer-note.php` :

```php
<?php
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/db.php';
require_once __DIR__ . '/../includes/fonctions.php';
require_once __DIR__ . '/../includes/requetes.php';

// Cette page ne fait que traiter un formulaire POST : pas d'affichage
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    rediriger('eleves.php');
}

$idNote = filter_var($_POST['note_id'] ?? '', FILTER_VALIDATE_INT);
$note = $idNote === false ? null : trouverNote($pdo, $idNote);

if ($note === null) {
    pageIntrouvable('Cette note n\'existe pas.');
}

// Suppression et mise à jour de la moyenne, dans une transaction (C.5)
supprimerNote($pdo, $idNote, $note['student_id']);

rediriger('eleve.php?id=' . $note['student_id'] . '&note_supprimee=1');
```

`admin/supprimer-eleve.php` :

```php
<?php
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/db.php';
require_once __DIR__ . '/../includes/fonctions.php';
require_once __DIR__ . '/../includes/requetes.php';

$id = filter_var($_GET['id'] ?? $_POST['student_id'] ?? '', FILTER_VALIDATE_INT);
$eleve = $id === false ? null : trouverEleve($pdo, $id);

if ($eleve === null) {
    pageIntrouvable('Cet élève n\'existe pas.');
}

// Confirmation reçue : on supprime
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    supprimerEleve($pdo, $id);
    rediriger('eleves.php?supprime=1');
}

$compte = compterNotesEtInscriptions($pdo, $id);

$titre = 'Supprimer un élève';
$pageActive = 'eleves';
require __DIR__ . '/../includes/header.php';
?>

<h1>Supprimer un élève</h1>

<p>
    Supprimer <strong><?= e($eleve['first_name']) ?> <?= e($eleve['last_name']) ?></strong> ?
    Ses <?= $compte['nombre_notes'] ?> note(s) et ses <?= $compte['nombre_inscriptions'] ?> inscription(s) seront aussi supprimées.
</p>

<form method="post" class="actions">
    <input type="hidden" name="student_id" value="<?= $eleve['student_id'] ?>">
    <button type="submit" class="danger">Confirmer la suppression</button>
    <a href="<?= BASE_URL ?>eleve.php?id=<?= $eleve['student_id'] ?>">Annuler</a>
</form>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

- `supprimer-note.php` n'affiche rien : il traite le formulaire et redirige. Ouvert directement dans le navigateur (en `GET`), il renvoie vers la liste ;
- la note est relue avant d'être supprimée : il faut connaître son élève pour la redirection (et pour la moyenne, en C.5) ;
- `supprimer-eleve.php` affiche la confirmation en `GET`, et ne supprime qu'en `POST`. L'identifiant vient de l'adresse pour l'affichage, du champ caché pour la suppression : `$_GET['id'] ?? $_POST['student_id']` couvre les deux ;
- pour Claire Lemoine : `Ses 5 note(s) et ses 2 inscription(s) seront aussi supprimées.` Après la suppression, phpMyAdmin ne montre plus aucune ligne pour `student_id = 3` dans `note` ni dans `student_department` : c'est l'effet du `ON DELETE CASCADE`.

### Exercice C.5 : Une moyenne toujours à jour

Voir `mettreAJourMoyenne()`, `ajouterNote()` et `supprimerNote()` dans `requetes.php`.

- La moyenne est recalculée par MySQL à partir de toutes les notes de l'élève. Quand il n'en reste aucune, `AVG()` renvoie `NULL`, et la moyenne redevient `NULL` sans traitement particulier. Vérifié avec Lucas Moreira (n° 42), qui n'a pas de note : après l'ajout d'une note de 12, sa moyenne vaut `12.00` ; après sa suppression, elle redevient `NULL`.
- Avec David Berger (n° 4, moyenne `9.75`) : l'ajout d'un 15,5 donne `11.67`, et sa suppression redonne `9.75`.
- Test du `rollBack()` : avec une faute dans `average_grade`, la page affiche `Uncaught PDOException … Unknown column`, et le nombre de lignes de `note` reste le même avant et après. La note insérée a bien été annulée.

Les fonctions **relancent** l'exception après le `rollBack()` : l'erreur reste visible pendant le développement. Un élève qui écrit un `catch` vide obtient une page qui semble avoir fonctionné, sans note enregistrée : c'est le comportement à éviter.

### Exercice C.6 : Créer un élève et l'inscrire

`admin/ajouter-eleve.php` :

```php
<?php
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/db.php';
require_once __DIR__ . '/../includes/fonctions.php';
require_once __DIR__ . '/../includes/requetes.php';

// Petite fonction d'affichage, pour ne pas répéter le même bloc sept fois
function afficherErreur(array $erreurs, string $champ): void
{
    if (isset($erreurs[$champ])) {
        echo '<span class="erreur">' . $erreurs[$champ] . '</span>';
    }
}

$departements = listerDepartements($pdo);

$erreurs = [];
$valeurs = [
    'first_name' => '',
    'last_name' => '',
    'birth_date' => '',
    'email' => '',
    'phone_number' => '',
    'city' => '',
    'department_id' => '',
];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    foreach ($valeurs as $champ => $vide) {
        $valeurs[$champ] = trim($_POST[$champ] ?? '');
    }

    foreach (['first_name' => 'Le prénom', 'last_name' => 'Le nom', 'city' => 'La ville'] as $champ => $libelle) {
        if ($valeurs[$champ] === '') {
            $erreurs[$champ] = "$libelle est obligatoire.";
        } elseif (mb_strlen($valeurs[$champ]) > 50) {
            $erreurs[$champ] = "$libelle ne doit pas dépasser 50 caractères.";
        }
    }

    if (!dateValide($valeurs['birth_date'])) {
        $erreurs['birth_date'] = 'La date de naissance n\'est pas valide.';
    } elseif ($valeurs['birth_date'] >= date('Y-m-d')) {
        $erreurs['birth_date'] = 'La date de naissance doit être dans le passé.';
    }

    if ($valeurs['email'] !== '' && filter_var($valeurs['email'], FILTER_VALIDATE_EMAIL) === false) {
        $erreurs['email'] = "L'adresse email n'est pas valide.";
    }

    if ($valeurs['phone_number'] !== '' && preg_match('/^0[0-9]{9}$/', $valeurs['phone_number']) !== 1) {
        $erreurs['phone_number'] = 'Le téléphone doit contenir 10 chiffres et commencer par 0.';
    }

    // Seule la forme est vérifiée ici : l'existence du département est garantie
    // par la clé étrangère, dans la transaction
    $departmentId = filter_var($valeurs['department_id'], FILTER_VALIDATE_INT);
    if ($departmentId === false) {
        $erreurs['department_id'] = 'Choisissez un département dans la liste.';
    }

    if (count($erreurs) === 0) {
        try {
            $idEleve = ajouterEleve($pdo, [
                'first_name' => $valeurs['first_name'],
                'last_name' => $valeurs['last_name'],
                'birth_date' => $valeurs['birth_date'],
                'email' => videEnNull($valeurs['email']),
                'phone_number' => videEnNull($valeurs['phone_number']),
                'city' => $valeurs['city'],
            ], $departmentId);
            rediriger('eleve.php?id=' . $idEleve);
        } catch (PDOException $e) {
            // ajouterEleve() a déjà annulé la transaction : aucun élève n'a été créé
            if ($e->errorInfo[1] === 1452) {
                $erreurs['department_id'] = 'Ce département n\'existe pas.';
            } else {
                throw $e;
            }
        }
    }
}

$titre = 'Nouvel élève';
$pageActive = 'ajouter-eleve';
require __DIR__ . '/../includes/header.php';
?>

<h1>Nouvel élève</h1>

<form method="post" novalidate>
    <p>
        <label for="first_name">Prénom</label>
        <input type="text" id="first_name" name="first_name" value="<?= e($valeurs['first_name']) ?>">
        <?php afficherErreur($erreurs, 'first_name'); ?>
    </p>
    <p>
        <label for="last_name">Nom</label>
        <input type="text" id="last_name" name="last_name" value="<?= e($valeurs['last_name']) ?>">
        <?php afficherErreur($erreurs, 'last_name'); ?>
    </p>
    <p>
        <label for="birth_date">Date de naissance</label>
        <input type="date" id="birth_date" name="birth_date" value="<?= e($valeurs['birth_date']) ?>">
        <?php afficherErreur($erreurs, 'birth_date'); ?>
    </p>
    <p>
        <label for="email">Email (facultatif)</label>
        <input type="email" id="email" name="email" value="<?= e($valeurs['email']) ?>">
        <?php afficherErreur($erreurs, 'email'); ?>
    </p>
    <p>
        <label for="phone_number">Téléphone (facultatif)</label>
        <input type="text" id="phone_number" name="phone_number" value="<?= e($valeurs['phone_number']) ?>">
        <?php afficherErreur($erreurs, 'phone_number'); ?>
    </p>
    <p>
        <label for="city">Ville</label>
        <input type="text" id="city" name="city" value="<?= e($valeurs['city']) ?>">
        <?php afficherErreur($erreurs, 'city'); ?>
    </p>
    <p>
        <label for="department_id">Département</label>
        <select id="department_id" name="department_id">
            <option value="">Choisissez…</option>
            <?php foreach ($departements as $departement): ?>
                <option value="<?= $departement['department_id'] ?>" <?= (string) $departement['department_id'] === $valeurs['department_id'] ? 'selected' : '' ?>>
                    <?= e($departement['department_name']) ?>
                </option>
            <?php endforeach; ?>
        </select>
        <?php afficherErreur($erreurs, 'department_id'); ?>
    </p>
    <button type="submit">Créer l'élève</button>
</form>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

- La page ne vérifie pas l'existence du département par une requête, volontairement : c'est la clé étrangère qui refuse le département `99` (erreur `1452`), **pendant** la transaction. `ajouterEleve()` annule alors l'insertion de l'élève avant de relancer l'exception, et la page la transforme en message. Le nombre d'élèves est le même avant et après.
- `ajouterEleve()` reçoit l'élève sous forme de tableau associatif, dont les clés correspondent aux marqueurs nommés de la requête : `execute($eleve)` suffit.
- Avec les données d'origine, le premier élève créé porte le n° 43.
- `afficherErreur()` montre une petite fonction d'affichage propre à une page. Écrire les sept blocs `if (isset(...))` est aussi correct.
