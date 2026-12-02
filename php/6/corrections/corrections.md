# Corrections

---

## Partie A : Classes et objets

### Exercice A.1 : La classe `Matiere`

`A/classes/Matiere.php` :

```php
<?php
class Matiere
{
    public int $id;
    public string $nom;
    public string $departement;

    public function libelle(): string
    {
        return $this->nom . ' (' . $this->departement . ')';
    }
}
```

`A/matieres.php` :

```php
<?php
require_once __DIR__ . '/classes/Matiere.php';

$algebre = new Matiere();
$algebre->id = 3;
$algebre->nom = 'Algèbre';
$algebre->departement = 'Mathématiques';

$genetique = new Matiere();
$genetique->id = 6;
$genetique->nom = 'Génétique';
$genetique->departement = 'Biologie';

$programmation = new Matiere();
$programmation->id = 1;
$programmation->nom = 'Programmation';
$programmation->departement = 'Informatique';

$matieres = [$algebre, $genetique, $programmation];
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Matières</title>
</head>
<body>
    <ul>
        <?php foreach ($matieres as $matiere): ?>
            <li><?= htmlspecialchars($matiere->libelle()) ?></li>
        <?php endforeach; ?>
    </ul>

    <pre><?php var_dump($algebre); ?></pre>
</body>
</html>
```

`var_dump($algebre)` affiche `object(Matiere)#1 (3) { ["id"]=> int(3) ["nom"]=> string(8) "Algèbre" ["departement"]=> string(14) "Mathématiques" }`. Les longueurs de chaînes comptent des octets : `Algèbre` en fait 8.

Erreurs fréquentes : `$algebre->$nom` (avec un `$` après la flèche) ; une propriété oubliée, qui provoque `Error: Typed property Matiere::$departement must not be accessed before initialization` à l'appel de `libelle()`. Ce dernier message montre bien l'intérêt du constructeur de l'exercice suivant.

### Exercice A.2 : La classe `Eleve`

La classe ci-dessous est la **version finale**, après les exercices A.5 et A.6 : propriétés en lecture seule, `depuisLigne()` et `avecVille()`. À l'exercice A.2, les propriétés sont déclarées sans `readonly`, et les deux dernières méthodes n'existent pas encore.

`A/classes/Eleve.php` :

```php
<?php
class Eleve
{
    // Version finale (exercice A.6) : toutes les propriétés sont en lecture seule
    public function __construct(
        public readonly int $id,
        public readonly string $prenom,
        public readonly string $nom,
        public readonly string $dateNaissance,
        public readonly string $ville,
        public readonly ?float $moyenne = null,
    ) {
    }

    // Exercice A.5 : un élève à partir d'une ligne de la table student
    public static function depuisLigne(array $ligne): self
    {
        return new self(
            $ligne['student_id'],
            $ligne['first_name'],
            $ligne['last_name'],
            $ligne['birth_date'],
            $ligne['city'],
            // average_grade arrive en chaîne (DECIMAL) ou null
            $ligne['average_grade'] === null ? null : (float) $ligne['average_grade'],
        );
    }

    public function nomComplet(): string
    {
        return $this->prenom . ' ' . mb_strtoupper($this->nom);
    }

    public function estAdmis(): bool
    {
        return $this->moyenne !== null && $this->moyenne >= 10;
    }

    public function moyenneAffichee(): string
    {
        if ($this->moyenne === null) {
            return '—';
        }
        return number_format($this->moyenne, 2, ',', ' ') . ' / 20';
    }

    // Exercice A.6 : un nouvel élève identique, avec une autre ville
    public function avecVille(string $ville): self
    {
        return new self($this->id, $this->prenom, $this->nom, $this->dateNaissance, $ville, $this->moyenne);
    }
}
```

`A/eleves.php` :

```php
<?php
require_once __DIR__ . '/classes/Eleve.php';

$eleves = [
    new Eleve(3, 'Claire', 'Lemoine', '2002-05-08', 'Lyon', 17.10),
    new Eleve(4, 'David', 'Berger', '2001-04-05', 'Rennes', 9.75),
    new Eleve(37, 'Sébastien', 'Vidal', '1999-02-02', 'Lyon'),
    new Eleve(41, 'Ibrahima', "N'Diaye", '2002-02-13', 'Paris', 13.75),
];
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Élèves</title>
</head>
<body>
    <table>
        <tr>
            <th>Nom complet</th>
            <th>Ville</th>
            <th>Moyenne</th>
            <th>Admis</th>
        </tr>
        <?php foreach ($eleves as $eleve): ?>
            <tr>
                <td><?= htmlspecialchars($eleve->nomComplet()) ?></td>
                <td><?= htmlspecialchars($eleve->ville) ?></td>
                <td><?= $eleve->moyenneAffichee() ?></td>
                <td><?= $eleve->estAdmis() ? 'oui' : 'non' ?></td>
            </tr>
        <?php endforeach; ?>
    </table>
</body>
</html>
```

Résultat : Claire LEMOINE (17,10 / 20, admise), David BERGER (9,75 / 20, non), Sébastien VIDAL (—, non), Ibrahima N'DIAYE (13,75 / 20, oui).

`moyenne` est le dernier paramètre, avec la valeur par défaut `null` : Sébastien Vidal se crée sans le préciser. Un paramètre facultatif doit toujours venir après les paramètres obligatoires.

### Exercice A.3 : Une note toujours valide

`A/classes/Note.php` :

```php
<?php
class Note
{
    public const MIN = 0;
    public const MAX = 20;

    private float $valeur;
    private string $matiere;
    private string $date;

    public function __construct(float $valeur, string $matiere, string $date)
    {
        $this->setValeur($valeur);
        $this->matiere = $matiere;
        $this->setDate($date);
    }

    // Exercice A.5 : une note à partir d'une saisie de formulaire
    public static function depuisSaisie(string $saisie, string $matiere, string $date): self
    {
        $saisie = str_replace(',', '.', trim($saisie));
        $valeur = filter_var($saisie, FILTER_VALIDATE_FLOAT);

        if ($valeur === false) {
            throw new InvalidArgumentException("« $saisie » n'est pas un nombre.");
        }

        // Le constructeur vérifie ensuite l'intervalle et la date
        return new self($valeur, $matiere, $date);
    }

    public function getValeur(): float
    {
        return $this->valeur;
    }

    public function getMatiere(): string
    {
        return $this->matiere;
    }

    public function getDate(): string
    {
        return $this->date;
    }

    public function setValeur(float $valeur): void
    {
        if ($valeur < self::MIN || $valeur > self::MAX) {
            throw new InvalidArgumentException(
                'Une note doit être comprise entre ' . self::MIN . ' et ' . self::MAX . " ($valeur reçu)."
            );
        }
        $this->valeur = $valeur;
    }

    public function setDate(string $date): void
    {
        if (!self::dateValide($date)) {
            throw new InvalidArgumentException("La date « $date » n'est pas valide.");
        }
        $this->date = $date;
    }

    // La fonction dateValide() de la partie III, devenue une méthode privée de la classe
    private static function dateValide(string $date): bool
    {
        $morceaux = explode('-', $date);
        if (count($morceaux) !== 3) {
            return false;
        }
        $annee = (int) $morceaux[0];
        $mois = (int) $morceaux[1];
        $jour = (int) $morceaux[2];

        return checkdate($mois, $jour, $annee)
            && sprintf('%04d-%02d-%02d', $annee, $mois, $jour) === $date;
    }
}
```

