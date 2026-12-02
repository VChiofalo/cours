# POO avancée

Cette partie est un **bonus**. Elle complète la partie 6 avec quatre outils de la POO, appliqués aux classes du site Scholar : l'héritage, les classes abstraites, les interfaces, puis les espaces de noms et le chargement automatique des classes.

## 1. L'héritage

### 1.1. Le constat

Les six repositories de la partie 6 commencent tous de la même façon :

```php
public function __construct(private PDO $pdo)
{
}
```

et contiennent les mêmes lignes répétées : préparer une requête, l'exécuter, puis `fetch()` en renvoyant `null` à la place de `false`. Ce code commun peut être écrit **une seule fois**, dans une classe dont les autres **héritent**.

### 1.2. `extends`

Une classe peut **étendre** une autre classe avec le mot-clé `extends`. Elle reçoit alors toutes ses propriétés et ses méthodes, et peut en ajouter :

```php
<?php
class Repository
{
    public function __construct(protected PDO $pdo)
    {
    }

    // Une seule ligne, ou null
    protected function trouverUn(string $sql, array $valeurs = []): ?array
    {
        $requete = $this->pdo->prepare($sql);
        $requete->execute($valeurs);
        $ligne = $requete->fetch();

        return $ligne === false ? null : $ligne;
    }

    // Toutes les lignes
    protected function trouverTous(string $sql, array $valeurs = []): array
    {
        $requete = $this->pdo->prepare($sql);
        $requete->execute($valeurs);

        return $requete->fetchAll();
    }
}
```

```php
<?php
class MatiereRepository extends Repository
{
    public function trouver(int $id): ?array
    {
        return $this->trouverUn('
            SELECT s.subject_id, s.subject_name, s.department_id, d.department_name
            FROM subject AS s
            LEFT JOIN department AS d ON d.department_id = s.department_id
            WHERE s.subject_id = ?
        ', [$id]);
    }

    public function listerTout(): array
    {
        return $this->trouverTous('SELECT subject_id, subject_name, department_id FROM subject ORDER BY subject_name');
    }
}
```

- `MatiereRepository` est la classe **enfant** (ou classe dérivée), `Repository` la classe **parente** ;
- l'enfant n'a plus de constructeur : il hérite de celui du parent. `new MatiereRepository($pdo)` fonctionne comme avant ;
- l'enfant peut appeler les méthodes du parent avec `$this->`, comme ses propres méthodes.

### 1.3. `protected`

La visibilité `protected` se situe entre `public` et `private` :

| Visibilité | Accessible depuis… |
|---|---|
| `public` | Partout |
| `protected` | La classe elle-même **et ses classes enfants** |
| `private` | La classe elle-même seulement |

`$pdo`, `trouverUn()` et `trouverTous()` sont `protected` : les repositories enfants s'en servent, mais une page ne peut pas les appeler. Avec `private`, les enfants n'y auraient pas accès.

### 1.4. Redéfinir une méthode : `parent::`

Une classe enfant peut **redéfinir** une méthode de son parent, en déclarant une méthode du même nom. Pour appeler malgré tout la version du parent, on écrit `parent::` :

```php
<?php
class NoteRepository extends Repository
{
    private EleveRepository $eleves;

    public function __construct(PDO $pdo)
    {
        parent::__construct($pdo);   // le constructeur du parent range $pdo
        $this->eleves = new EleveRepository($pdo);
    }
}
```

## 2. Les classes abstraites

La classe `Repository` ne sert qu'à être étendue : créer un `new Repository($pdo)` n'aurait pas de sens. On la déclare **abstraite**, avec le mot-clé `abstract` :

```php
<?php
abstract class Repository
{
    // …
}
```

`new Repository($pdo)` provoque alors une erreur `Cannot instantiate abstract class Repository`.

Une classe abstraite peut aussi déclarer des **méthodes abstraites** : une signature sans corps, que chaque classe enfant est **obligée** d'écrire.

```php
<?php
abstract class Repository
{
    // Chaque repository doit dire quelle table il gère
    abstract protected function table(): string;

    public function compter(): int
    {
        return (int) $this->pdo->query('SELECT COUNT(*) FROM ' . $this->table())->fetchColumn();
    }
}

class MatiereRepository extends Repository
{
    protected function table(): string
    {
        return 'subject';
    }
}
```

`compter()` est écrite une seule fois, dans le parent, et fonctionne pour chaque enfant : elle utilise le nom de table que l'enfant fournit. Le nom de la table vient du code, jamais du visiteur : il peut être écrit dans la requête.

Un enfant qui oublie d'écrire `table()` provoque une erreur dès son chargement : `Class MatiereRepository contains 1 abstract method and must therefore be declared abstract or implement the remaining methods`.

## 3. Les interfaces

### 3.1. Un contrat

Une **interface** décrit un ensemble de méthodes publiques, sans aucun code. Une classe qui l'**implémente** s'engage à écrire toutes ces méthodes.

```php
<?php
interface ExportCsv
{
    public function nomFichier(): string;

    public function entetes(): array;

    public function lignes(): array;
}
```

```php
<?php
class ExportEleves implements ExportCsv
{
    public function __construct(private EleveRepository $eleves)
    {
    }

    public function nomFichier(): string
    {
        return 'eleves.csv';
    }

    public function entetes(): array
    {
        return ['Prénom', 'Nom', 'Ville', 'Moyenne'];
    }

    public function lignes(): array
    {
        $lignes = [];
        foreach ($this->eleves->lister('last_name', 'asc', 1000, 0) as $eleve) {
            $lignes[] = [$eleve['first_name'], $eleve['last_name'], $eleve['city'], $eleve['average_grade']];
        }
        return $lignes;
    }
}
```

### 3.2. Le polymorphisme

