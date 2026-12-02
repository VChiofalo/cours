# Corrections des exercices

**Tests.** Comme pour les parties précédentes, les corrections ont été exécutées avec PHP 8.3 sur une copie SQLite de `scholar`, avec la table `account` et la colonne `photo`, sur un serveur PHP local. Les vérifications ont porté sur le routeur MVC (routes, 404, 403, 405, connexion, ajout et suppression de notes), le chargement automatique et les espaces de noms, le gestionnaire d'exceptions, les exports CSV, les envois d'images (sans fichier, faux JPEG, fichier de plus de 1 Mo, image valide, remplacement et suppression), et les jetons CSRF (requête sans jeton, ancien jeton après la connexion, attributs du cookie).

Trois points ne peuvent pas être vérifiés avec le serveur intégré de PHP, et restent à tester sous WampServer :

- les fichiers `.htaccess` (`Require all denied`, et la règle du dossier `uploads/`) ;
- l'effet de `SameSite=Lax` entre `localhost` et `127.0.0.1` (exercice D.3), qui dépend du navigateur ;
- l'ouverture des exports CSV dans Excel.

Les codes d'erreur MySQL `1062` et `1452` restent ceux des parties précédentes.

---

## Partie A : Le modèle MVC

La correction présente l'état final du dossier `mvc`, après l'exercice A.4.

### Exercice A.1 : Le squelette

`mvc/index.php` :

```php
<?php
require_once __DIR__ . '/src/init.php';

// La table des routes : nom de la page => [contrôleur, méthode, méthodes HTTP acceptées]
$routes = [
    'accueil' => [AccueilControleur::class, 'index', ['GET']],
    'matieres' => [MatiereControleur::class, 'liste', ['GET']],
    'matiere' => [MatiereControleur::class, 'fiche', ['GET']],
    'eleves' => [EleveControleur::class, 'liste', ['GET']],
    'eleve' => [EleveControleur::class, 'fiche', ['GET']],
    'mon-espace' => [EleveControleur::class, 'monEspace', ['GET']],
    'connexion' => [ConnexionControleur::class, 'connexion', ['GET', 'POST']],
    'deconnexion' => [ConnexionControleur::class, 'deconnexion', ['POST']],
    'ajouter-note' => [NoteControleur::class, 'ajouter', ['GET', 'POST']],
    'supprimer-note' => [NoteControleur::class, 'supprimer', ['POST']],
];

$page = $_GET['page'] ?? 'accueil';

// La valeur reçue ne sert qu'à choisir une entrée de la liste blanche
if (!array_key_exists($page, $routes)) {
    pageIntrouvable("La page demandée n'existe pas.");
}

[$classe, $methode, $methodesHttp] = $routes[$page];

// Exercice A.4 : méthode HTTP non prévue pour cette route
if (!in_array($_SERVER['REQUEST_METHOD'], $methodesHttp, true)) {
    http_response_code(405);
    afficherVue('erreurs/405', ['titre' => 'Méthode non autorisée', 'pageActive' => '']);
    exit;
}

$controleur = new $classe($pdo);
$controleur->$methode();
```

`src/init.php` :

```php
<?php
require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../config/db.php';
require_once __DIR__ . '/fonctions.php';

// Modèle
require_once __DIR__ . '/modeles/Eleve.php';
require_once __DIR__ . '/modeles/DepartementRepository.php';
require_once __DIR__ . '/modeles/MatiereRepository.php';
require_once __DIR__ . '/modeles/EleveRepository.php';
require_once __DIR__ . '/modeles/NoteRepository.php';
require_once __DIR__ . '/modeles/InscriptionRepository.php';
require_once __DIR__ . '/modeles/CompteRepository.php';

// Outils
require_once __DIR__ . '/outils/Authentification.php';
require_once __DIR__ . '/outils/Validateur.php';

// Contrôleurs
require_once __DIR__ . '/controleurs/AccueilControleur.php';
require_once __DIR__ . '/controleurs/MatiereControleur.php';
require_once __DIR__ . '/controleurs/EleveControleur.php';
require_once __DIR__ . '/controleurs/ConnexionControleur.php';
require_once __DIR__ . '/controleurs/NoteControleur.php';

session_start();
```

`src/fonctions.php` :

```php
<?php
// ---------------------------------------------------------------------
// Adresses, redirections et vues
// ---------------------------------------------------------------------

// Adresse d'une page du site : index.php?page=…
function url(string $page, array $parametres = []): string
{
    return BASE_URL . 'index.php?' . http_build_query(['page' => $page] + $parametres);
}

function rediriger(string $page, array $parametres = []): void
{
    header('Location: ' . url($page, $parametres));
    exit;
}

// Affiche une vue dans le gabarit commun
function afficherVue(string $vue, array $donnees = []): void
{
    // Chaque clé du tableau devient une variable : 'eleve' => … donne $eleve
    extract($donnees);

    // On capture le HTML de la vue au lieu de l'envoyer tout de suite…
    ob_start();
    require __DIR__ . '/../vues/' . $vue . '.php';
    $contenu = ob_get_clean();

    // … puis on l'affiche à l'intérieur du gabarit commun
    require __DIR__ . '/../vues/layout.php';
}

function pageIntrouvable(string $message): void
{
    http_response_code(404);
    afficherVue('erreurs/404', ['titre' => 'Page introuvable', 'pageActive' => '', 'message' => $message]);
    exit;
}

// ---------------------------------------------------------------------
// Fonctions reprises du site
// ---------------------------------------------------------------------

function e(?string $texte): string
{
    return htmlspecialchars($texte ?? '');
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

    return checkdate($mois, $jour, $annee)
        && sprintf('%04d-%02d-%02d', $annee, $mois, $jour) === $date;
}

function formaterDate(string $date): string
{
    $morceaux = explode('-', $date);
    return $morceaux[2] . '/' . $morceaux[1] . '/' . $morceaux[0];
}

function formaterNote(?string $note): string
{
    if ($note === null) {
        return '—';
    }
    return number_format((float) $note, 2, ',', ' ');
}

function videEnNull(string $valeur): ?string
{
    return $valeur === '' ? null : $valeur;
}

function ajouterFlash(string $type, string $message, ?string $lien = null): void
{
    $_SESSION['flash'][] = ['type' => $type, 'message' => $message, 'lien' => $lien];
}

function recupererFlashs(): array
{
    $messages = $_SESSION['flash'] ?? [];
    unset($_SESSION['flash']);
    return $messages;
}
```

`vues/layout.php` :

```php
<?php $utilisateurEnTete = Authentification::utilisateur(); ?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title><?= e($titre) ?> · <?= NOM_SITE ?></title>
    <link rel="stylesheet" href="<?= BASE_URL ?>css/style.css">
</head>
<body>
    <header>
        <a class="logo" href="<?= url('accueil') ?>"><?= NOM_SITE ?></a>
        <nav>
            <a href="<?= url('accueil') ?>" class="<?= $pageActive === 'accueil' ? 'actif' : '' ?>">Accueil</a>
            <a href="<?= url('matieres') ?>" class="<?= $pageActive === 'matieres' ? 'actif' : '' ?>">Matières</a>
            <?php if (Authentification::aLeRole(['student'])): ?>
                <a href="<?= url('mon-espace') ?>" class="<?= $pageActive === 'mon-espace' ? 'actif' : '' ?>">Mon espace</a>
            <?php endif; ?>
            <?php if (Authentification::aLeRole(['teacher', 'admin'])): ?>
                <a href="<?= url('eleves') ?>" class="<?= $pageActive === 'eleves' ? 'actif' : '' ?>">Élèves</a>
                <a href="<?= url('ajouter-note') ?>" class="<?= $pageActive === 'ajouter-note' ? 'actif' : '' ?>">Ajouter une note</a>
            <?php endif; ?>
        </nav>
        <div class="utilisateur">
            <?php if ($utilisateurEnTete !== null): ?>
                <span><?= e($utilisateurEnTete['nom']) ?></span>
                <form class="en-ligne" method="post" action="<?= url('deconnexion') ?>">
                    <button type="submit">Se déconnecter</button>
                </form>
            <?php else: ?>
                <a href="<?= url('connexion') ?>">Se connecter</a>
            <?php endif; ?>
        </div>
    </header>
    <main>
        <?php foreach (recupererFlashs() as $flash): ?>
            <p class="flash <?= e($flash['type']) ?>">
                <?= e($flash['message']) ?>
                <?php if ($flash['lien'] !== null): ?>
                    <a href="<?= e($flash['lien']) ?>">Voir</a>
                <?php endif; ?>
            </p>
        <?php endforeach; ?>

        <?= $contenu ?>
    </main>
    <footer>© <?= date('Y') ?> · <?= NOM_SITE ?></footer>
</body>
</html>
```