`A/notes.php` :

```php
<?php
require_once __DIR__ . '/classes/Note.php';

$essais = [
    [15.5, 'Algèbre', '2026-11-10'],
    [-3, 'Algèbre', '2026-11-10'],
    [25, 'Algèbre', '2026-11-10'],
    [20, 'Algèbre', '2026-11-10'],
    [12, 'Algèbre', '2026-02-30'],
];
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Notes</title>
</head>
<body>
    <ul>
        <?php foreach ($essais as $essai): ?>
            <li>
                <?php
                try {
                    $note = new Note($essai[0], $essai[1], $essai[2]);
                    echo 'Note créée : ' . number_format($note->getValeur(), 1, ',', ' ');
                } catch (InvalidArgumentException $e) {
                    echo htmlspecialchars($e->getMessage());
                }
                ?>
            </li>
        <?php endforeach; ?>
    </ul>
</body>
</html>
```

Résultats : `Note créée : 15,5` ; `Une note doit être comprise entre 0 et 20 (-3 reçu).` ; `… (25 reçu).` ; `Note créée : 20,0` ; `La date « 2026-02-30 » n'est pas valide.`

- le constructeur passe par `setValeur()` et `setDate()` : la vérification est écrite **une seule fois**, et s'applique aussi bien à la création qu'à une modification ultérieure ;
- `dateValide()` est devenue une méthode **privée et statique** de la classe : elle ne dépend d'aucun objet, et la classe n'a plus besoin d'un fichier de fonctions extérieur. Inclure `fonctions.php` de la partie 3, comme le permet l'énoncé, est aussi correct ;
- la méthode `depuisSaisie()` est celle de l'exercice A.5.

### Exercice A.4 : Le bulletin d'un élève

`A/classes/Bulletin.php` :

```php
<?php
require_once __DIR__ . '/Eleve.php';
require_once __DIR__ . '/Note.php';

class Bulletin
{
    /** @var Note[] */
    private array $notes = [];

    public function __construct(private Eleve $eleve)
    {
    }

    public function ajouterNote(Note $note): void
    {
        $this->notes[] = $note;
    }

    public function getEleve(): Eleve
    {
        return $this->eleve;
    }

    public function nombreNotes(): int
    {
        return count($this->notes);
    }

    public function moyenne(): ?float
    {
        if (count($this->notes) === 0) {
            return null;
        }

        $somme = 0;
        foreach ($this->notes as $note) {
            $somme += $note->getValeur();
        }
        return round($somme / count($this->notes), 2);
    }

    public function meilleureNote(): ?Note
    {
        $meilleure = null;
        foreach ($this->notes as $note) {
            if ($meilleure === null || $note->getValeur() > $meilleure->getValeur()) {
                $meilleure = $note;
            }
        }
        return $meilleure;
    }

    public function moyennesParMatiere(): array
    {
        // Regroupement des valeurs par matière, comme en partie II
        $parMatiere = [];
        foreach ($this->notes as $note) {
            $parMatiere[$note->getMatiere()][] = $note->getValeur();
        }

        $moyennes = [];
        foreach ($parMatiere as $matiere => $valeurs) {
            $moyennes[$matiere] = round(array_sum($valeurs) / count($valeurs), 2);
        }
        ksort($moyennes);
        return $moyennes;
    }
}
```

`A/bulletin.php` :

```php
<?php
require_once __DIR__ . '/classes/Bulletin.php';

$claire = new Bulletin(new Eleve(3, 'Claire', 'Lemoine', '2002-05-08', 'Lyon', 17.10));
$claire->ajouterNote(new Note(16, 'Algèbre', '2024-11-12'));
$claire->ajouterNote(new Note(16, 'Calcul différentiel', '2025-02-24'));
$claire->ajouterNote(new Note(18, 'Algèbre', '2026-01-13'));
$claire->ajouterNote(new Note(18, 'Programmation', '2026-03-22'));
$claire->ajouterNote(new Note(17.5, 'Réseaux', '2026-05-30'));

$sebastien = new Bulletin(new Eleve(37, 'Sébastien', 'Vidal', '1999-02-02', 'Lyon'));

$bulletins = [$claire, $sebastien];

function note(?float $valeur): string
{
    return $valeur === null ? '—' : number_format($valeur, 2, ',', ' ');
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Bulletins</title>
</head>
<body>
    <?php foreach ($bulletins as $bulletin): ?>
        <?php $meilleure = $bulletin->meilleureNote(); ?>
        <h1>Bulletin de <?= htmlspecialchars($bulletin->getEleve()->nomComplet()) ?></h1>
        <ul>
            <li>Nombre de notes : <?= $bulletin->nombreNotes() ?></li>
            <li>Moyenne : <?= note($bulletin->moyenne()) ?></li>
            <li>
                Meilleure note :
                <?php if ($meilleure === null): ?>
                    aucune
                <?php else: ?>
                    <?= note($meilleure->getValeur()) ?> en <?= htmlspecialchars($meilleure->getMatiere()) ?>, le <?= $meilleure->getDate() ?>
                <?php endif; ?>
            </li>
        </ul>

        <?php if ($bulletin->nombreNotes() > 0): ?>
            <table>
                <tr>
                    <th>Matière</th>
                    <th>Moyenne</th>
                </tr>
                <?php foreach ($bulletin->moyennesParMatiere() as $matiere => $moyenne): ?>
                    <tr>
                        <td><?= htmlspecialchars($matiere) ?></td>
                        <td><?= note($moyenne) ?></td>
                    </tr>
                <?php endforeach; ?>
            </table>
        <?php endif; ?>
    <?php endforeach; ?>
</body>
</html>
```

Résultat pour Claire Lemoine : 5 notes, moyenne `17,10`, meilleure note `18,00` en Algèbre le 2026-01-13 (la première des deux notes de 18 rencontrées), moyennes par matière : Algèbre 17, Calcul différentiel 16, Programmation 18, Réseaux 17,5. Sébastien Vidal : 0 note, moyenne `—`, meilleure note `aucune`, pas de tableau.

- `Bulletin` **contient** d'autres objets : un `Eleve` et une liste de `Note`. C'est la façon la plus courante de combiner des classes ;
- `$bulletin->getEleve()->nomComplet()` enchaîne deux appels : `getEleve()` renvoie un objet, sur lequel on appelle aussitôt une méthode ;
- le commentaire `/** @var Note[] */` n'a aucun effet sur l'exécution : il indique à l'éditeur (et au lecteur) que le tableau contient des objets `Note`, ce qui permet à Intelephense de proposer leurs méthodes ;
- `Bulletin.php` inclut lui-même les classes dont il dépend.

### Exercice A.5 : Fabriquer des objets avec des méthodes statiques

`A/statiques.php` :

