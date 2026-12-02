# Des classes pour accéder aux données

## 1. Le problème

Depuis la partie 4, toutes les requêtes du site Scholar sont rangées dans `includes/requetes.php`, sous forme de fonctions :

```php
compterEleves(PDO $pdo): int
trouverEleve(PDO $pdo, int $id): ?array
notesEleve(PDO $pdo, int $idEleve): array
trouverMatiere(PDO $pdo, int $id): ?array
ajouterNote(PDO $pdo, int $idEleve, int $idMatiere, float $note, string $date): int
…
```

Ce fichier grandit à chaque nouvelle page. Les fonctions qui concernent les élèves, les notes ou les comptes y sont mélangées, et chacune doit recevoir `$pdo`. Dans un projet à plusieurs, ce fichier unique devient aussi la principale source de conflits Git.

## 2. Une classe par table : le *repository*

On regroupe les requêtes **par table** dans des classes, appelées **repositories** (« dépôts ») : `EleveRepository` pour la table `student`, `NoteRepository` pour la table `note`, etc. Chaque objet reçoit la connexion **une seule fois**, dans son constructeur, et la garde dans une propriété privée. Ses méthodes s'en servent avec `$this->pdo`.

```php
<?php
// classes/EleveRepository.php
class EleveRepository
{
    public function __construct(private PDO $pdo)
    {
    }

    public function compter(): int
    {
        return (int) $this->pdo->query('SELECT COUNT(*) FROM student')->fetchColumn();
    }

    public function trouver(int $id): ?array
    {
        $requete = $this->pdo->prepare('
            SELECT student_id, first_name, last_name, birth_date, email, phone_number, city, average_grade
            FROM student
            WHERE student_id = ?
        ');
        $requete->execute([$id]);
        $eleve = $requete->fetch();

        return $eleve === false ? null : $eleve;
    }
}
```

- `private PDO $pdo` dans le constructeur déclare une propriété privée et y range la connexion ;
- le nom de la table n'apparaît plus dans les noms des méthodes : `trouverEleve()` devient `trouver()`, puisque l'objet est déjà un `EleveRepository`. On lit `$eleveRepository->trouver($id)` ;
- les requêtes ne changent pas : seul leur rangement change.

![Les pages, les repositories et la base](img/repositories.png "Les pages, les repositories et la base"){ style="display: block; margin: 0 auto" }

## 3. Organisation des fichiers

Les classes sont rangées dans un dossier `classes/`, un fichier par classe, au même niveau que `includes/` :

```
site/
├── classes/
│   ├── EleveRepository.php
│   ├── NoteRepository.php
│   ├── MatiereRepository.php
│   ├── DepartementRepository.php
│   ├── InscriptionRepository.php
│   └── CompteRepository.php
├── includes/
│   ├── init.php
│   └── …
└── …
```

`init.php` inclut les classes, puis crée les objets dont les pages ont besoin, juste après la connexion :

```php
<?php
// includes/init.php
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/fonctions.php';
require_once __DIR__ . '/auth.php';

require_once __DIR__ . '/../classes/EleveRepository.php';
require_once __DIR__ . '/../classes/NoteRepository.php';
// … une ligne par classe

$eleveRepository = new EleveRepository($pdo);
$noteRepository = new NoteRepository($pdo);
// … un objet par repository

session_start();
```

La partie bonus sur la POO avancée montrera comment PHP peut charger les classes automatiquement, sans une ligne `require_once` par fichier.

## 4. Avant, après

Une page n'utilise plus `$pdo` directement : elle s'adresse au repository de la table concernée.

```php
<?php
// eleve.php, avant
$eleve = trouverEleve($pdo, $id);
$notes = notesEleve($pdo, $id);
```

```php
<?php
// eleve.php, après
$eleve = $eleveRepository->trouver($id);
$notes = $noteRepository->listerParEleve($id);
```

Le reste de la page ne change pas : les méthodes renvoient les mêmes tableaux que les fonctions qu'elles remplacent.

Quand toutes les pages sont converties, `requetes.php` est vide et peut être supprimé.

## 5. Quelle méthode dans quelle classe ?

La règle simple : une méthode va dans le repository de la table **principale** de sa requête, celle qui est dans le `FROM`, ou celle qui est modifiée.

| Requête | Repository |
|---|---|
| Les notes d'un élève, avec le nom de la matière (`FROM note JOIN subject`) | `NoteRepository` |
| Les départements d'un élève (`FROM student_department JOIN department`) | `InscriptionRepository`, pour la table `student_department` |
| Les élèves notés dans une matière (`FROM note JOIN student`, regroupé par élève) | `NoteRepository` |
| Supprimer un élève (`DELETE FROM student`) | `EleveRepository` |

Certains cas restent discutables : l'important est de choisir une règle et de s'y tenir dans tout le projet.

## 6. Les transactions dans un repository

Une méthode peut contenir une transaction complète. Ajouter une note et mettre à jour la moyenne de l'élève restent une seule opération pour la page :

```php
<?php
// classes/NoteRepository.php
class NoteRepository
{
    public function __construct(private PDO $pdo)
    {
    }

    public function ajouter(int $idEleve, int $idMatiere, float $note, string $date): int
    {
        $this->pdo->beginTransaction();
        try {
            $requete = $this->pdo->prepare('INSERT INTO note (student_id, subject_id, grade, note_date) VALUES (?, ?, ?, ?)');
            $requete->execute([$idEleve, $idMatiere, $note, $date]);
            $idNote = (int) $this->pdo->lastInsertId();

            $this->mettreAJourMoyenne($idEleve);

            $this->pdo->commit();
        } catch (PDOException $e) {
            $this->pdo->rollBack();
            throw $e;
        }

        return $idNote;
    }

    private function mettreAJourMoyenne(int $idEleve): void
    {
        $requete = $this->pdo->prepare('
            UPDATE student
            SET average_grade = (SELECT ROUND(AVG(grade), 2) FROM note WHERE student_id = ?)
            WHERE student_id = ?
        ');
        $requete->execute([$idEleve, $idEleve]);
    }
}
```

`mettreAJourMoyenne()` est **privée** : elle ne sert qu'à l'intérieur de la classe, au moment d'ajouter ou de supprimer une note. Les pages ne peuvent pas l'appeler, et n'ont pas besoin de savoir qu'elle existe. Une méthode privée s'appelle avec `$this->`, comme une propriété.

## 7. Pour aller plus loin : des objets à la place des tableaux

Les repositories renvoient encore des tableaux associatifs. Ils peuvent aussi renvoyer des **objets**, construits avec une méthode statique comme `Eleve::depuisLigne()` :

```php
<?php
// classes/EleveRepository.php
public function trouver(int $id): ?Eleve
{
    $requete = $this->pdo->prepare('SELECT … FROM student WHERE student_id = ?');
    $requete->execute([$id]);
    $ligne = $requete->fetch();

    return $ligne === false ? null : Eleve::depuisLigne($ligne);
}
```

La page écrit alors `$eleve->prenom` au lieu de `$eleve['first_name']`, et peut utiliser les méthodes de l'objet : `$eleve->nomComplet()`, `$eleve->estAdmis()`. Une faute dans un nom de propriété provoque une erreur claire (`Undefined property`), et l'éditeur peut proposer les propriétés et les méthodes de l'objet pendant la frappe.

Une classe comme `Eleve`, qui représente une ligne d'une table, s'appelle une **entité**. Le repository fait le lien entre les lignes de la base et les entités du programme.

**Pratiquons !!** Rdv au fichier `exercices.md`, partie B, niveaux 1 à 3.

---

© Vincent Chiofalo