`src/controleurs/AccueilControleur.php` :

```php
<?php
class AccueilControleur
{
    private EleveRepository $eleves;
    private DepartementRepository $departements;
    private MatiereRepository $matieres;

    public function __construct(PDO $pdo)
    {
        $this->eleves = new EleveRepository($pdo);
        $this->departements = new DepartementRepository($pdo);
        $this->matieres = new MatiereRepository($pdo);
    }

    public function index(): void
    {
        afficherVue('accueil', [
            'titre' => 'Accueil',
            'pageActive' => 'accueil',
            'nombreEleves' => $this->eleves->compter(),
            'nombreDepartements' => $this->departements->compter(),
            'nombreMatieres' => $this->matieres->compter(),
        ]);
    }
}
```

`src/controleurs/MatiereControleur.php` :

```php
<?php
class MatiereControleur
{
    private MatiereRepository $matieres;
    private DepartementRepository $departements;
    private NoteRepository $notes;

    public function __construct(PDO $pdo)
    {
        $this->matieres = new MatiereRepository($pdo);
        $this->departements = new DepartementRepository($pdo);
        $this->notes = new NoteRepository($pdo);
    }

    public function liste(): void
    {
        $departements = $this->departements->listerTout();

        // Regroupement en PHP : deux requêtes au total
        $matieresParDepartement = [];
        foreach ($departements as $departement) {
            $matieresParDepartement[$departement['department_id']] = [];
        }
        foreach ($this->matieres->listerTout() as $matiere) {
            $matieresParDepartement[$matiere['department_id']][] = $matiere;
        }

        afficherVue('matieres/liste', [
            'titre' => 'Matières',
            'pageActive' => 'matieres',
            'departements' => $departements,
            'matieresParDepartement' => $matieresParDepartement,
        ]);
    }

    public function fiche(): void
    {
        $id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
        $matiere = $id === false ? null : $this->matieres->trouver($id);

        if ($matiere === null) {
            pageIntrouvable("Cette matière n'existe pas.");
        }

        $autres = $matiere['department_id'] === null
            ? []
            : $this->matieres->listerAutresDuDepartement($matiere['department_id'], $id);

        afficherVue('matieres/fiche', [
            'titre' => $matiere['subject_name'],
            'pageActive' => 'matieres',
            'matiere' => $matiere,
            'autresMatieres' => $autres,
            'eleves' => $this->notes->elevesDeLaMatiere($id),
        ]);
    }
}
```

`vues/matieres/liste.php` :

```php
<h1>Matières</h1>

<?php foreach ($departements as $departement): ?>
    <h2><?= e($departement['department_name']) ?></h2>
    <?php $liste = $matieresParDepartement[$departement['department_id']]; ?>
    <?php if (count($liste) === 0): ?>
        <p>Aucune matière pour le moment.</p>
    <?php else: ?>
        <ul>
            <?php foreach ($liste as $matiere): ?>
                <li><a href="<?= url('matiere', ['id' => $matiere['subject_id']]) ?>"><?= e($matiere['subject_name']) ?></a></li>
            <?php endforeach; ?>
        </ul>
    <?php endif; ?>
<?php endforeach; ?>
```

`vues/erreurs/404.php` :

```php
<h1>Page introuvable</h1>
<p><?= e($message) ?></p>
<p><a href="<?= url('accueil') ?>">Retour à l'accueil</a></p>
```

`config/config.php` reprend celui du site avec la nouvelle `BASE_URL`, `config/db.php` est identique, et les classes de `src/modeles/` et `src/outils/` sont des copies de celles de la partie VI.

Points à surveiller :

- `index.php?page=EleveRepository` répond 404 : la valeur de `page` n'est comparée qu'aux clés du tableau `$routes`, jamais utilisée comme nom de classe ;
- les vues sont incluses **depuis la fonction** `afficherVue()` : elles ne voient que les variables créées par `extract()`, et les constantes. C'est voulu, une vue ne doit dépendre que de ce que le contrôleur lui donne ;
- `pageIntrouvable()` affiche aussi une vue : le gabarit a donc besoin de `$titre` et `$pageActive`, passés dans le tableau.

### Exercice A.2 : Élèves et connexion

`src/controleurs/EleveControleur.php` :

```php
<?php
class EleveControleur
{
    private const PAR_PAGE = 10;

    private const LIBELLES_COLONNES = [
        'first_name' => 'Prénom',
        'last_name' => 'Nom',
        'city' => 'Ville',
        'average_grade' => 'Moyenne',
    ];

    private EleveRepository $eleves;
    private NoteRepository $notes;
    private InscriptionRepository $inscriptions;

    public function __construct(PDO $pdo)
    {
        $this->eleves = new EleveRepository($pdo);
        $this->notes = new NoteRepository($pdo);
        $this->inscriptions = new InscriptionRepository($pdo);
    }

    public function liste(): void
    {
        Authentification::exigerRole(['teacher', 'admin']);

        // Tri : liste blanche
        $tri = $_GET['tri'] ?? 'last_name';
        $ordre = $_GET['ordre'] ?? 'asc';
        if (!array_key_exists($tri, self::LIBELLES_COLONNES) || !in_array($ordre, ['asc', 'desc'], true)) {
            $tri = 'last_name';
            $ordre = 'asc';
        }

        // Pagination
        $nombrePages = (int) ceil($this->eleves->compter() / self::PAR_PAGE);
        $page = filter_var($_GET['p'] ?? '', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        if ($page === false) {
            $page = 1;
        }
        if ($page > $nombrePages) {
            pageIntrouvable("La page $page n'existe pas.");
        }

        afficherVue('eleves/liste', [
            'titre' => 'Élèves',
            'pageActive' => 'eleves',
            'eleves' => $this->eleves->lister($tri, $ordre, self::PAR_PAGE, ($page - 1) * self::PAR_PAGE),
            'colonnes' => self::LIBELLES_COLONNES,
            'tri' => $tri,
            'ordre' => $ordre,
            'page' => $page,
            'nombrePages' => $nombrePages,
        ]);
    }

    public function fiche(): void
    {
        Authentification::exigerRole(['teacher', 'admin']);

        $id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
        $eleve = $id === false ? null : $this->eleves->trouver($id);

        if ($eleve === null) {
            pageIntrouvable("Cet élève n'existe pas.");
        }

        afficherVue('eleves/fiche', [
            'titre' => $eleve->nomComplet(),
            'pageActive' => 'eleves',
            'eleve' => $eleve,
            'departements' => $this->inscriptions->listerParEleve($id),
            'notes' => $this->notes->listerParEleve($id),
            'moyennes' => $this->notes->moyennesParMatiere($id),
        ]);
    }

    // Exercice A.4
    public function monEspace(): void
    {
        $utilisateur = Authentification::exigerRole(['student']);
        $id = $utilisateur['student_id'];
        $eleve = $this->eleves->trouver($id);

        if ($eleve === null) {
            pageIntrouvable('Votre fiche élève est introuvable.');
        }

        afficherVue('eleves/mon-espace', [
            'titre' => 'Mon espace',
            'pageActive' => 'mon-espace',
            'eleve' => $eleve,
            'departements' => $this->inscriptions->listerParEleve($id),
            'notes' => $this->notes->listerParEleve($id),
            'moyennes' => $this->notes->moyennesParMatiere($id),
        ]);
    }
}
```

`src/controleurs/ConnexionControleur.php` :