```php
<?php
require_once __DIR__ . '/classes/Eleve.php';
require_once __DIR__ . '/classes/Note.php';

$saisies = ['14,5', ' 12 ', 'abc', '21'];

$lignes = [
    ['student_id' => 13, 'first_name' => 'Noah', 'last_name' => 'Brunet', 'birth_date' => '2003-09-07', 'city' => 'Paris', 'average_grade' => '18.40'],
    ['student_id' => 42, 'first_name' => 'Lucas', 'last_name' => 'Moreira', 'birth_date' => '2005-05-15', 'city' => 'Rennes', 'average_grade' => null],
];
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Méthodes statiques</title>
</head>
<body>
    <h1>Note::depuisSaisie()</h1>
    <ul>
        <?php foreach ($saisies as $saisie): ?>
            <li>
                « <?= htmlspecialchars($saisie) ?> » :
                <?php
                try {
                    $note = Note::depuisSaisie($saisie, 'Algèbre', '2026-11-10');
                    echo 'note de ' . $note->getValeur();
                } catch (InvalidArgumentException $e) {
                    echo htmlspecialchars($e->getMessage());
                }
                ?>
            </li>
        <?php endforeach; ?>
    </ul>

    <h1>Eleve::depuisLigne()</h1>
    <ul>
        <?php foreach ($lignes as $ligne): ?>
            <?php $eleve = Eleve::depuisLigne($ligne); ?>
            <li><?= htmlspecialchars($eleve->nomComplet()) ?> : <?= $eleve->moyenneAffichee() ?></li>
        <?php endforeach; ?>
    </ul>
    <pre><?php var_dump(Eleve::depuisLigne($lignes[0])->moyenne); ?></pre>
</body>
</html>
```

Résultats : `'14,5'` → 14.5 ; `' 12 '` → 12 ; `'abc'` → `« abc » n'est pas un nombre.` ; `'21'` → `Une note doit être comprise entre 0 et 20 (21 reçu).` ; Noah BRUNET : 18,40 / 20 ; Lucas MOREIRA : —. Le `var_dump()` final montre `float(18.4)` : la chaîne `'18.40'` a bien été convertie.

`depuisSaisie()` ne vérifie que la forme de la saisie, puis appelle le constructeur, qui vérifie l'intervalle : aucune règle n'est écrite deux fois.

### Exercice A.6 : Les objets se partagent

Étapes 1 et 2, avec la classe `Eleve` **sans** `readonly` :

| Code | Ville de Claire affichée ensuite |
|---|---|
| `demenagerTableau($claireTableau, 'Rennes')` | `Lyon` : la fonction a modifié une copie du tableau |
| `demenagerObjet($claire, 'Rennes')` | `Rennes` : la fonction a modifié l'objet lui-même |
| `$copie = $claire; $copie->ville = 'Paris';` | `Paris` : `$copie` et `$claire` désignent le même objet |
| `$copie = clone $claire; $copie->ville = 'Paris';` | inchangée : `clone` a créé un second objet |

Étape 3 : avec `readonly`, `demenagerObjet()` provoque `Error: Cannot modify readonly property Eleve::$ville`. La méthode `avecVille()` (voir la classe) crée un **nouvel** objet. L'objet d'origine ne change jamais :

`A/partage.php` :

```php
<?php
require_once __DIR__ . '/classes/Eleve.php';

// Version finale (étape 3) : Eleve est immuable, on crée un nouvel objet
$claire = new Eleve(3, 'Claire', 'Lemoine', '2002-05-08', 'Lyon', 17.10);

// Tableau : la fonction reçoit une copie
function demenagerTableau(array $eleve, string $ville): void
{
    $eleve['city'] = $ville;
}

$claireTableau = ['first_name' => 'Claire', 'city' => 'Lyon'];
demenagerTableau($claireTableau, 'Rennes');

// Objet immuable : la méthode renvoie un nouvel élève
$claireRennes = $claire->avecVille('Rennes');
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Partage des objets</title>
</head>
<body>
    <p>Tableau après demenagerTableau() : <?= $claireTableau['city'] ?></p>
    <p>Objet d'origine : <?= $claire->ville ?></p>
    <p>Nouvel objet : <?= $claireRennes->ville ?></p>
</body>
</html>
```

Un objet dont les propriétés ne peuvent plus changer après sa création est dit **immuable**. On peut le transmettre à n'importe quelle fonction sans risquer qu'elle le modifie : c'est le choix fait pour l'entité `Eleve` du site (exercice B.5).

---

## Partie B : Des classes pour accéder aux données

La correction présente l'état final du site, après l'exercice B.6. Arborescence :

```
site/
├── classes/
│   ├── Authentification.php
│   ├── CompteRepository.php
│   ├── DepartementRepository.php
│   ├── Eleve.php
│   ├── EleveRepository.php
│   ├── InscriptionRepository.php
│   ├── MatiereRepository.php
│   ├── NoteRepository.php
│   └── Validateur.php
├── includes/
│   ├── config.php, db.php, fonctions.php
│   ├── header.php, footer.php, sections-eleve.php
│   └── init.php
├── admin/ …
└── …
```

`requetes.php` et `auth.php` ont disparu. `fonctions.php` garde les fonctions générales : `e()`, `rediriger()`, `dateValide()`, `formaterDate()`, `formaterNote()`, `videEnNull()`, `pageIntrouvable()` et les messages flash.

### Exercice B.1 : Les premiers repositories

`classes/DepartementRepository.php` :

```php
<?php
class DepartementRepository
{
    public function __construct(private PDO $pdo)
    {
    }

    public function compter(): int
    {
        return (int) $this->pdo->query('SELECT COUNT(*) FROM department')->fetchColumn();
    }

    public function listerTout(): array
    {
        return $this->pdo->query('SELECT department_id, department_name FROM department ORDER BY department_name')->fetchAll();
    }

    public function existe(int $id): bool
    {
        $requete = $this->pdo->prepare('SELECT COUNT(*) FROM department WHERE department_id = ?');
        $requete->execute([$id]);
        return (int) $requete->fetchColumn() === 1;
    }
}
```

`classes/MatiereRepository.php` :

```php
<?php
class MatiereRepository
{
    public function __construct(private PDO $pdo)
    {
    }

    public function compter(): int
    {
        return (int) $this->pdo->query('SELECT COUNT(*) FROM subject')->fetchColumn();
    }

    public function listerTout(): array
    {
        return $this->pdo->query('SELECT subject_id, subject_name, department_id FROM subject ORDER BY subject_name')->fetchAll();
    }

    public function existe(int $id): bool
    {
        $requete = $this->pdo->prepare('SELECT COUNT(*) FROM subject WHERE subject_id = ?');
        $requete->execute([$id]);
        return (int) $requete->fetchColumn() === 1;
    }

    public function trouver(int $id): ?array
    {
        $requete = $this->pdo->prepare('
            SELECT s.subject_id, s.subject_name, s.department_id, d.department_name
            FROM subject AS s
            LEFT JOIN department AS d ON d.department_id = s.department_id
            WHERE s.subject_id = ?
        ');
        $requete->execute([$id]);
        $matiere = $requete->fetch();

        return $matiere === false ? null : $matiere;
    }

    public function listerAutresDuDepartement(int $idDepartement, int $idMatiere): array
    {
        $requete = $this->pdo->prepare('
            SELECT subject_id, subject_name
            FROM subject
            WHERE department_id = ? AND subject_id <> ?
            ORDER BY subject_name
        ');
        $requete->execute([$idDepartement, $idMatiere]);
        return $requete->fetchAll();
    }
}
```