Une fonction peut demander en paramètre **n'importe quel objet qui implémente l'interface**, sans savoir de quelle classe il est :

```php
<?php
function envoyerCsv(ExportCsv $export): void
{
    header('Content-Type: text/csv; charset=utf-8');
    header('Content-Disposition: attachment; filename="' . $export->nomFichier() . '"');

    $sortie = fopen('php://output', 'w');
    fwrite($sortie, "\xEF\xBB\xBF");   // marque UTF-8, pour qu'Excel affiche bien les accents
    fputcsv($sortie, $export->entetes(), ';', '"', '');
    foreach ($export->lignes() as $ligne) {
        fputcsv($sortie, $ligne, ';', '"', '');
    }
    fclose($sortie);
    exit;
}

envoyerCsv(new ExportEleves($eleveRepository));
```

La même fonction exportera demain les notes, les comptes ou les matières, avec une nouvelle classe qui implémente `ExportCsv`. C'est le **polymorphisme** : un même code qui fonctionne avec des objets de classes différentes, parce qu'ils respectent le même contrat.

- les en-têtes `Content-Type` et `Content-Disposition` demandent au navigateur de **télécharger** un fichier CSV au lieu d'afficher une page ;
- `php://output` désigne la sortie de la page : `fputcsv()` y écrit une ligne CSV correctement formatée. Ses trois derniers paramètres sont le séparateur (`;`, celui qu'attend Excel en français), le caractère qui entoure les valeurs (`"`) et le caractère d'échappement (`''` : aucun, ce que recommandent les versions récentes de PHP).

### 3.3. Classe abstraite ou interface ?

| | Classe abstraite | Interface |
|---|---|---|
| Contient du code | Oui | Non, seulement des signatures |
| Une classe peut en utiliser… | Une seule (`extends`) | Plusieurs (`implements A, B`) |
| Sert à | Partager du code entre des classes proches | Garantir que des classes différentes offrent les mêmes méthodes |

## 4. Les espaces de noms et le chargement automatique

### 4.1. Le chargement automatique

`init.php` contient une ligne `require_once` par classe. À chaque nouvelle classe, il faut penser à l'ajouter. PHP peut charger les classes **automatiquement**, au moment où le code en a besoin pour la première fois :

```php
<?php
spl_autoload_register(function (string $classe): void {
    $fichier = __DIR__ . '/../classes/' . $classe . '.php';
    if (is_file($fichier)) {
        require $fichier;
    }
});
```

`spl_autoload_register()` reçoit une **fonction anonyme** (une fonction sans nom, écrite directement en paramètre). Quand le code utilise une classe que PHP ne connaît pas encore, par exemple `new EleveRepository($pdo)`, PHP appelle cette fonction avec le nom de la classe, `'EleveRepository'` ; la fonction inclut `classes/EleveRepository.php`, et l'exécution continue.

C'est pour cela que chaque classe a son propre fichier, qui porte exactement son nom : le nom de la classe suffit à trouver le fichier.

### 4.2. Les espaces de noms

Dans un projet plus grand, deux classes peuvent avoir le même nom, par exemple une classe `Validateur` à vous et une autre dans une bibliothèque. Les **espaces de noms** (*namespaces*) évitent ces conflits, comme les dossiers évitent les conflits de noms de fichiers.

```php
<?php
// classes/Repository/EleveRepository.php
namespace Scholar\Repository;

use PDO;
use Scholar\Entite\Eleve;

class EleveRepository extends Repository
{
    public function trouver(int $id): ?Eleve
    {
        // …
    }
}
```

- `namespace Scholar\Repository;` en tête de fichier place la classe dans cet espace de noms : son nom complet devient `Scholar\Repository\EleveRepository` ;
- `use Scholar\Entite\Eleve;` permet d'écrire ensuite `Eleve` au lieu du nom complet ;
- **attention** : dans un fichier qui a un espace de noms, les classes de PHP elles-mêmes (`PDO`, `PDOException`, `InvalidArgumentException`…) doivent aussi être importées avec `use PDO;`, ou écrites avec un antislash devant : `\PDO`. Sans cela, PHP cherche une classe `Scholar\Repository\PDO`, qui n'existe pas.

Côté page :

```php
<?php
use Scholar\Repository\EleveRepository;

$eleveRepository = new EleveRepository($pdo);
```

### 4.3. Espaces de noms et dossiers

La convention la plus répandue (appelée PSR-4) fait correspondre l'espace de noms aux dossiers : `Scholar\Repository\EleveRepository` se trouve dans `classes/Repository/EleveRepository.php`. Le chargement automatique n'a alors qu'à transformer le nom complet en chemin :

```php
<?php
spl_autoload_register(function (string $classe): void {
    $prefixe = 'Scholar\\';
    if (!str_starts_with($classe, $prefixe)) {
        return;   // ce n'est pas une classe du projet
    }

    // Scholar\Repository\EleveRepository → Repository/EleveRepository.php
    $chemin = str_replace('\\', '/', substr($classe, strlen($prefixe)));
    $fichier = __DIR__ . '/../classes/' . $chemin . '.php';

    if (is_file($fichier)) {
        require $fichier;
    }
});
```

Dans une chaîne PHP, l'antislash s'écrit `\\` : `'Scholar\\'` contient `Scholar\`.

### 4.4. Et ensuite : Composer

Dans les vrais projets, le chargement automatique n'est pas écrit à la main : **Composer**, le gestionnaire de bibliothèques de PHP, le génère à partir d'une ligne de configuration, et charge de la même façon les bibliothèques installées (envoi d'emails, génération de PDF…). Vous le rencontrerez avec les frameworks.

**Pratiquons !!** Rdv au fichier `exercices.md`, partie B, niveaux 1 à 3.

---

© Vincent Chiofalo