```php
<?php
class ConnexionControleur
{
    private Authentification $auth;

    public function __construct(PDO $pdo)
    {
        $this->auth = new Authentification(new CompteRepository($pdo));
    }

    public function connexion(): void
    {
        if (Authentification::utilisateur() !== null) {
            rediriger('accueil');
        }

        $email = '';
        $erreur = '';

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $email = trim($_POST['email'] ?? '');
            $utilisateur = $this->auth->connecter($email, $_POST['mot_de_passe'] ?? '');

            if ($utilisateur !== null) {
                ajouterFlash('succes', 'Bienvenue, ' . $utilisateur['nom'] . ' !');

                $pageParDefaut = url($utilisateur['role'] === 'student' ? 'mon-espace' : 'accueil');
                $retour = $_SESSION['retour'] ?? $pageParDefaut;
                unset($_SESSION['retour']);

                header('Location: ' . $retour);
                exit;
            }

            $erreur = 'Email ou mot de passe incorrect.';
        }

        afficherVue('connexion', [
            'titre' => 'Connexion',
            'pageActive' => '',
            'email' => $email,
            'erreur' => $erreur,
        ]);
    }

    public function deconnexion(): void
    {
        Authentification::deconnecter();
        session_start();
        ajouterFlash('succes', 'Vous êtes déconnecté.');
        rediriger('accueil');
    }
}
```

`vues/eleves/liste.php` :

```php
<h1>Liste des élèves</h1>

<table>
    <tr>
        <?php foreach ($colonnes as $colonne => $libelle): ?>
            <?php
            $ordreDuLien = ($colonne === $tri && $ordre === 'asc') ? 'desc' : 'asc';
            $fleche = $colonne === $tri ? ($ordre === 'asc' ? ' ▲' : ' ▼') : '';
            ?>
            <th><a href="<?= url('eleves', ['tri' => $colonne, 'ordre' => $ordreDuLien]) ?>"><?= $libelle . $fleche ?></a></th>
        <?php endforeach; ?>
    </tr>
    <?php foreach ($eleves as $ligne): ?>
        <tr>
            <td><a href="<?= url('eleve', ['id' => $ligne['student_id']]) ?>"><?= e($ligne['first_name']) ?></a></td>
            <td><?= e($ligne['last_name']) ?></td>
            <td><?= e($ligne['city']) ?></td>
            <td><?= formaterNote($ligne['average_grade']) ?></td>
        </tr>
    <?php endforeach; ?>
</table>

<nav class="pagination">
    <?php if ($page > 1): ?>
        <a href="<?= url('eleves', ['tri' => $tri, 'ordre' => $ordre, 'p' => $page - 1]) ?>">Précédent</a>
    <?php endif; ?>
    <?php for ($numero = 1; $numero <= $nombrePages; $numero++): ?>
        <?php if ($numero === $page): ?>
            <strong><?= $numero ?></strong>
        <?php else: ?>
            <a href="<?= url('eleves', ['tri' => $tri, 'ordre' => $ordre, 'p' => $numero]) ?>"><?= $numero ?></a>
        <?php endif; ?>
    <?php endfor; ?>
    <?php if ($page < $nombrePages): ?>
        <a href="<?= url('eleves', ['tri' => $tri, 'ordre' => $ordre, 'p' => $page + 1]) ?>">Suivant</a>
    <?php endif; ?>
</nav>
```

`vues/eleves/fiche.php` :

```php
<h1><?= e($eleve->nomComplet()) ?></h1>

<?php require __DIR__ . '/_sections.php'; ?>

<p><a href="<?= url('eleves') ?>">Retour à la liste des élèves</a></p>
```

`vues/eleves/_sections.php` :

```php
<?php
// Morceau de vue commun à fiche.php et mon-espace.php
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
                <td><a href="<?= url('matiere', ['id' => $note['subject_id']]) ?>"><?= e($note['subject_name']) ?></a></td>
                <td><?= formaterNote($note['grade']) ?></td>
                <?php if (Authentification::aLeRole(['teacher', 'admin'])): ?>
                    <td>
                        <form class="en-ligne" method="post" action="<?= url('supprimer-note') ?>">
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
                <td><?= e($ligne['subject_name']) ?></td>
                <td><?= $ligne['nombre_notes'] ?></td>
                <td><?= formaterNote($ligne['moyenne']) ?></td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>
```

`vues/connexion.php` :

```php
<h1>Connexion</h1>

<?php if ($erreur !== ''): ?>
    <p class="flash erreur"><?= $erreur ?></p>
<?php endif; ?>

<form method="post" action="<?= url('connexion') ?>" class="connexion">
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
```

Dans `src/outils/Authentification.php`, deux changements par rapport à la partie 4 :

```php
// exigerConnexion()
rediriger('connexion');

// exigerRole(), en cas de refus
http_response_code(403);
afficherVue('erreurs/403', ['titre' => 'Accès refusé', 'pageActive' => '']);
exit;
```

Points à surveiller :

- le numéro de page de la liste s'appelle **`p`**, et non plus `page` : le paramètre `page` sert désormais à choisir la route. Un élève qui garde `page=2` envoie le routeur vers une route `2`, qui n'existe pas ;
- les constantes `PAR_PAGE` et `LIBELLES_COLONNES` sont `private const` : elles ne servent qu'au contrôleur ;
- `_sections.php` commence par un tiret bas, une convention courante pour un morceau de vue qui n'est jamais affiché seul.

### Exercice A.3 : Les notes

`src/controleurs/NoteControleur.php` :

```php
<?php
class NoteControleur
{
    private EleveRepository $eleves;
    private MatiereRepository $matieres;
    private NoteRepository $notes;

    public function __construct(PDO $pdo)
    {
        $this->eleves = new EleveRepository($pdo);
        $this->matieres = new MatiereRepository($pdo);
        $this->notes = new NoteRepository($pdo);
    }

    public function ajouter(): void
    {
        Authentification::exigerRole(['teacher', 'admin']);

        $eleves = $this->eleves->listerParNom();
        $matieres = $this->matieres->listerTout();

        $valeurs = ['student_id' => '', 'subject_id' => '', 'grade' => '', 'note_date' => ''];
        $validateur = new Validateur();

        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            foreach ($valeurs as $champ => $vide) {
                $valeurs[$champ] = trim($_POST[$champ] ?? '');
            }

            $validateur->entierDansListe('student_id', $valeurs['student_id'], array_column($eleves, 'student_id'), 'Choisissez un élève dans la liste.');
            $validateur->entierDansListe('subject_id', $valeurs['subject_id'], array_column($matieres, 'subject_id'), 'Choisissez une matière dans la liste.');
            $validateur->noteSur20('grade', $valeurs['grade']);
            $validateur->date('note_date', $valeurs['note_date']);
            $validateur->dateDansLePasse('note_date', $valeurs['note_date']);

            if ($validateur->estValide()) {
                $idEleve = (int) $valeurs['student_id'];
                $note = (float) str_replace(',', '.', $valeurs['grade']);
                $idNote = $this->notes->ajouter($idEleve, (int) $valeurs['subject_id'], $note, $valeurs['note_date']);

                $eleve = $this->eleves->trouver($idEleve);
                ajouterFlash(
                    'succes',
                    "La note n° $idNote de {$eleve->nomComplet()} a bien été enregistrée.",
                    url('eleve', ['id' => $idEleve])
                );
                rediriger('ajouter-note');
            }
        }

        afficherVue('notes/ajouter', [
            'titre' => 'Ajouter une note',
            'pageActive' => 'ajouter-note',
            'eleves' => $eleves,
            'matieres' => $matieres,
            'valeurs' => $valeurs,
            'validateur' => $validateur,
        ]);
    }

    public function supprimer(): void
    {
        Authentification::exigerRole(['teacher', 'admin']);

        $idNote = filter_var($_POST['note_id'] ?? '', FILTER_VALIDATE_INT);
        $note = $idNote === false ? null : $this->notes->trouver($idNote);

        if ($note === null) {
            pageIntrouvable("Cette note n'existe pas.");
        }

        $this->notes->supprimer($idNote, $note['student_id']);
        ajouterFlash('succes', 'La note a été supprimée.');
        rediriger('eleve', ['id' => $note['student_id']]);
    }
}
```

`vues/notes/ajouter.php` :