`includes/init.php (version finale)` :

```php
<?php
// Inclus en premier par toutes les pages du site
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/fonctions.php';

require_once __DIR__ . '/../classes/Eleve.php';
require_once __DIR__ . '/../classes/Validateur.php';
require_once __DIR__ . '/../classes/DepartementRepository.php';
require_once __DIR__ . '/../classes/MatiereRepository.php';
require_once __DIR__ . '/../classes/EleveRepository.php';
require_once __DIR__ . '/../classes/NoteRepository.php';
require_once __DIR__ . '/../classes/InscriptionRepository.php';
require_once __DIR__ . '/../classes/CompteRepository.php';
require_once __DIR__ . '/../classes/Authentification.php';

$departementRepository = new DepartementRepository($pdo);
$matiereRepository = new MatiereRepository($pdo);
$eleveRepository = new EleveRepository($pdo);
$noteRepository = new NoteRepository($pdo);
$inscriptionRepository = new InscriptionRepository($pdo);
$compteRepository = new CompteRepository($pdo);
$auth = new Authentification($compteRepository);

session_start();
```

Exemple de conversion, dans `matiere.php` :

```php
// Avant
$matiere = $id === false ? null : trouverMatiere($pdo, $id);
$autresMatieres = autresMatieresDuDepartement($pdo, $matiere['department_id'], $id);

// Après
$matiere = $id === false ? null : $matiereRepository->trouver($id);
$autresMatieres = $matiereRepository->listerAutresDuDepartement($matiere['department_id'], $id);
```

La conversion est presque mécanique : on remplace `nomDeFonction($pdo, ` par `$repository->nomDeMethode(`. Les requêtes, les paramètres et les valeurs renvoyées ne changent pas.

### Exercice B.2 : `EleveRepository`

`classes/EleveRepository.php` :

```php
<?php
class EleveRepository
{
    // Colonnes autorisées pour le tri (liste blanche)
    public const COLONNES_TRIABLES = ['first_name', 'last_name', 'city', 'average_grade'];

    public function __construct(private PDO $pdo)
    {
    }

    public function compter(): int
    {
        return (int) $this->pdo->query('SELECT COUNT(*) FROM student')->fetchColumn();
    }

    public function lister(string $tri, string $ordre, int $limite, int $debut): array
    {
        // Par sécurité, la méthode vérifie elle-même ce qui sera écrit dans la requête
        if (!in_array($tri, self::COLONNES_TRIABLES, true)) {
            $tri = 'last_name';
        }
        $ordre = $ordre === 'desc' ? 'DESC' : 'ASC';

        $requete = $this->pdo->prepare("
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
    public function listerParNom(): array
    {
        return $this->pdo->query('
            SELECT student_id, first_name, last_name
            FROM student
            ORDER BY last_name, first_name
        ')->fetchAll();
    }

    // Exercice B.5 : renvoie une entité Eleve
    public function trouver(int $id): ?Eleve
    {
        $requete = $this->pdo->prepare('
            SELECT student_id, first_name, last_name, birth_date, email, phone_number, city, average_grade
            FROM student
            WHERE student_id = ?
        ');
        $requete->execute([$id]);
        $ligne = $requete->fetch();

        return $ligne === false ? null : Eleve::depuisLigne($ligne);
    }

    public function existe(int $id): bool
    {
        $requete = $this->pdo->prepare('SELECT COUNT(*) FROM student WHERE student_id = ?');
        $requete->execute([$id]);
        return (int) $requete->fetchColumn() === 1;
    }

    public function listerVilles(): array
    {
        return $this->pdo->query('SELECT DISTINCT city FROM student ORDER BY city')->fetchAll(PDO::FETCH_COLUMN);
    }

    public function rechercher(string $q, string $ville): array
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

        $requete = $this->pdo->prepare($sql);
        $requete->execute($valeurs);
        return $requete->fetchAll();
    }

    // Les élèves dont l'identifiant est dans la liste, en une seule requête
    public function trouverPlusieurs(array $ids): array
    {
        if (count($ids) === 0) {
            return [];
        }

        $marqueurs = implode(', ', array_fill(0, count($ids), '?'));
        $requete = $this->pdo->prepare("
            SELECT student_id, first_name, last_name
            FROM student
            WHERE student_id IN ($marqueurs)
        ");
        $requete->execute($ids);
        return $requete->fetchAll();
    }

    // Les élèves qui n'ont pas encore de compte
    public function listerSansCompte(): array
    {
        return $this->pdo->query('
            SELECT s.student_id, s.first_name, s.last_name
            FROM student AS s
            LEFT JOIN account AS a ON a.student_id = s.student_id
            WHERE a.account_id IS NULL
            ORDER BY s.last_name, s.first_name
        ')->fetchAll();
    }

    public function modifier(int $id, ?string $email, ?string $telephone, string $ville): void
    {
        $requete = $this->pdo->prepare('UPDATE student SET email = ?, phone_number = ?, city = ? WHERE student_id = ?');
        $requete->execute([$email, $telephone, $ville, $id]);
    }

    public function compterNotesEtInscriptions(int $id): array
    {
        $requete = $this->pdo->prepare('
            SELECT
                (SELECT COUNT(*) FROM note WHERE student_id = :id1) AS nombre_notes,
                (SELECT COUNT(*) FROM student_department WHERE student_id = :id2) AS nombre_inscriptions
        ');
        $requete->execute(['id1' => $id, 'id2' => $id]);
        return $requete->fetch();
    }

    public function supprimer(int $id): int
    {
        // Les notes, les inscriptions et le compte sont supprimés par ON DELETE CASCADE
        $requete = $this->pdo->prepare('DELETE FROM student WHERE student_id = ?');
        $requete->execute([$id]);
        return $requete->rowCount();
    }

    // Crée l'élève et son inscription dans une seule transaction
    public function ajouterAvecInscription(array $eleve, int $idDepartement): int
    {
        $this->pdo->beginTransaction();
        try {
            $requete = $this->pdo->prepare('
                INSERT INTO student (first_name, last_name, birth_date, email, phone_number, city)
                VALUES (:first_name, :last_name, :birth_date, :email, :phone_number, :city)
            ');
            $requete->execute($eleve);
            $idEleve = (int) $this->pdo->lastInsertId();

            $requete = $this->pdo->prepare('INSERT INTO student_department (student_id, department_id, enrollment_date) VALUES (?, ?, ?)');
            $requete->execute([$idEleve, $idDepartement, date('Y-m-d')]);

            $this->pdo->commit();
        } catch (PDOException $e) {
            $this->pdo->rollBack();
            throw $e;
        }

        return $idEleve;
    }
}
```

- `COLONNES_TRIABLES` devient une constante **publique** de la classe : `eleves.php` peut s'en servir (`EleveRepository::COLONNES_TRIABLES`), et la méthode `lister()` la lit avec `self::` ;
- `trouver()` renvoie ici un objet `Eleve` : c'est la version de l'exercice B.5. À l'exercice B.2, elle renvoie encore un tableau, comme la fonction qu'elle remplace ;
- `ajouterAvecInscription()` écrit elle-même l'`INSERT` dans `student_department`, au lieu d'appeler `InscriptionRepository` : un repository qui dépendrait d'un autre compliquerait leur création dans `init.php`. Les deux solutions se défendent.

### Exercice B.3 : Plus de `requetes.php`

`classes/NoteRepository.php` :

```php
<?php
class NoteRepository
{
    public function __construct(private PDO $pdo)
    {
    }

    public function trouver(int $id): ?array
    {
        $requete = $this->pdo->prepare('SELECT note_id, student_id, subject_id, grade, note_date FROM note WHERE note_id = ?');
        $requete->execute([$id]);
        $note = $requete->fetch();

        return $note === false ? null : $note;
    }

    public function listerParEleve(int $idEleve): array
    {
        $requete = $this->pdo->prepare('
            SELECT n.note_id, n.grade, n.note_date, s.subject_id, s.subject_name
            FROM note AS n
            INNER JOIN subject AS s ON s.subject_id = n.subject_id
            WHERE n.student_id = ?
            ORDER BY n.note_date DESC
        ');
        $requete->execute([$idEleve]);
        return $requete->fetchAll();
    }

    public function moyennesParMatiere(int $idEleve): array
    {
        $requete = $this->pdo->prepare('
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

    public function elevesDeLaMatiere(int $idMatiere): array
    {
        $requete = $this->pdo->prepare('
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

    public function supprimer(int $idNote, int $idEleve): void
    {
        $this->pdo->beginTransaction();
        try {
            $requete = $this->pdo->prepare('DELETE FROM note WHERE note_id = ?');
            $requete->execute([$idNote]);

            $this->mettreAJourMoyenne($idEleve);

            $this->pdo->commit();
        } catch (PDOException $e) {
            $this->pdo->rollBack();
            throw $e;
        }
    }

    // Privée : appelée seulement par ajouter() et supprimer()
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

`classes/InscriptionRepository.php` :

```php
<?php
class InscriptionRepository
{
    public function __construct(private PDO $pdo)
    {
    }

    // Les départements d'un élève
    public function listerParEleve(int $idEleve): array
    {
        $requete = $this->pdo->prepare('
            SELECT d.department_id, d.department_name, sd.enrollment_date
            FROM student_department AS sd
            INNER JOIN department AS d ON d.department_id = sd.department_id
            WHERE sd.student_id = ?
            ORDER BY sd.enrollment_date
        ');
        $requete->execute([$idEleve]);
        return $requete->fetchAll();
    }

    public function estInscrit(int $idEleve, int $idDepartement): bool
    {
        $requete = $this->pdo->prepare('SELECT COUNT(*) FROM student_department WHERE student_id = ? AND department_id = ?');
        $requete->execute([$idEleve, $idDepartement]);
        return (int) $requete->fetchColumn() > 0;
    }

    public function inscrire(int $idEleve, int $idDepartement, string $date): void
    {
        $requete = $this->pdo->prepare('INSERT INTO student_department (student_id, department_id, enrollment_date) VALUES (?, ?, ?)');
        $requete->execute([$idEleve, $idDepartement, $date]);
    }
}
```

`classes/CompteRepository.php` :

```php
<?php
class CompteRepository
{
    public function __construct(private PDO $pdo)
    {
    }