```php
<h1>Ajouter une note</h1>

<form method="post" action="<?= url('ajouter-note') ?>" novalidate>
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
        <span class="erreur"><?= $validateur->erreur('student_id') ?></span>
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
        <span class="erreur"><?= $validateur->erreur('subject_id') ?></span>
    </p>
    <p>
        <label for="grade">Note sur 20</label>
        <input type="text" id="grade" name="grade" value="<?= e($valeurs['grade']) ?>">
        <span class="erreur"><?= $validateur->erreur('grade') ?></span>
    </p>
    <p>
        <label for="note_date">Date</label>
        <input type="date" id="note_date" name="note_date" value="<?= e($valeurs['note_date']) ?>" max="<?= date('Y-m-d') ?>">
        <span class="erreur"><?= $validateur->erreur('note_date') ?></span>
    </p>
    <button type="submit">Enregistrer</button>
</form>
```

Le contrôleur reprend exactement la logique de `admin/ajouter-note.php` de la partie 4 . Dans la vue, `$validateur->erreur('grade')` renvoie `null` quand le champ n'a pas d'erreur : le `<span>` reste vide, et `<?= null ?>` n'affiche rien.

Résultats des tests : un envoi avec l'élève `999`, la note `25` et la date `2026-02-30` affiche trois erreurs ; un 15,5 pour David Berger produit le message flash avec le lien vers sa fiche ; la suppression de cette note redirige vers la fiche, et une seconde suppression de la même note donne une 404.

### Exercice A.4 : Des routes plus précises

`vues/erreurs/405.php` :

```php
<h1>Méthode non autorisée</h1>
<p>Cette page ne peut pas être ouverte de cette façon.</p>
<p><a href="<?= url('accueil') ?>">Retour à l'accueil</a></p>
```

Voir la troisième valeur de chaque route dans `index.php`, et le test `in_array($_SERVER['REQUEST_METHOD'], $methodesHttp, true)`. Résultats : `?page=supprimer-note` et `?page=deconnexion` ouverts dans le navigateur répondent 405 ; la route `mon-espace` répond 403 pour un enseignant, et affiche l'espace de l'élève connecté.

Les méthodes HTTP déclarées dans les routes rendent inutile le test `if ($_SERVER['REQUEST_METHOD'] === 'POST')` dans `supprimer()` et `deconnexion()` : ces méthodes ne peuvent plus être appelées autrement.

Chacun des dossiers `config/`, `src/` et `vues/` contient un fichier `.htaccess` d'une ligne : `Require all denied`.

---

## Partie B : POO avancée

La correction présente l'état final, après l'exercice B.4 : les classes ont leur espace de noms et sont rangées dans des sous-dossiers de `classes/`. Aux exercices B.1 à B.3, les mêmes classes s'écrivent sans les lignes `namespace` et `use`, directement dans `classes/`, avec un `require_once` par fichier dans `init.php`.

Les corrections des parties C et D sont faites sur ce même site : les lignes `use` qui y apparaissent viennent de la partie B. Sans la partie B, il suffit de les ignorer.

### Exercice B.1 : Un repository parent

`classes/Repository/Repository.php` :

```php
<?php
namespace Scholar\Repository;

use PDO;

abstract class Repository
{
    public function __construct(protected PDO $pdo)
    {
    }

    // Chaque repository doit dire quelle table il gère
    abstract protected function table(): string;

    public function compter(): int
    {
        // Le nom de la table vient du code (table()), jamais du visiteur
        return (int) $this->pdo->query('SELECT COUNT(*) FROM ' . $this->table())->fetchColumn();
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

    // Une seule valeur (COUNT, AVG…)
    protected function trouverValeur(string $sql, array $valeurs = []): mixed
    {
        $requete = $this->pdo->prepare($sql);
        $requete->execute($valeurs);

        return $requete->fetchColumn();
    }
}
```

`classes/Repository/MatiereRepository.php` :

```php
<?php
namespace Scholar\Repository;

use Scholar\Exception\ElementIntrouvable;

class MatiereRepository extends Repository
{
    protected function table(): string
    {
        return 'subject';
    }

    public function listerTout(): array
    {
        return $this->trouverTous('SELECT subject_id, subject_name, department_id FROM subject ORDER BY subject_name');
    }

    public function existe(int $id): bool
    {
        return (int) $this->trouverValeur('SELECT COUNT(*) FROM subject WHERE subject_id = ?', [$id]) === 1;
    }

    public function trouver(int $id): ?array
    {
        return $this->trouverUn('
            SELECT s.subject_id, s.subject_name, s.department_id, d.department_name
            FROM subject AS s
            LEFT JOIN department AS d ON d.department_id = s.department_id
            WHERE s.subject_id = ?
        ', [$id]);
    }

    // Exercice B.3 : la matière, ou une exception
    public function obtenir(int $id): array
    {
        $matiere = $this->trouver($id);
        if ($matiere === null) {
            throw new ElementIntrouvable("La matière n° $id n'existe pas.");
        }
        return $matiere;
    }

    public function listerAutresDuDepartement(int $idDepartement, int $idMatiere): array
    {
        return $this->trouverTous('
            SELECT subject_id, subject_name
            FROM subject
            WHERE department_id = ? AND subject_id <> ?
            ORDER BY subject_name
        ', [$idDepartement, $idMatiere]);
    }
}
```

`classes/Repository/NoteRepository.php` :

```php
<?php
namespace Scholar\Repository;

use PDOException;
use Scholar\Exception\ElementIntrouvable;

class NoteRepository extends Repository
{
    protected function table(): string
    {
        return 'note';
    }

    public function trouver(int $id): ?array
    {
        return $this->trouverUn('SELECT note_id, student_id, subject_id, grade, note_date FROM note WHERE note_id = ?', [$id]);
    }

    // Exercice B.3
    public function obtenir(int $id): array
    {
        $note = $this->trouver($id);
        if ($note === null) {
            throw new ElementIntrouvable("La note n° $id n'existe pas.");
        }
        return $note;
    }

    public function listerParEleve(int $idEleve): array
    {
        return $this->trouverTous('
            SELECT n.note_id, n.grade, n.note_date, s.subject_id, s.subject_name
            FROM note AS n
            INNER JOIN subject AS s ON s.subject_id = n.subject_id
            WHERE n.student_id = ?
            ORDER BY n.note_date DESC
        ', [$idEleve]);
    }

    public function moyennesParMatiere(int $idEleve): array
    {
        return $this->trouverTous('
            SELECT s.subject_id, s.subject_name, COUNT(*) AS nombre_notes, ROUND(AVG(n.grade), 2) AS moyenne
            FROM note AS n
            INNER JOIN subject AS s ON s.subject_id = n.subject_id
            WHERE n.student_id = ?
            GROUP BY s.subject_id, s.subject_name
            ORDER BY s.subject_name
        ', [$idEleve]);
    }

    public function elevesDeLaMatiere(int $idMatiere): array
    {
        return $this->trouverTous('
            SELECT st.student_id, st.first_name, st.last_name, COUNT(*) AS nombre_notes, ROUND(AVG(n.grade), 2) AS moyenne
            FROM note AS n
            INNER JOIN student AS st ON st.student_id = n.student_id
            WHERE n.subject_id = ?
            GROUP BY st.student_id, st.first_name, st.last_name
            ORDER BY moyenne DESC, st.last_name
        ', [$idMatiere]);
    }

    // Pour l'export CSV (exercice B.2)
    public function listerPourExport(): array
    {
        return $this->trouverTous('
            SELECT n.note_date, st.first_name, st.last_name, su.subject_name, n.grade
            FROM note AS n
            INNER JOIN student AS st ON st.student_id = n.student_id
            INNER JOIN subject AS su ON su.subject_id = n.subject_id
            ORDER BY n.note_date DESC, st.last_name
        ');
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

Les autres repositories suivent le même modèle (voir aussi `EleveRepository` plus bas).

- en plus de `trouverUn()` et `trouverTous()`, une troisième méthode `trouverValeur()` simplifie les `COUNT(*)` des méthodes `existe()`. Son type de retour `mixed` signifie « n'importe quel type » ;
- `lister()`, dans `EleveRepository`, garde son `prepare()` et ses `bindValue()` : les méthodes du parent passent les valeurs à `execute()`, ce qui ne convient pas à `LIMIT` et `OFFSET` (IV.B) ;
- `compter()` disparaît de tous les enfants : le parent la fournit, avec le nom de table donné par `table()` ;
- les tests demandés : `new Repository($pdo)` provoque `Cannot instantiate abstract class Scholar\Repository\Repository` ; un enfant sans `table()` provoque `Class … contains 1 abstract method and must therefore be declared abstract or implement the remaining methods`.

### Exercice B.2 : Des exports CSV

`classes/Export/ExportCsv.php` :

```php
<?php
namespace Scholar\Export;

// Contrat commun à tous les exports CSV
interface ExportCsv
{
    public function nomFichier(): string;

    public function entetes(): array;

    public function lignes(): array;
}
```

`classes/Export/ExportEleves.php` :

```php
<?php
namespace Scholar\Export;

use Scholar\Repository\EleveRepository;

class ExportEleves implements ExportCsv
{
    public function __construct(private EleveRepository $eleves)
    {
    }

    public function nomFichier(): string
    {
        return 'eleves-' . date('Y-m-d') . '.csv';
    }

    public function entetes(): array
    {
        return ['Prénom', 'Nom', 'Ville', 'Moyenne'];
    }

    public function lignes(): array
    {
        $lignes = [];
        foreach ($this->eleves->listerPourExport() as $eleve) {
            $lignes[] = [
                $eleve['first_name'],
                $eleve['last_name'],
                $eleve['city'],
                // Virgule décimale, pour Excel en français
                $eleve['average_grade'] === null ? '' : str_replace('.', ',', $eleve['average_grade']),
            ];
        }
        return $lignes;
    }
}
```

`classes/Export/ExportNotes.php` :

```php
<?php
namespace Scholar\Export;

use Scholar\Repository\NoteRepository;

class ExportNotes implements ExportCsv
{
    public function __construct(private NoteRepository $notes)
    {
    }

    public function nomFichier(): string
    {
        return 'notes-' . date('Y-m-d') . '.csv';
    }

    public function entetes(): array
    {
        return ['Date', 'Élève', 'Matière', 'Note'];
    }

    public function lignes(): array
    {
        $lignes = [];
        foreach ($this->notes->listerPourExport() as $note) {
            $lignes[] = [
                formaterDate($note['note_date']),
                $note['first_name'] . ' ' . $note['last_name'],
                $note['subject_name'],
                str_replace('.', ',', $note['grade']),
            ];
        }
        return $lignes;
    }
}
```

`admin/export.php` :

```php
<?php
use Scholar\Export\ExportEleves;
use Scholar\Export\ExportNotes;
use Scholar\Outil\Authentification;

require_once __DIR__ . '/../includes/init.php';
$utilisateur = Authentification::exigerRole(['teacher', 'admin']);

// Liste blanche des exports disponibles
$exports = [
    'eleves' => new ExportEleves($eleveRepository),
    'notes' => new ExportNotes($noteRepository),
];

$type = $_GET['type'] ?? '';

if (!array_key_exists($type, $exports)) {
    pageIntrouvable("Cet export n'existe pas.");
}

// Polymorphisme : envoyerCsv() fonctionne avec n'importe quel ExportCsv
envoyerCsv($exports[$type]);
```

`includes/fonctions.php (ajout)` :

```php
<?php
function envoyerCsv(Scholar\Export\ExportCsv $export): void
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
```

- `ExportEleves` et `ExportNotes` reçoivent leur repository dans le constructeur. Deux méthodes `listerPourExport()` ont été ajoutées aux repositories : une requête par export, toutes les lignes, sans pagination ;
- les nombres sont écrits avec une virgule décimale (`str_replace('.', ',', …)`) : Excel en français les reconnaît alors comme des nombres ;
- la liste blanche `$exports` associe chaque type à un objet. La page ne sait pas quelle classe elle utilise : elle sait seulement que c'est un `ExportCsv`. Ajouter un export, c'est écrire une classe et ajouter une ligne à ce tableau ;
- dans `fonctions.php`, qui n'a pas d'espace de noms, le type du paramètre s'écrit avec le nom complet : `Scholar\Export\ExportCsv`. Une ligne `use Scholar\Export\ExportCsv;` en tête du fichier est aussi correcte ;
- `fputcsv()` entoure de guillemets les valeurs qui contiennent un espace ou un `;` : `"Quentin Roussel"`.

### Exercice B.3 : Des exceptions à vous

`classes/Exception/ElementIntrouvable.php` :

```php
<?php
namespace Scholar\Exception;

use Exception;

// Lancée quand un élément demandé n'existe pas : affichée comme une page 404
class ElementIntrouvable extends Exception
{
}
```

Les méthodes `obtenir()` sont dans `MatiereRepository` et `NoteRepository` (plus haut) et dans `EleveRepository` (plus bas). Le gestionnaire d'exceptions est dans `init.php` (exercice B.4). Le début de `eleve.php` devient :

```php
// Identifiant invalide : 0, qui ne correspond à aucun élève
$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT, ['options' => ['default' => 0]]);

// Élève inconnu : ElementIntrouvable, affichée en 404 par le gestionnaire d'exceptions
$eleve = $eleveRepository->obtenir($id);
```

- l'option `default` de `filter_var()` donne la valeur à renvoyer à la place de `false` : un identifiant invalide devient `0`, qui ne correspond à aucun élève. `(int)` ne convient pas ici : `(int) '13 OR 1=1'` vaut `13` ;
- la même transformation s'applique à `matiere.php`, `admin/modifier-eleve.php`, `admin/supprimer-eleve.php` et `admin/supprimer-note.php`, et à la page `admin/photo-eleve.php` de la partie C ;
- résultats : `eleve.php?id=999` affiche `L'élève n° 999 n'existe pas.` avec le code 404 ; `id=abc` affiche le même message pour l'élève n° 0. Pour un message plus juste, la page peut tester `$id === 0` et appeler `pageIntrouvable()` elle-même ;
- le gestionnaire affiche le détail de l'erreur seulement si `display_errors` est activé : en développement on voit l'erreur, en production le visiteur ne voit qu'un message neutre.

### Exercice B.4 : Espaces de noms et chargement automatique

`includes/init.php` :

```php
<?php
// Inclus en premier par toutes les pages du site
use Scholar\Exception\ElementIntrouvable;
use Scholar\Outil\Authentification;
use Scholar\Repository\CompteRepository;
use Scholar\Repository\DepartementRepository;
use Scholar\Repository\EleveRepository;
use Scholar\Repository\InscriptionRepository;
use Scholar\Repository\MatiereRepository;
use Scholar\Repository\NoteRepository;

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/fonctions.php';

// Exercice B.4 : chargement automatique des classes
// Scholar\Repository\EleveRepository → classes/Repository/EleveRepository.php
spl_autoload_register(function (string $classe): void {
    $prefixe = 'Scholar\\';
    if (!str_starts_with($classe, $prefixe)) {
        return;
    }

    $chemin = str_replace('\\', '/', substr($classe, strlen($prefixe)));
    $fichier = __DIR__ . '/../classes/' . $chemin . '.php';

    if (is_file($fichier)) {
        require $fichier;
    }
});

$departementRepository = new DepartementRepository($pdo);
$matiereRepository = new MatiereRepository($pdo);
$eleveRepository = new EleveRepository($pdo);
$noteRepository = new NoteRepository($pdo);
$inscriptionRepository = new InscriptionRepository($pdo);
$compteRepository = new CompteRepository($pdo);
$auth = new Authentification($compteRepository);

// Exercice D.3 : options du cookie de session
session_start([
    'cookie_httponly' => true,
    'cookie_samesite' => 'Lax',
]);

// Exercice B.3 : les exceptions qui n'ont été interceptées nulle part
set_exception_handler(function (Throwable $e): void {
    if ($e instanceof ElementIntrouvable) {
        pageIntrouvable($e->getMessage());
    }

    http_response_code(500);
    echo '<p>Une erreur est survenue.</p>';

    // Pendant le développement seulement : le détail de l'erreur
    if (ini_get('display_errors')) {
        echo '<pre>' . e((string) $e) . '</pre>';
    }
});

// Exercice D.2 : toute requête POST doit porter le bon jeton
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifierCsrf();
}
```

`classes/Repository/EleveRepository.php` :

```php
<?php
namespace Scholar\Repository;