    public function trouverParEmail(string $email): ?array
    {
        $requete = $this->pdo->prepare('
            SELECT account_id, email, password, display_name, role, student_id
            FROM account
            WHERE email = ?
        ');
        $requete->execute([$email]);
        $compte = $requete->fetch();

        return $compte === false ? null : $compte;
    }

    public function trouver(int $id): ?array
    {
        $requete = $this->pdo->prepare('
            SELECT account_id, email, password, display_name, role, student_id
            FROM account
            WHERE account_id = ?
        ');
        $requete->execute([$id]);
        $compte = $requete->fetch();

        return $compte === false ? null : $compte;
    }

    public function listerTout(): array
    {
        return $this->pdo->query('
            SELECT a.account_id, a.email, a.display_name, a.role, a.student_id, s.first_name, s.last_name
            FROM account AS a
            LEFT JOIN student AS s ON s.student_id = a.student_id
            ORDER BY a.role, a.display_name
        ')->fetchAll();
    }

    public function emailExiste(string $email): bool
    {
        $requete = $this->pdo->prepare('SELECT COUNT(*) FROM account WHERE email = ?');
        $requete->execute([$email]);
        return (int) $requete->fetchColumn() > 0;
    }

    public function modifierMotDePasse(int $idCompte, string $hachage): void
    {
        $requete = $this->pdo->prepare('UPDATE account SET password = ? WHERE account_id = ?');
        $requete->execute([$hachage, $idCompte]);
    }

    public function creer(string $email, string $hachage, string $nom, string $role, ?int $idEleve): int
    {
        $requete = $this->pdo->prepare('
            INSERT INTO account (email, password, display_name, role, student_id)
            VALUES (?, ?, ?, ?, ?)
        ');
        $requete->execute([$email, $hachage, $nom, $role, $idEleve]);
        return (int) $this->pdo->lastInsertId();
    }
}
```

Correspondance entre les anciennes fonctions et les nouvelles méthodes :

| Fonction de `requetes.php` | Méthode |
|---|---|
| `compterEleves($pdo)` | `$eleveRepository->compter()` |
| `listerEleves($pdo, …)` | `$eleveRepository->lister(…)` |
| `trouverEleve($pdo, $id)` | `$eleveRepository->trouver($id)` |
| `elevesParIds($pdo, $ids)` | `$eleveRepository->trouverPlusieurs($ids)` |
| `elevesSansCompte($pdo)` | `$eleveRepository->listerSansCompte()` |
| `ajouterEleve($pdo, …)` | `$eleveRepository->ajouterAvecInscription(…)` |
| `notesEleve($pdo, $id)` | `$noteRepository->listerParEleve($id)` |
| `elevesDeLaMatiere($pdo, $id)` | `$noteRepository->elevesDeLaMatiere($id)` |
| `ajouterNote($pdo, …)`, `supprimerNote($pdo, …)` | `$noteRepository->ajouter(…)`, `->supprimer(…)` |
| `mettreAJourMoyenne($pdo, $id)` | méthode privée de `NoteRepository` |
| `departementsEleve($pdo, $id)` | `$inscriptionRepository->listerParEleve($id)` |
| `estInscrit()`, `inscrireEleve()` | `$inscriptionRepository->estInscrit()`, `->inscrire()` |
| `trouverCompteParEmail()`, `listerComptes()`, `creerCompte()`… | `$compteRepository->trouverParEmail()`, `->listerTout()`, `->creer()`… |

Pour vérifier qu'aucune page n'utilise plus `$pdo`, une recherche dans VS Code (`Ctrl + Maj + F`) sur `$pdo` ne doit trouver que `db.php`, `init.php` et les classes.

`mettreAJourMoyenne()` est privée : une page qui essaierait de l'appeler obtiendrait `Error: Call to private method NoteRepository::mettreAJourMoyenne()`. La moyenne ne peut plus être mise à jour qu'en même temps qu'une note est ajoutée ou supprimée, ce qui protège la cohérence des données.

### Exercice B.4 : Une classe pour l'utilisateur connecté

`classes/Authentification.php` :

```php
<?php
class Authentification
{
    public function __construct(private CompteRepository $comptes)
    {
    }

    // Seule méthode qui a besoin de la base : elle utilise un objet
    public function connecter(string $email, string $motDePasse): ?array
    {
        $compte = $this->comptes->trouverParEmail($email);

        if ($compte === null || !password_verify($motDePasse, $compte['password'])) {
            return null;
        }

        // Nouvel identifiant de session à chaque connexion (fixation de session)
        session_regenerate_id(true);

        $_SESSION['utilisateur'] = [
            'id' => $compte['account_id'],
            'nom' => $compte['display_name'],
            'role' => $compte['role'],
            'student_id' => $compte['student_id'],
        ];

        return $_SESSION['utilisateur'];
    }

    // Les méthodes suivantes ne lisent que la session : elles sont statiques,
    // et peuvent être appelées partout, y compris dans header.php
    public static function deconnecter(): void
    {
        $_SESSION = [];
        session_destroy();
    }

    public static function utilisateur(): ?array
    {
        return $_SESSION['utilisateur'] ?? null;
    }

    public static function aLeRole(array $roles): bool
    {
        $utilisateur = self::utilisateur();
        return $utilisateur !== null && in_array($utilisateur['role'], $roles, true);
    }

    public static function exigerConnexion(): array
    {
        $utilisateur = self::utilisateur();

        if ($utilisateur === null) {
            $_SESSION['retour'] = $_SERVER['REQUEST_URI'];
            ajouterFlash('erreur', 'Connectez-vous pour accéder à cette page.');
            rediriger('connexion.php');
        }

        return $utilisateur;
    }

    public static function exigerRole(array $roles): array
    {
        $utilisateur = self::exigerConnexion();

        if (!in_array($utilisateur['role'], $roles, true)) {
            http_response_code(403);
            $titre = 'Accès refusé';
            $pageActive = '';
            require __DIR__ . '/../includes/header.php';
            echo '<h1>Accès refusé</h1>';
            echo '<p>Vous n\'avez pas les droits nécessaires pour accéder à cette page.</p>';
            require __DIR__ . '/../includes/footer.php';
            exit;
        }

        return $utilisateur;
    }

    public static function libelleRole(string $role): string
    {
        return match ($role) {
            'student' => 'Élève',
            'teacher' => 'Enseignant',
            'admin' => 'Administrateur',
            default => $role,
        };
    }
}
```

`connexion.php` :

```php
<?php
require_once __DIR__ . '/includes/init.php';

// Déjà connecté : rien à faire ici
if (Authentification::utilisateur() !== null) {
    rediriger('index.php');
}

$erreur = '';
$email = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = trim($_POST['email'] ?? '');
    $motDePasse = $_POST['mot_de_passe'] ?? '';

    $utilisateur = $auth->connecter($email, $motDePasse);

    if ($utilisateur !== null) {
        ajouterFlash('succes', 'Bienvenue, ' . $utilisateur['nom'] . ' !');

        // Page demandée avant la connexion, sinon page d'accueil du rôle
        $pageParDefaut = $utilisateur['role'] === 'student' ? 'mon-espace.php' : 'index.php';
        $retour = $_SESSION['retour'] ?? BASE_URL . $pageParDefaut;
        unset($_SESSION['retour']);

        header('Location: ' . $retour);
        exit;
    }

    $erreur = 'Email ou mot de passe incorrect.';
}

$titre = 'Connexion';
$pageActive = '';
require __DIR__ . '/includes/header.php';
?>

<h1>Connexion</h1>

<?php if ($erreur !== ''): ?>
    <p class="flash erreur"><?= $erreur ?></p>
<?php endif; ?>

<form method="post" class="connexion">
    <p>
        <label for="email">Email</label>
        <input type="email" id="email" name="email" value="<?= e($email) ?>" required autocomplete="username">
    </p>
    <p>
        <label for="mot_de_passe">Mot de passe</label>
        <input type="password" id="mot_de_passe" name="mot_de_passe" required autocomplete="current-password">
    </p>
    <button type="submit">Se connecter</button>
</form>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

- les méthodes statiques s'appellent partout sans objet : `Authentification::aLeRole(['admin'])` dans `header.php` et `sections-eleve.php`, `Authentification::exigerRole([...])` en haut des pages ;
- `exigerRole()` inclut `header.php` depuis une méthode de la classe : c'est possible parce que l'en-tête n'utilise que des méthodes statiques, et les variables `$titre` et `$pageActive`, définies dans la méthode ;
- `connecter()` a besoin du repository des comptes, reçu dans le constructeur : c'est la seule méthode d'objet, appelée avec `$auth->connecter(…)` ;
- `deconnexion.php` remplace ses deux lignes par `Authentification::deconnecter();` ;
- `libelleRole()` a aussi été rangée dans la classe, en méthode statique.

Une organisation entièrement statique, ou entièrement en méthodes d'objet avec `$auth` passé à `pageIntrouvable()`, est aussi possible. Le mélange retenu ici correspond à la règle : statique quand la méthode n'a besoin d'aucune propriété de l'objet.

### Exercice B.5 : Des entités

`classes/Eleve.php` :

```php
<?php
// Entité : un élève, tel qu'il est lu dans la table student
class Eleve
{
    public function __construct(
        public readonly int $id,
        public readonly string $prenom,
        public readonly string $nom,
        public readonly string $dateNaissance,
        public readonly string $ville,
        public readonly ?string $email = null,
        public readonly ?string $telephone = null,
        public readonly ?float $moyenne = null,
    ) {
    }

    public static function depuisLigne(array $ligne): self
    {
        return new self(
            $ligne['student_id'],
            $ligne['first_name'],
            $ligne['last_name'],
            $ligne['birth_date'],
            $ligne['city'],
            $ligne['email'] ?? null,
            $ligne['phone_number'] ?? null,
            // average_grade arrive en chaîne (DECIMAL) ou null
            $ligne['average_grade'] === null ? null : (float) $ligne['average_grade'],
        );
    }

    public function nomComplet(): string
    {
        return $this->prenom . ' ' . $this->nom;
    }

    public function estAdmis(): bool
    {
        return $this->moyenne !== null && $this->moyenne >= 10;
    }

    public function moyenneAffichee(): string
    {
        if ($this->moyenne === null) {
            return 'aucune note';
        }
        return number_format($this->moyenne, 2, ',', ' ') . ' / 20';
    }
}
```

`includes/sections-eleve.php` :

```php
<?php
// Sections communes à eleve.php et mon-espace.php
// Variables attendues : $eleve, $departements, $notes, $moyennes
?>
<ul>
    <li>Date de naissance : <?= formaterDate($eleve->dateNaissance) ?></li>
    <li>Ville : <?= e($eleve->ville) ?></li>
    <li>Email : <?= e($eleve->email ?? 'non renseigné') ?></li>
    <li>Téléphone : <?= e($eleve->telephone ?? 'non renseigné') ?></li>
    <li>Moyenne : <?= $eleve->moyenneAffichee() ?></li>
</ul>

<h2>Départements</h2>
<?php if (count($departements) === 0): ?>
    <p class="info">Aucune inscription dans un département.</p>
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
            <?php if (Authentification::aLeRole(['teacher', 'admin'])): ?>
                <th></th>
            <?php endif; ?>
        </tr>
        <?php foreach ($notes as $note): ?>
            <tr>
                <td><?= formaterDate($note['note_date']) ?></td>
                <td><a href="<?= BASE_URL ?>matiere.php?id=<?= $note['subject_id'] ?>"><?= e($note['subject_name']) ?></a></td>
                <td><?= formaterNote($note['grade']) ?></td>
                <?php if (Authentification::aLeRole(['teacher', 'admin'])): ?>
                    <td>
                        <form class="en-ligne" method="post" action="<?= BASE_URL ?>admin/supprimer-note.php">
                            <input type="hidden" name="note_id" value="<?= $note['note_id'] ?>">
                            <button type="submit">Supprimer</button>
                        </form>
                    </td>
                <?php endif; ?>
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
```

`eleve.php` :

```php
<?php
require_once __DIR__ . '/includes/init.php';
$utilisateur = Authentification::exigerRole(['teacher', 'admin']);

$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
$eleve = $id === false ? null : $eleveRepository->trouver($id);

if ($eleve === null) {
    pageIntrouvable('Cet élève n\'existe pas.');
}

// Derniers élèves consultés (A.4) : le plus récent en tête, sans doublon, 5 au plus
$consultes = $_SESSION['derniers_eleves'] ?? [];
$consultes = array_diff($consultes, [$id]);          // retire l'élève s'il y était déjà
array_unshift($consultes, $id);                      // l'ajoute en tête
$_SESSION['derniers_eleves'] = array_slice($consultes, 0, 5);

$departements = $inscriptionRepository->listerParEleve($id);
$notes = $noteRepository->listerParEleve($id);
$moyennes = $noteRepository->moyennesParMatiere($id);

$titre = $eleve->nomComplet();
$pageActive = 'eleves';
require __DIR__ . '/includes/header.php';
?>

<h1><?= e($eleve->nomComplet()) ?></h1>

<p class="actions">
    <a href="<?= BASE_URL ?>recherche.php?ville=<?= urlencode($eleve->ville) ?>">Voir les élèves de <?= e($eleve->ville) ?></a>
    <?php if (Authentification::aLeRole(['admin'])): ?>
        <a href="<?= BASE_URL ?>admin/modifier-eleve.php?id=<?= $eleve->id ?>">Modifier</a>
        <a href="<?= BASE_URL ?>admin/supprimer-eleve.php?id=<?= $eleve->id ?>">Supprimer l'élève</a>
    <?php endif; ?>
</p>

<?php require __DIR__ . '/includes/sections-eleve.php'; ?>

<p><a href="<?= BASE_URL ?>eleves.php">Retour à la liste des élèves</a></p>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

- dans le site, `nomComplet()` renvoie `Claire Lemoine` (sans majuscules), pour les titres et les messages. Une méthode de la classe peut être adaptée à ce dont le site a besoin ;
- `$eleve->email ?? 'non renseigné'` fonctionne avec une propriété `null`, comme avec une clé de tableau ;
- les pages qui reçoivent des **listes** d'élèves (`lister()`, `rechercher()`, `listerParNom()`…) gardent des tableaux. Dans `admin/ajouter-note.php`, la variable de la boucle des élèves a été renommée `$ligne` : `$eleve` désigne maintenant un objet `Eleve` dans la même page ;
- une erreur fréquente : oublier une page qui utilise `trouver()`. Le message est alors `Error: Cannot use object of type Eleve as array`, avec le fichier et la ligne. Les pages concernées sont `eleve.php`, `mon-espace.php`, `admin/modifier-eleve.php`, `admin/supprimer-eleve.php`, `admin/ajouter-note.php` et `admin/creer-compte.php`.

### Exercice B.6 : Une classe de validation

`classes/Validateur.php` :

```php
<?php
class Validateur
{
    private array $erreurs = [];

    // Enregistre une erreur, sauf si le champ en a déjà une
    private function ajouterErreur(string $champ, string $message): void
    {
        if (!isset($this->erreurs[$champ])) {
            $this->erreurs[$champ] = $message;
        }
    }

    public function obligatoire(string $champ, string $valeur, string $libelle): void
    {
        if ($valeur === '') {
            $this->ajouterErreur($champ, "$libelle est obligatoire.");
        }
    }

    public function longueurMax(string $champ, string $valeur, int $maximum, string $libelle): void
    {
        if (mb_strlen($valeur) > $maximum) {
            $this->ajouterErreur($champ, "$libelle ne doit pas dépasser $maximum caractères.");
        }
    }

    public function emailFacultatif(string $champ, string $valeur): void
    {
        if ($valeur !== '' && filter_var($valeur, FILTER_VALIDATE_EMAIL) === false) {
            $this->ajouterErreur($champ, "L'adresse email n'est pas valide.");
        }
    }

    public function telephoneFacultatif(string $champ, string $valeur): void
    {
        if ($valeur !== '' && preg_match('/^0[0-9]{9}$/', $valeur) !== 1) {
            $this->ajouterErreur($champ, 'Le téléphone doit contenir 10 chiffres et commencer par 0.');
        }
    }

    public function date(string $champ, string $valeur): void
    {
        if (!dateValide($valeur)) {
            $this->ajouterErreur($champ, 'La date n\'est pas valide.');
        }
    }

    public function dateDansLePasse(string $champ, string $valeur): void
    {
        if ($valeur > date('Y-m-d')) {
            $this->ajouterErreur($champ, 'La date ne peut pas être dans le futur.');
        }
    }

    // L'identifiant doit être un entier qui fait partie de la liste
    public function entierDansListe(string $champ, string $valeur, array $idsAutorises, string $message): void
    {
        $id = filter_var($valeur, FILTER_VALIDATE_INT);
        if ($id === false || !in_array($id, $idsAutorises, true)) {
            $this->ajouterErreur($champ, $message);
        }
    }

    public function noteSur20(string $champ, string $valeur): void
    {
        $note = filter_var(str_replace(',', '.', $valeur), FILTER_VALIDATE_FLOAT, [
            'options' => ['min_range' => 0, 'max_range' => 20],
        ]);
        if ($note === false) {
            $this->ajouterErreur($champ, 'La note doit être un nombre entre 0 et 20.');
        }
    }

    public function estValide(): bool
    {
        return count($this->erreurs) === 0;
    }

    public function erreurs(): array
    {
        return $this->erreurs;
    }

    public function erreur(string $champ): ?string
    {
        return $this->erreurs[$champ] ?? null;
    }
}
```

`admin/modifier-eleve.php` :

```php
<?php
require_once __DIR__ . '/../includes/init.php';
$utilisateur = Authentification::exigerRole(['admin']);

$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
$eleve = $id === false ? null : $eleveRepository->trouver($id);

if ($eleve === null) {
    pageIntrouvable('Cet élève n\'existe pas.');
}

// Valeurs de départ : celles de l'élève
$email = $eleve->email ?? '';
$telephone = $eleve->telephone ?? '';
$ville = $eleve->ville;
$validateur = new Validateur();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = trim($_POST['email'] ?? '');
    $telephone = trim($_POST['phone_number'] ?? '');
    $ville = trim($_POST['city'] ?? '');

    $validateur->emailFacultatif('email', $email);
    $validateur->telephoneFacultatif('phone_number', $telephone);
    $validateur->obligatoire('city', $ville, 'La ville');
    $validateur->longueurMax('city', $ville, 50, 'La ville');

    if ($validateur->estValide()) {
        $eleveRepository->modifier($id, videEnNull($email), videEnNull($telephone), $ville);
        ajouterFlash('succes', 'Les informations ont été mises à jour.');
        rediriger('eleve.php?id=' . $id);
    }
}

$titre = 'Modifier ' . $eleve->nomComplet();
$pageActive = 'eleves';
require __DIR__ . '/../includes/header.php';
?>

<h1>Modifier <?= e($eleve->nomComplet()) ?></h1>

<form method="post" novalidate>
    <p>
        <label for="email">Email</label>
        <input type="email" id="email" name="email" value="<?= e($email) ?>">
        <?php if ($validateur->erreur('email') !== null): ?>
            <span class="erreur"><?= $validateur->erreur('email') ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="phone_number">Téléphone</label>
        <input type="text" id="phone_number" name="phone_number" value="<?= e($telephone) ?>">
        <?php if ($validateur->erreur('phone_number') !== null): ?>
            <span class="erreur"><?= $validateur->erreur('phone_number') ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="city">Ville</label>
        <input type="text" id="city" name="city" value="<?= e($ville) ?>">
        <?php if ($validateur->erreur('city') !== null): ?>
            <span class="erreur"><?= $validateur->erreur('city') ?></span>
        <?php endif; ?>
    </p>
    <p class="actions">
        <button type="submit">Enregistrer</button>
        <a href="<?= BASE_URL ?>eleve.php?id=<?= $id ?>">Annuler</a>
    </p>
</form>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

`admin/ajouter-note.php` :

```php
<?php
require_once __DIR__ . '/../includes/init.php';
$utilisateur = Authentification::exigerRole(['teacher', 'admin']);

$eleves = $eleveRepository->listerParNom();
$matieres = $matiereRepository->listerTout();

// Affiche l'erreur d'un champ, s'il en a une
function afficherErreur(Validateur $validateur, string $champ): void
{
    if ($validateur->erreur($champ) !== null) {
        echo '<span class="erreur">' . $validateur->erreur($champ) . '</span>';
    }
}

$valeurs = ['student_id' => '', 'subject_id' => '', 'grade' => '', 'note_date' => ''];
$validateur = new Validateur();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    foreach ($valeurs as $champ => $vide) {
        $valeurs[$champ] = trim($_POST[$champ] ?? '');
    }

    // Les identifiants autorisés sont ceux des listes affichées
    $validateur->entierDansListe('student_id', $valeurs['student_id'], array_column($eleves, 'student_id'), 'Choisissez un élève dans la liste.');
    $validateur->entierDansListe('subject_id', $valeurs['subject_id'], array_column($matieres, 'subject_id'), 'Choisissez une matière dans la liste.');
    $validateur->noteSur20('grade', $valeurs['grade']);
    $validateur->date('note_date', $valeurs['note_date']);
    $validateur->dateDansLePasse('note_date', $valeurs['note_date']);

    if ($validateur->estValide()) {
        $studentId = (int) $valeurs['student_id'];
        $grade = (float) str_replace(',', '.', $valeurs['grade']);

        // Insertion et mise à jour de la moyenne, dans une transaction
        $idNote = $noteRepository->ajouter($studentId, (int) $valeurs['subject_id'], $grade, $valeurs['note_date']);

        $eleve = $eleveRepository->trouver($studentId);
        ajouterFlash(
            'succes',
            "La note n° $idNote de {$eleve->nomComplet()} a bien été enregistrée.",
            BASE_URL . 'eleve.php?id=' . $studentId
        );
        rediriger('admin/ajouter-note.php');
    }
}

$titre = 'Ajouter une note';
$pageActive = 'ajouter-note';
require __DIR__ . '/../includes/header.php';
?>

<h1>Ajouter une note</h1>

<form method="post" novalidate>
    <p>
        <label for="student_id">Élève</label>
        <select id="student_id" name="student_id">
            <option value="">Choisissez…</option>
            <?php foreach ($eleves as $ligne): ?>
                <option value="<?= $ligne['student_id'] ?>" <?= (string) $ligne['student_id'] === $valeurs['student_id'] ? 'selected' : '' ?>>
                    <?= e($ligne['last_name'] . ' ' . $ligne['first_name']) ?>
                </option>
            <?php endforeach; ?>
        </select>
        <?php afficherErreur($validateur, 'student_id'); ?>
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
        <?php afficherErreur($validateur, 'subject_id'); ?>
    </p>

    <p>
        <label for="grade">Note sur 20</label>
        <input type="text" id="grade" name="grade" value="<?= e($valeurs['grade']) ?>">
        <?php afficherErreur($validateur, 'grade'); ?>
    </p>

    <p>
        <label for="note_date">Date</label>
        <input type="date" id="note_date" name="note_date" value="<?= e($valeurs['note_date']) ?>" max="<?= date('Y-m-d') ?>">
        <?php afficherErreur($validateur, 'note_date'); ?>
    </p>

    <button type="submit">Enregistrer</button>
</form>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

- `ajouterErreur()` est **privée** : c'est elle qui applique la règle « une seule erreur par champ », et toutes les méthodes publiques passent par elle. Avec une note vide et une date dans le futur, la page affiche une erreur pour la note et une pour la date, jamais deux pour le même champ ;
- `entierDansListe()` reçoit la liste des identifiants autorisés : la page lui passe `array_column($eleves, 'student_id')`, la liste déjà lue pour la liste déroulante. Plus besoin de `existe()` : aucune requête supplémentaire ;
- `Validateur` utilise la fonction `dateValide()` de `fonctions.php`. Une classe peut appeler une fonction ordinaire, à condition que son fichier soit inclus avant ;
- la validation ne fait que **vérifier**. La conversion de la note (`str_replace()` puis `(float)`) reste dans la page, une fois la saisie validée.

Résultats des tests : un envoi avec l'élève `999`, la matière `abc`, la note `25` et la date `2026-02-30` affiche les quatre erreurs ; un 15,5 pour David Berger donne le message flash `La note n° 105 de David Berger a bien été enregistrée.` et sa moyenne passe de 9,75 à 11,67.