use PDO;
use PDOException;
use Scholar\Entite\Eleve;
use Scholar\Exception\ElementIntrouvable;

class EleveRepository extends Repository
{
    // Colonnes autorisées pour le tri (liste blanche)
    public const COLONNES_TRIABLES = ['first_name', 'last_name', 'city', 'average_grade'];

    protected function table(): string
    {
        return 'student';
    }

    public function lister(string $tri, string $ordre, int $limite, int $debut): array
    {
        if (!in_array($tri, self::COLONNES_TRIABLES, true)) {
            $tri = 'last_name';
        }
        $ordre = $ordre === 'desc' ? 'DESC' : 'ASC';

        // bindValue() est nécessaire pour LIMIT et OFFSET : pas de trouverTous() ici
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

    public function listerParNom(): array
    {
        return $this->trouverTous('SELECT student_id, first_name, last_name FROM student ORDER BY last_name, first_name');
    }

    public function trouver(int $id): ?Eleve
    {
        $ligne = $this->trouverUn('
            SELECT student_id, first_name, last_name, birth_date, email, phone_number, city, average_grade, photo
            FROM student
            WHERE student_id = ?
        ', [$id]);

        return $ligne === null ? null : Eleve::depuisLigne($ligne);
    }

    // Exercice B.3 : l'élève, ou une exception
    public function obtenir(int $id): Eleve
    {
        $eleve = $this->trouver($id);
        if ($eleve === null) {
            throw new ElementIntrouvable("L'élève n° $id n'existe pas.");
        }
        return $eleve;
    }

    public function existe(int $id): bool
    {
        return (int) $this->trouverValeur('SELECT COUNT(*) FROM student WHERE student_id = ?', [$id]) === 1;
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

        return $this->trouverTous($sql, $valeurs);
    }

    public function trouverPlusieurs(array $ids): array
    {
        if (count($ids) === 0) {
            return [];
        }

        $marqueurs = implode(', ', array_fill(0, count($ids), '?'));
        return $this->trouverTous("SELECT student_id, first_name, last_name FROM student WHERE student_id IN ($marqueurs)", $ids);
    }

    public function listerSansCompte(): array
    {
        return $this->trouverTous('
            SELECT s.student_id, s.first_name, s.last_name
            FROM student AS s
            LEFT JOIN account AS a ON a.student_id = s.student_id
            WHERE a.account_id IS NULL
            ORDER BY s.last_name, s.first_name
        ');
    }

    // Pour l'export CSV (exercice B.2)
    public function listerPourExport(): array
    {
        return $this->trouverTous('
            SELECT first_name, last_name, city, average_grade
            FROM student
            ORDER BY last_name, first_name
        ');
    }

    public function modifier(int $id, ?string $email, ?string $telephone, string $ville): void
    {
        $requete = $this->pdo->prepare('UPDATE student SET email = ?, phone_number = ?, city = ? WHERE student_id = ?');
        $requete->execute([$email, $telephone, $ville, $id]);
    }

    // Exercice C.3
    public function modifierPhoto(int $id, ?string $photo): void
    {
        $requete = $this->pdo->prepare('UPDATE student SET photo = ? WHERE student_id = ?');
        $requete->execute([$photo, $id]);
    }

    public function compterNotesEtInscriptions(int $id): array
    {
        return $this->trouverUn('
            SELECT
                (SELECT COUNT(*) FROM note WHERE student_id = :id1) AS nombre_notes,
                (SELECT COUNT(*) FROM student_department WHERE student_id = :id2) AS nombre_inscriptions
        ', ['id1' => $id, 'id2' => $id]);
    }

    public function supprimer(int $id): int
    {
        $requete = $this->pdo->prepare('DELETE FROM student WHERE student_id = ?');
        $requete->execute([$id]);
        return $requete->rowCount();
    }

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

`classes/Entite/Eleve.php` :

```php
<?php
namespace Scholar\Entite;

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
        public readonly ?string $photo = null,   // exercice C.3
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
            $ligne['average_grade'] === null ? null : (float) $ligne['average_grade'],
            $ligne['photo'] ?? null,
        );
    }

    public function nomComplet(): string
    {
        return $this->prenom . ' ' . $this->nom;
    }

    // Exercice C.3 : affichées quand il n'y a pas de photo
    public function initiales(): string
    {
        return mb_strtoupper(mb_substr($this->prenom, 0, 1) . mb_substr($this->nom, 0, 1));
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

`Authentification` et `Validateur` ne changent que par leur première ligne (`namespace Scholar\Outil;`) et, pour `Authentification`, une ligne `use Scholar\Repository\CompteRepository;`.

Dans les pages, une ligne `use` par classe utilisée, avant même l'inclusion de `init.php` :

```php
<?php
use Scholar\Outil\Authentification;
use Scholar\Outil\Validateur;

require_once __DIR__ . '/../includes/init.php';
```

Les erreurs les plus fréquentes :

- `Class "Scholar\Repository\PDO" not found` : `use PDO;` oublié dans un fichier qui a un espace de noms. Même chose pour `PDOException` et `Exception` ;
- `Class "Authentification" not found` dans `header.php` ou `sections-eleve.php` : une ligne `use` ne vaut que pour **le fichier** où elle est écrite. Ces deux fichiers, inclus par les pages, ont donc besoin de leur propre `use Scholar\Outil\Authentification;` ;
- une classe introuvable alors que le fichier existe : le nom du dossier ou du fichier ne correspond pas exactement à l'espace de noms (majuscules comprises). Sous Windows, la casse des noms de fichiers est ignorée, mais elle compte sur un serveur Linux : il faut la respecter dès maintenant ;
- les fonctions de PHP (`in_array()`, `filter_var()`…) et vos fonctions de `fonctions.php` restent utilisables sans `use` dans un fichier qui a un espace de noms : PHP les cherche d'abord dans l'espace de noms, puis parmi les fonctions globales.

---

## Partie C : L'envoi de fichiers

### Exercice C.1 : Un premier envoi

`C/envoi.php` :

```php
<?php
// VERSION VOLONTAIREMENT DANGEREUSE (exercice C.1) : ne jamais la mettre en ligne
$image = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_FILES['photo']) && $_FILES['photo']['error'] === UPLOAD_ERR_OK) {
    // Le nom d'origine est gardé : n'importe quel fichier, sous n'importe quel nom
    $nom = $_FILES['photo']['name'];
    move_uploaded_file($_FILES['photo']['tmp_name'], __DIR__ . '/uploads/' . $nom);
    $image = 'uploads/' . $nom;
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Envoi (version dangereuse)</title>
</head>
<body>
    <form method="post" enctype="multipart/form-data">
        <label for="photo">Photo</label>
        <input type="file" id="photo" name="photo">
        <button type="submit">Envoyer</button>
    </form>

    <?php if ($_SERVER['REQUEST_METHOD'] === 'POST'): ?>
        <h2>$_FILES</h2>
        <pre><?php var_dump($_FILES); ?></pre>
        <h2>$_POST</h2>
        <pre><?php var_dump($_POST); ?></pre>
    <?php endif; ?>

    <?php if ($image !== null): ?>
        <img src="<?= htmlspecialchars($image) ?>" alt="" style="max-width: 300px">
    <?php endif; ?>
</body>
</html>
```

Observations :

- `var_dump($_FILES)` montre les six clés du cours ;
- sans `enctype`, `$_FILES` est un tableau **vide**, et `$_POST` contient seulement le nom du fichier : le contenu n'a pas été envoyé ;
- `faux.jpg` est rangé et « affiché » comme une image cassée. `$_FILES['photo']['type']` vaut `image/jpeg` : le navigateur a déduit le type de l'extension, sans regarder le contenu. C'est ce qui rend `type` inutilisable pour une vérification ;
- avec le nom d'origine, un deuxième élève qui envoie un `vacances.jpg` écrase le premier, et un fichier `test.php` serait rangé tel quel dans un dossier du site.

### Exercice C.2 : Un envoi sûr

`C/envoi-sur.php` :

```php
<?php
const TAILLE_MAX = 1024 * 1024;   // 1 Mo

const TYPES_AUTORISES = [
    'image/jpeg' => 'jpg',
    'image/png' => 'png',
    'image/webp' => 'webp',
];

$erreur = '';
$image = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $fichier = $_FILES['photo'] ?? null;

    if ($fichier === null || $fichier['error'] === UPLOAD_ERR_NO_FILE) {
        $erreur = 'Choisissez un fichier.';
    } elseif ($fichier['error'] === UPLOAD_ERR_INI_SIZE || $fichier['error'] === UPLOAD_ERR_FORM_SIZE) {
        $erreur = 'Le fichier est trop volumineux.';
    } elseif ($fichier['error'] !== UPLOAD_ERR_OK) {
        $erreur = "L'envoi du fichier a échoué.";
    } elseif ($fichier['size'] > TAILLE_MAX) {
        $erreur = 'Le fichier ne doit pas dépasser 1 Mo.';
    } else {
        // Type réel, lu dans le contenu du fichier
        $typeReel = (new finfo(FILEINFO_MIME_TYPE))->file($fichier['tmp_name']);

        if (!array_key_exists($typeReel, TYPES_AUTORISES)) {
            $erreur = "Seules les images JPEG, PNG et WebP sont acceptées (fichier reçu : $typeReel).";
        } else {
            $nom = bin2hex(random_bytes(16)) . '.' . TYPES_AUTORISES[$typeReel];
            if (move_uploaded_file($fichier['tmp_name'], __DIR__ . '/uploads/' . $nom)) {
                $image = 'uploads/' . $nom;
            } else {
                $erreur = "Le fichier n'a pas pu être enregistré.";
            }
        }
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Envoi sûr</title>
</head>
<body>
    <form method="post" enctype="multipart/form-data">
        <label for="photo">Photo (JPEG, PNG ou WebP, 1 Mo au plus)</label>
        <input type="file" id="photo" name="photo" accept="image/jpeg, image/png, image/webp">
        <button type="submit">Envoyer</button>
    </form>

    <?php if ($erreur !== ''): ?>
        <p style="color: #c62828"><?= htmlspecialchars($erreur) ?></p>
    <?php endif; ?>

    <?php if ($image !== null): ?>
        <p>Image enregistrée sous le nom <code><?= htmlspecialchars(basename($image)) ?></code></p>
        <img src="<?= htmlspecialchars($image) ?>" alt="" style="max-width: 300px">
    <?php endif; ?>
</body>
</html>
```

Résultats : `faux.jpg` est refusé (`fichier reçu : text/plain`), l'image de plus de 1 Mo est refusée, l'image valide est rangée sous un nom de 32 caractères hexadécimaux.

Si l'image dépasse `upload_max_filesize` (2 Mo dans le `php.ini` de développement fourni avec PHP, la valeur peut être différente sous WampServer), l'erreur vaut `UPLOAD_ERR_INI_SIZE`, et la taille n'est même pas vérifiée. Si elle dépasse `post_max_size`, `$_FILES` et `$_POST` sont vides, et la page affiche `Choisissez un fichier.`.

### Exercice C.3 : La photo d'un élève

`includes/fonctions.php (ajout)` :

```php
<?php
const TAILLE_MAX_IMAGE = 1024 * 1024;   // 1 Mo

const TYPES_IMAGES = [
    'image/jpeg' => 'jpg',
    'image/png' => 'png',
    'image/webp' => 'webp',
];

// Vérifie et range une image envoyée ; renvoie son nouveau nom
function enregistrerImage(?array $fichier, string $dossier): string
{
    if ($fichier === null || $fichier['error'] === UPLOAD_ERR_NO_FILE) {
        throw new InvalidArgumentException('Choisissez un fichier.');
    }
    if ($fichier['error'] === UPLOAD_ERR_INI_SIZE || $fichier['error'] === UPLOAD_ERR_FORM_SIZE) {
        throw new InvalidArgumentException('Le fichier est trop volumineux.');
    }
    if ($fichier['error'] !== UPLOAD_ERR_OK) {
        throw new InvalidArgumentException("L'envoi du fichier a échoué.");
    }
    if ($fichier['size'] > TAILLE_MAX_IMAGE) {
        throw new InvalidArgumentException('Le fichier ne doit pas dépasser 1 Mo.');
    }

    // Type réel, lu dans le contenu du fichier
    $typeReel = (new finfo(FILEINFO_MIME_TYPE))->file($fichier['tmp_name']);
    if (!array_key_exists($typeReel, TYPES_IMAGES)) {
        throw new InvalidArgumentException('Seules les images JPEG, PNG et WebP sont acceptées.');
    }

    $nom = bin2hex(random_bytes(16)) . '.' . TYPES_IMAGES[$typeReel];
    if (!move_uploaded_file($fichier['tmp_name'], $dossier . $nom)) {
        throw new InvalidArgumentException("Le fichier n'a pas pu être enregistré.");
    }

    return $nom;
}

// Supprime une photo du disque, si elle existe
function supprimerPhoto(?string $nom): void
{
    if ($nom !== null && is_file(DOSSIER_PHOTOS . $nom)) {
        unlink(DOSSIER_PHOTOS . $nom);
    }
}
```

`admin/photo-eleve.php` :

```php
<?php
use Scholar\Outil\Authentification;

require_once __DIR__ . '/../includes/init.php';
$utilisateur = Authentification::exigerRole(['admin']);

$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT, ['options' => ['default' => 0]]);
$eleve = $eleveRepository->obtenir($id);

$erreur = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (isset($_POST['supprimer'])) {
        // Exercice C.4 : suppression de la photo
        supprimerPhoto($eleve->photo);
        $eleveRepository->modifierPhoto($id, null);
        ajouterFlash('succes', 'La photo a été supprimée.');
        rediriger('eleve.php?id=' . $id);
    }

    try {
        $nom = enregistrerImage($_FILES['photo'] ?? null, DOSSIER_PHOTOS);

        // La nouvelle photo est enregistrée : l'ancienne peut être supprimée
        $eleveRepository->modifierPhoto($id, $nom);
        supprimerPhoto($eleve->photo);

        ajouterFlash('succes', 'La photo a été mise à jour.');
        rediriger('eleve.php?id=' . $id);
    } catch (InvalidArgumentException $e) {
        $erreur = $e->getMessage();
    }
}

$titre = 'Photo de ' . $eleve->nomComplet();
$pageActive = 'eleves';
require __DIR__ . '/../includes/header.php';
?>

<h1>Photo de <?= e($eleve->nomComplet()) ?></h1>

<?php require __DIR__ . '/../includes/photo-eleve.php'; ?>

<?php if ($erreur !== ''): ?>
    <p class="flash erreur"><?= e($erreur) ?></p>
<?php endif; ?>

<form method="post" enctype="multipart/form-data">
    <?= champCsrf() ?>
    <p>
        <label for="photo">Nouvelle photo (JPEG, PNG ou WebP, 1 Mo au plus)</label><br>
        <input type="file" id="photo" name="photo" accept="image/jpeg, image/png, image/webp">
    </p>
    <button type="submit">Envoyer</button>
</form>

<?php if ($eleve->photo !== null): ?>
    <form method="post">
        <?= champCsrf() ?>
        <button type="submit" name="supprimer" value="1" class="danger">Supprimer la photo</button>
    </form>
<?php endif; ?>

<p><a href="<?= BASE_URL ?>eleve.php?id=<?= $id ?>">Retour à la fiche</a></p>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

`includes/photo-eleve.php` :

```php
<?php
// Photo de l'élève, ou ses initiales s'il n'en a pas (exercice C.3)
// Variable attendue : $eleve
?>
<?php if ($eleve->photo !== null): ?>
    <img class="photo-eleve" src="<?= URL_PHOTOS . e($eleve->photo) ?>" alt="Photo de <?= e($eleve->nomComplet()) ?>">
<?php else: ?>
    <div class="photo-eleve initiales" aria-hidden="true"><?= e($eleve->initiales()) ?></div>
<?php endif; ?>
```

Dans `config.php`, deux constantes donnent le dossier des photos sur le disque et dans l'adresse :

```php
const DOSSIER_PHOTOS = __DIR__ . '/../uploads/eleves/';
const URL_PHOTOS = BASE_URL . 'uploads/eleves/';
```

Dans l'entité `Eleve`, la propriété `photo` et la méthode `initiales()` (voir plus haut). `EleveRepository::trouver()` lit la colonne `photo`, et `modifierPhoto()` la met à jour. Le CSS ajouté :

```css
.photo-eleve {
    width: 120px;
    height: 120px;
    border-radius: 50%;
    object-fit: cover;
}

.photo-eleve.initiales {
    display: flex;
    align-items: center;
    justify-content: center;
    background: #4527a0;
    color: #fff;
    font-size: 2.5rem;
    font-weight: bold;
}
```

- `enregistrerImage()` lance une `InvalidArgumentException` avec un message prêt à afficher : la page n'a qu'un `try … catch` ;
- l'ancienne photo est supprimée **après** l'enregistrement de la nouvelle en base : si l'enregistrement échoue, l'élève garde une photo valide ;
- `object-fit: cover` remplit le cercle sans déformer l'image ;
- le formulaire d'envoi contient aussi `champCsrf()` : sans la partie D, cette ligne est à retirer.

### Exercice C.4 : Ne rien laisser traîner

`uploads/eleves/.htaccess` :

```apache
# Exercice C.4 : seules les images peuvent être ouvertes dans ce dossier
Require all denied

<FilesMatch "\.(jpe?g|png|webp)$">
    Require all granted
</FilesMatch>
```

- la suppression de la photo est le second formulaire de `admin/photo-eleve.php`, avec le bouton `name="supprimer"` ;
- dans `admin/supprimer-eleve.php`, une ligne après la suppression : `supprimerPhoto($eleve->photo);`. L'élève a été lu avant la suppression : on connaît encore le nom de sa photo ;
- test : avec une photo, puis suppression de l'élève, le dossier `uploads/eleves/` ne contient plus que son `.htaccess` ;
- avec le `.htaccess`, `uploads/eleves/test.php` répond 403 ; sans lui, la page afficherait `exécuté`. C'est exactement ce qu'un attaquant chercherait à obtenir avec un envoi mal vérifié.

---

## Partie D : La protection CSRF

### Exercice D.1 : L'attaque

`piege/index.html` :

```html
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Gagnez un voyage !</title>
</head>
<body>
    <h1>Félicitations, vous avez gagné !</h1>
    <p>Chargement de votre cadeau…</p>

    <!-- Formulaire invisible, envoyé automatiquement vers le site Scholar -->
    <form id="piege" method="post" action="http://localhost/php-cours/7-bonus/site/admin/supprimer-note.php" style="display: none">
        <input type="hidden" name="note_id" value="104">
    </form>
    <script>
        document.getElementById('piege').submit();
    </script>
</body>
</html>
```

Résultat : connecté comme enseignant, l'ouverture de la page piégée supprime la note n° 104 et affiche la fiche d'Ibrahima N'Diaye, avec le message `La note a été supprimée.`. La victime voit le résultat, mais une page piégée plus discrète enverrait le formulaire dans un cadre invisible (`<iframe>`), sans changer de page.

L'attaque fonctionne ici quel que soit le navigateur, car la page piégée est servie par `localhost`, comme le site : pour le navigateur, c'est le **même site**, et `SameSite` ne joue pas (exercice D.3).

### Exercice D.2 : Le jeton

`includes/fonctions.php (ajout)` :

```php
<?php
// Le jeton de la session, créé au premier besoin et renouvelé après DUREE_JETON_CSRF
function jetonCsrf(): string
{
    $jeton = $_SESSION['csrf'] ?? null;

    if ($jeton === null || time() - $jeton['cree'] > DUREE_JETON_CSRF) {
        $jeton = ['valeur' => bin2hex(random_bytes(32)), 'cree' => time()];
        $_SESSION['csrf'] = $jeton;
    }

    return $jeton['valeur'];
}

// Le champ caché à placer dans chaque formulaire POST
function champCsrf(): string
{
    return '<input type="hidden" name="csrf" value="' . jetonCsrf() . '">';
}

// Arrête la requête si le jeton reçu n'est pas le bon
function verifierCsrf(): void
{
    $recu = $_POST['csrf'] ?? '';

    if (!is_string($recu) || !hash_equals(jetonCsrf(), $recu)) {
        http_response_code(403);
        $titre = 'Formulaire expiré';
        $pageActive = '';
        require __DIR__ . '/header.php';
        echo '<h1>Formulaire expiré</h1>';
        echo '<p>Ce formulaire a expiré ou ne vient pas de ce site. Revenez à la page précédente, rechargez-la et recommencez.</p>';
        echo '<p><a href="' . BASE_URL . '">Retour à l\'accueil</a></p>';
        require __DIR__ . '/footer.php';
        exit;
    }
}
```

La vérification se fait dans `init.php`, juste après `session_start()` (voir plus haut). Cette version de `jetonCsrf()` est celle de l'exercice D.4, avec l'expiration ; celle du cours suffit pour D.2.

Les formulaires modifiés, avec une ligne `<?= champCsrf() ?>` juste après la balise `<form method="post" …>` :

| Fichier | Formulaires |
|---|---|
| `includes/header.php` | Déconnexion |
| `includes/sections-eleve.php` | Suppression de chaque note |
| `connexion.php`, `mon-compte.php` | Connexion, changement de mot de passe |
| `admin/ajouter-note.php`, `admin/modifier-eleve.php`, `admin/inscrire.php`, `admin/creer-compte.php`, `admin/supprimer-eleve.php` | Un formulaire chacun |
| `admin/ajouter-eleve.php` | Le formulaire des étapes **et** celui du bouton `Annuler` |
| `admin/photo-eleve.php` (partie C) | Envoi et suppression de la photo |

- le formulaire de recherche, en `GET`, n'a pas besoin de jeton : il ne modifie rien ;
- le formulaire de **connexion** a aussi un jeton : sans lui, une page piégée pourrait connecter la victime au compte de l'attaquant, qui récupérerait ensuite ce qu'elle y saisit ;
- `is_string($recu)` protège contre un jeton envoyé sous forme de tableau (`csrf[]=…`), que `hash_equals()` refuserait par une erreur ;
- résultat : l'attaque rejouée avec la note n° 103 répond 403, et la note est toujours là.

Pour la partie C : si un envoi dépasse `post_max_size`, `$_POST` est vide, jeton compris. La requête est alors refusée par la vérification CSRF, avec le message « Formulaire expiré », avant même d'arriver à la page de la photo.

### Exercice D.3 : Les options du cookie de session

Voir `session_start([...])` dans `init.php`. La réponse du serveur contient `Set-Cookie: PHPSESSID=…; path=/; HttpOnly; SameSite=Lax`, et `document.cookie` dans la console n'affiche plus `PHPSESSID`.

Pour l'étape 3, la page piégée doit viser `http://localhost/…` dans son attribut `action`, et être ouverte par `http://127.0.0.1/…`. Le résultat attendu avec `SameSite=Lax` et la vérification du jeton désactivée : le cookie n'est pas envoyé, `supprimer-note.php` voit un visiteur non connecté, et le redirige vers la page de connexion. Le comportement exact dépend du navigateur et de sa version ; ce test n'a pas pu être fait ici.

### Exercice D.4 : Un jeton qui se renouvelle

- **Renouvellement à la connexion** : dans `Authentification::connecter()`, après `session_regenerate_id(true)`, la ligne `unset($_SESSION['csrf']);` force la création d'un nouveau jeton. À la déconnexion, la session est détruite, jeton compris. Test : un jeton relevé avant la connexion est refusé (403) après ;
- **Expiration** : `$_SESSION['csrf']` contient la valeur et l'heure de création (`time()`). `jetonCsrf()` en crée un nouveau quand `time() - cree` dépasse `DUREE_JETON_CSRF`, une constante de `config.php` ; un formulaire affiché avant l'expiration envoie alors l'ancien jeton, qui ne correspond plus ;
- **Page d'erreur** : `verifierCsrf()` affiche une page dans le gabarit, avec le code 403. Elle définit elle-même `$titre` et `$pageActive`, comme `pageIntrouvable()`.

Un jeton qui expire au milieu d'une saisie longue fait perdre le formulaire à l'utilisateur : la durée de 2 heures est un compromis. Les frameworks gardent en général le même jeton pendant toute la session.
