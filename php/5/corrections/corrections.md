# Corrections

## Partie A : Les sessions et les messages flash

### Exercice A.1 : Compteur de visites

`A/compteur.php` :

```php
<?php
session_start();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    unset($_SESSION['compteur']);
    header('Location: compteur.php');
    exit;
}

$_SESSION['compteur'] = ($_SESSION['compteur'] ?? 0) + 1;
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Compteur de visites</title>
</head>
<body>
    <p>Vous avez chargé cette page <?= $_SESSION['compteur'] ?> fois.</p>
    <form method="post">
        <button type="submit">Remettre à zéro</button>
    </form>
</body>
</html>
```

Observations :

- la fenêtre de navigation privée a sa propre session : son compteur repart à 1, et son cookie `PHPSESSID` a une autre valeur ;
- après la suppression du cookie dans les outils de développement, le compteur repart à 1 : le navigateur n'envoie plus d'identifiant, PHP crée une nouvelle session. L'ancienne existe toujours sur le serveur, mais plus personne ne peut la retrouver ;
- le bouton de remise à zéro redirige après le `POST`, pour qu'un `F5` ne renvoie pas le formulaire.

### Exercice A.2 : Un thème d'affichage

`A/theme.php` :

```php
<?php
// Code commun à page1.php et page2.php (exercice A.2)
session_start();

const THEMES = ['clair', 'sombre'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $choix = $_POST['theme'] ?? '';
    if (in_array($choix, THEMES, true)) {
        $_SESSION['theme'] = $choix;
    }
    // Redirection vers la page en cours (schéma POST, redirection, GET)
    header('Location: ' . $_SERVER['REQUEST_URI']);
    exit;
}

$theme = $_SESSION['theme'] ?? 'clair';
```

`A/page1.php` :

```php
<?php
require_once __DIR__ . '/theme.php';
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Page 1</title>
    <style>
        body { font-family: system-ui, sans-serif; padding: 1rem 2rem; }
        body.sombre { background: #263238; color: #eceff1; }
        body.sombre a { color: #90caf9; }
    </style>
</head>
<body class="<?= $theme ?>">
    <form method="post">
        <label for="theme">Thème</label>
        <select id="theme" name="theme">
            <?php foreach (THEMES as $t): ?>
                <option value="<?= $t ?>" <?= $t === $theme ? 'selected' : '' ?>><?= ucfirst($t) ?></option>
            <?php endforeach; ?>
        </select>
        <button type="submit">Appliquer</button>
    </form>

    <h1>Page 1</h1>
    <p><a href="page2.php">Aller à la page 2</a></p>
</body>
</html>
```

`page2.php` est identique, avec un lien vers `page1.php`.

- `$_SERVER['REQUEST_URI']` renvoie vers la page qui a envoyé le formulaire : le même `theme.php` sert aux deux pages ;
- une valeur hors liste (`rouge`, envoyée en modifiant l'option dans l'inspecteur) est ignorée, et le thème précédent est conservé ;
- la valeur de `$theme` peut être écrite dans l'attribut `class` sans `e()` : elle ne peut valoir que `clair` ou `sombre`.

### Exercice A.3 : Un fichier de démarrage et des messages flash

`includes/init.php` :

```php
<?php
// Inclus en premier par toutes les pages du site
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/fonctions.php';
require_once __DIR__ . '/requetes.php';
require_once __DIR__ . '/auth.php';

session_start();
```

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

// ---------------------------------------------------------------------
// Messages flash (V.A)
// ---------------------------------------------------------------------

// Ajoute un message à afficher sur la prochaine page, avec un lien facultatif
function ajouterFlash(string $type, string $message, ?string $lien = null): void
{
    $_SESSION['flash'][] = ['type' => $type, 'message' => $message, 'lien' => $lien];
}

// Renvoie les messages en attente, et les retire de la session
function recupererFlashs(): array
{
    $messages = $_SESSION['flash'] ?? [];
    unset($_SESSION['flash']);
    return $messages;
}
```

`init.php` inclut aussi `auth.php` (partie B). Chaque page commence désormais par :

```php
require_once __DIR__ . '/includes/init.php';
```

Les messages sont affichés au début du `<main>` dans `header.php` (voir l'exercice B.3 pour la version complète de l'en-tête). Le lien facultatif est passé à `e()`, comme le message.

Remplacements effectués :

| Page | Avant | Après |
|---|---|---|
| `admin/ajouter-note.php` | `?note=105` et relecture de la note | `ajouterFlash('succes', "La note n° 105 de Claire Lemoine a bien été enregistrée.", BASE_URL . 'eleve.php?id=3')` |
| `admin/modifier-eleve.php` | `&modifie=1` | `ajouterFlash('succes', 'Les informations ont été mises à jour.')` |
| `admin/supprimer-note.php` | `&note_supprimee=1` | `ajouterFlash('succes', 'La note a été supprimée.')` |
| `admin/supprimer-eleve.php` | `?supprime=1` | `ajouterFlash('succes', "L'élève … a été supprimé.")` |
| `admin/inscrire.php` | aucun message | `ajouterFlash('succes', "L'inscription a bien été enregistrée.")` |
| `admin/ajouter-eleve.php` | aucun message | `ajouterFlash('succes', "L'élève … a été créé.")` |

Les blocs `if (isset($_GET['…']))` disparaissent des pages qui affichaient ces messages. Le message de suppression d'un élève peut citer son nom : la page l'a lu avant de le supprimer.

### Exercice A.4 : Les derniers élèves consultés

Dans `eleve.php`, après la vérification de l'élève :

```php
$consultes = $_SESSION['derniers_eleves'] ?? [];
$consultes = array_diff($consultes, [$id]);          // retire l'élève s'il y était déjà
array_unshift($consultes, $id);                      // l'ajoute en tête
$_SESSION['derniers_eleves'] = array_slice($consultes, 0, 5);
```

`array_diff()` renvoie les valeurs du premier tableau absentes du second, et `array_unshift()` ajoute une valeur au début d'un tableau. Une solution avec `in_array()`, une boucle et un nouveau tableau est aussi correcte.

L'enregistrement se fait **après** la vérification de l'élève : un identifiant inconnu n'entre pas dans la liste.

`index.php` :

```php
<?php
require_once __DIR__ . '/includes/init.php';

$nombreEleves = compterEleves($pdo);
$nombreDepartements = compterDepartements($pdo);
$nombreMatieres = compterMatieres($pdo);

// Derniers élèves consultés (A.4), pour les enseignants et les administrateurs
$derniersConsultes = [];
if (aLeRole(['teacher', 'admin'])) {
    $ids = $_SESSION['derniers_eleves'] ?? [];

    // Une seule requête, puis remise dans l'ordre de la session
    $parId = [];
    foreach (elevesParIds($pdo, $ids) as $eleve) {
        $parId[$eleve['student_id']] = $eleve;
    }
    foreach ($ids as $id) {
        if (isset($parId[$id])) {   // un élève supprimé entre-temps est ignoré
            $derniersConsultes[] = $parId[$id];
        }
    }
}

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

<?php if (count($derniersConsultes) > 0): ?>
    <h2>Derniers élèves consultés</h2>
    <ul>
        <?php foreach ($derniersConsultes as $eleve): ?>
            <li>
                <a href="<?= BASE_URL ?>eleve.php?id=<?= $eleve['student_id'] ?>">
                    <?= e($eleve['first_name']) ?> <?= e($eleve['last_name']) ?>
                </a>
            </li>
        <?php endforeach; ?>
    </ul>
<?php endif; ?>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

La fonction `elevesParIds()` est dans `requetes.php` (voir partie B). Le tableau `$parId`, indexé par identifiant, permet de remettre les élèves dans l'ordre de la session, et d'ignorer sans erreur un identifiant qui ne correspond plus à aucun élève.

Test : après avoir consulté les élèves 3, 13, 41, 3, 1, 2 et 4, la liste affiche David Berger, Bob Martin, Alice Dupont, Claire Lemoine, Ibrahima N'Diaye. Après la suppression de David Berger, il disparaît de la liste.

La liste n'est affichée qu'aux enseignants et aux administrateurs, les seuls à pouvoir ouvrir les fiches (exercice B.3).

### Exercice A.5 : Un formulaire en plusieurs étapes

`admin/ajouter-eleve.php` :

```php
<?php
require_once __DIR__ . '/../includes/init.php';
$utilisateur = exigerRole(['admin']);

// Les champs de chaque étape
const CHAMPS_ETAPES = [
    1 => ['first_name', 'last_name', 'birth_date'],
    2 => ['email', 'phone_number', 'city'],
    3 => ['department_id'],
];

// Vérifie les valeurs d'une étape, et renvoie les erreurs
function validerEtape(int $etape, array $valeurs): array
{
    $erreurs = [];

    if ($etape === 1) {
        foreach (['first_name' => 'Le prénom', 'last_name' => 'Le nom'] as $champ => $libelle) {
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
    }

    if ($etape === 2) {
        if ($valeurs['email'] !== '' && filter_var($valeurs['email'], FILTER_VALIDATE_EMAIL) === false) {
            $erreurs['email'] = "L'adresse email n'est pas valide.";
        }
        if ($valeurs['phone_number'] !== '' && preg_match('/^0[0-9]{9}$/', $valeurs['phone_number']) !== 1) {
            $erreurs['phone_number'] = 'Le téléphone doit contenir 10 chiffres et commencer par 0.';
        }
        if ($valeurs['city'] === '') {
            $erreurs['city'] = 'La ville est obligatoire.';
        } elseif (mb_strlen($valeurs['city']) > 50) {
            $erreurs['city'] = 'La ville ne doit pas dépasser 50 caractères.';
        }
    }

    if ($etape === 3) {
        if (filter_var($valeurs['department_id'], FILTER_VALIDATE_INT) === false) {
            $erreurs['department_id'] = 'Choisissez un département dans la liste.';
        }
    }

    return $erreurs;
}

function afficherErreur(array $erreurs, string $champ): void
{
    if (isset($erreurs[$champ])) {
        echo '<span class="erreur">' . $erreurs[$champ] . '</span>';
    }
}

// Données du formulaire, conservées dans la session entre les étapes
$formulaire = $_SESSION['nouvel_eleve'] ?? ['etape_validee' => 0, 'valeurs' => []];

// Annuler : on oublie tout
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['annuler'])) {
    unset($_SESSION['nouvel_eleve']);
    rediriger('admin/ajouter-eleve.php');
}

// Étape demandée, limitée à la première étape incomplète
$etape = filter_var($_GET['etape'] ?? '', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1, 'max_range' => 3]]);
if ($etape === false) {
    $etape = 1;
}
if ($etape > $formulaire['etape_validee'] + 1) {
    rediriger('admin/ajouter-eleve.php?etape=' . ($formulaire['etape_validee'] + 1));
}

// Valeurs affichées dans les champs : celles de la session, ou vides
$valeurs = [];
foreach (CHAMPS_ETAPES[$etape] as $champ) {
    $valeurs[$champ] = $formulaire['valeurs'][$champ] ?? '';
}
$erreurs = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    foreach (CHAMPS_ETAPES[$etape] as $champ) {
        $valeurs[$champ] = trim($_POST[$champ] ?? '');
    }
    $erreurs = validerEtape($etape, $valeurs);

    if (count($erreurs) === 0) {
        // Étape valide : on la range dans la session
        $formulaire['valeurs'] = array_merge($formulaire['valeurs'], $valeurs);
        $formulaire['etape_validee'] = max($formulaire['etape_validee'], $etape);
        $_SESSION['nouvel_eleve'] = $formulaire;

        if ($etape < 3) {
            rediriger('admin/ajouter-eleve.php?etape=' . ($etape + 1));
        }

        // Dernière étape : création de l'élève et de son inscription
        $v = $formulaire['valeurs'];
        try {
            $idEleve = ajouterEleve($pdo, [
                'first_name' => $v['first_name'],
                'last_name' => $v['last_name'],
                'birth_date' => $v['birth_date'],
                'email' => videEnNull($v['email']),
                'phone_number' => videEnNull($v['phone_number']),
                'city' => $v['city'],
            ], (int) $v['department_id']);

            unset($_SESSION['nouvel_eleve']);
            ajouterFlash('succes', "L'élève {$v['first_name']} {$v['last_name']} a été créé.");
            rediriger('eleve.php?id=' . $idEleve);
        } catch (PDOException $e) {
            // ajouterEleve() a annulé la transaction : aucun élève n'a été créé
            if ($e->errorInfo[1] === 1452) {
                $erreurs['department_id'] = 'Ce département n\'existe pas.';
            } else {
                throw $e;
            }
        }
    }
}

$departements = listerDepartements($pdo);
$recap = $formulaire['valeurs'];

$titre = 'Nouvel élève';
$pageActive = 'ajouter-eleve';
require __DIR__ . '/../includes/header.php';
?>

<h1>Nouvel élève · étape <?= $etape ?> sur 3</h1>

<form method="post" novalidate>
    <?php if ($etape === 1): ?>
        <h2>Identité</h2>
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

    <?php elseif ($etape === 2): ?>
        <h2>Coordonnées</h2>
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

    <?php else: ?>
        <h2>Département et récapitulatif</h2>
        <ul>
            <li>Nom : <?= e($recap['first_name']) ?> <?= e($recap['last_name']) ?></li>
            <li>Date de naissance : <?= formaterDate($recap['birth_date']) ?></li>
            <li>Email : <?= e($recap['email'] !== '' ? $recap['email'] : 'non renseigné') ?></li>
            <li>Téléphone : <?= e($recap['phone_number'] !== '' ? $recap['phone_number'] : 'non renseigné') ?></li>
            <li>Ville : <?= e($recap['city']) ?></li>
        </ul>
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
    <?php endif; ?>

    <p class="actions">
        <?php if ($etape > 1): ?>
            <a href="<?= BASE_URL ?>admin/ajouter-eleve.php?etape=<?= $etape - 1 ?>">Étape précédente</a>
        <?php endif; ?>
        <button type="submit"><?= $etape < 3 ? 'Étape suivante' : 'Créer l\'élève' ?></button>
    </p>
</form>

<form method="post">
    <button type="submit" name="annuler" value="1">Annuler</button>
</form>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

Organisation :

- `$_SESSION['nouvel_eleve']` contient deux clés : `etape_validee`, la dernière étape validée, et `valeurs`, toutes les valeurs déjà saisies ;
- la constante `CHAMPS_ETAPES` liste les champs de chaque étape : la récupération des valeurs, le préremplissage et l'enregistrement en session fonctionnent avec une seule boucle, quelle que soit l'étape ;
- `validerEtape()` regroupe les règles de validation, déjà écrites dans la partie IV ;
- une étape demandée au-delà de `etape_validee + 1` redirige vers la première étape incomplète : impossible d'ouvrir directement `?etape=3` ;
- le bouton `Annuler` est dans un **second formulaire**, pour ne pas envoyer les champs de l'étape ni déclencher leur validation ;
- en cas d'échec de la création (département `99` modifié dans l'inspecteur), les données restent en session et l'étape 3 s'affiche avec l'erreur.

`array_merge()` fusionne deux tableaux associatifs ; pour une même clé, la valeur du second remplace celle du premier. Une boucle `foreach` qui recopie chaque valeur est aussi correcte.

### Exercice A.6 : Un choix qui dure

`A/theme.php (version avec cookie)` :

```php
<?php
// Version avec cookie (exercice A.6) : le choix est conservé 30 jours
const THEMES = ['clair', 'sombre'];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (isset($_POST['oublier'])) {
        // Une date d'expiration passée supprime le cookie
        setcookie('theme', '', ['expires' => time() - 3600, 'path' => '/']);
    } else {
        $choix = $_POST['theme'] ?? '';
        if (in_array($choix, THEMES, true)) {
            setcookie('theme', $choix, [
                'expires' => time() + 30 * 24 * 3600,
                'path' => '/',
                'httponly' => true,
                'samesite' => 'Lax',
            ]);
        }
    }
    header('Location: ' . $_SERVER['REQUEST_URI']);
    exit;
}

// La valeur du cookie vient du navigateur : elle est validée
$theme = $_COOKIE['theme'] ?? 'clair';
if (!in_array($theme, THEMES, true)) {
    $theme = 'clair';
}
```

Les pages ajoutent un second bouton dans le formulaire : `<button type="submit" name="oublier" value="1">Oublier mon choix</button>`.

- `httponly` empêche le JavaScript de la page de lire le cookie, et `samesite` limite son envoi depuis d'autres sites. Ces deux options ne sont pas demandées dans l'énoncé, mais elles sont de bonnes habitudes pour tout cookie ;
- un cookie modifié en `rouge` ou en `<script>` est rejeté par la liste blanche : la page revient au thème clair, sans erreur et sans rien afficher de la valeur reçue ;
- le cookie est créé pendant la requête `POST`, mais il n'est lu qu'à la requête suivante, celle qui suit la redirection.

---

## Partie B : Connexion, mots de passe et rôles

### Exercice B.1 : Le hachage

`A/hachage.php` :

```php
<?php
require_once __DIR__ . '/../site/includes/config.php';
require_once __DIR__ . '/../site/includes/db.php';

$motDePasse = 'Campus2026!';

$hachage1 = password_hash($motDePasse, PASSWORD_DEFAULT);
$hachage2 = password_hash($motDePasse, PASSWORD_DEFAULT);

$hachageBase = $pdo->query('SELECT password FROM account LIMIT 1')->fetchColumn();
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Hachage</title>
</head>
<body>
    <h1>1. Deux hachages du même mot de passe</h1>
    <p><code><?= $hachage1 ?></code> (<?= strlen($hachage1) ?> caractères)</p>
    <p><code><?= $hachage2 ?></code> (<?= strlen($hachage2) ?> caractères)</p>

    <h1>2. Vérification</h1>
    <p>Avec le premier : <?= password_verify($motDePasse, $hachage1) ? 'true' : 'false' ?></p>
    <p>Avec le second : <?= password_verify($motDePasse, $hachage2) ? 'true' : 'false' ?></p>

    <h1>3. Le hachage de la table account</h1>
    <p><code><?= $hachageBase ?></code></p>
    <p>Campus2026! : <?= password_verify('Campus2026!', $hachageBase) ? 'true' : 'false' ?></p>
    <p>campus2026! : <?= password_verify('campus2026!', $hachageBase) ? 'true' : 'false' ?></p>

    <h1>4. Informations</h1>
    <pre><?php print_r(password_get_info($hachageBase)); ?></pre>
</body>
</html>
```

Résultats :

- deux hachages **différents** de 60 caractères, qui commencent tous deux par `$2y$10$` : le sel aléatoire change à chaque appel ;
- `password_verify()` renvoie `true` avec chacun des deux ;
- avec le hachage de la base : `true` pour `Campus2026!`, `false` pour `campus2026!` ;
- `password_get_info()` : `algoName => bcrypt`, `cost => 10`.

Selon la version de PHP installée, le coût par défaut de `password_hash()` peut être plus élevé (12 depuis PHP 8.4). Les hachages produits commencent alors par `$2y$12$` : c'est normal, et `password_verify()` accepte toujours les anciens hachages de coût 10.

### Exercice B.2 : Connexion et déconnexion

`connexion.php` :

```php
<?php
require_once __DIR__ . '/includes/init.php';

// Déjà connecté : rien à faire ici
if (utilisateurConnecte() !== null) {
    rediriger('index.php');
}

$erreur = '';
$email = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = trim($_POST['email'] ?? '');
    $motDePasse = $_POST['mot_de_passe'] ?? '';

    $compte = trouverCompteParEmail($pdo, $email);

    if ($compte !== null && password_verify($motDePasse, $compte['password'])) {
        // Nouvel identifiant de session à chaque connexion (fixation de session)
        session_regenerate_id(true);

        $_SESSION['utilisateur'] = [
            'id' => $compte['account_id'],
            'nom' => $compte['display_name'],
            'role' => $compte['role'],
            'student_id' => $compte['student_id'],
        ];
        ajouterFlash('succes', 'Bienvenue, ' . $compte['display_name'] . ' !');

        // Page demandée avant la connexion, sinon page d'accueil du rôle
        $pageParDefaut = $compte['role'] === 'student' ? 'mon-espace.php' : 'index.php';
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

`deconnexion.php` :

```php
<?php
require_once __DIR__ . '/includes/init.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $_SESSION = [];
    session_destroy();

    // Nouvelle session vide, pour pouvoir y ranger le message
    session_start();
    ajouterFlash('succes', 'Vous êtes déconnecté.');
}

rediriger('index.php');
```

La version finale de `connexion.php` contient aussi le retour à la page demandée (B.3) et l'arrivée des élèves sur leur espace (B.4).

- un utilisateur déjà connecté qui ouvre `connexion.php` est renvoyé vers l'accueil ;
- le mot de passe faux et l'email inconnu donnent exactement le même message ;
- dans les outils de développement, la valeur de `PHPSESSID` change au moment de la connexion : c'est l'effet de `session_regenerate_id(true)` ;
- `autocomplete="username"` et `autocomplete="current-password"` aident le navigateur et les gestionnaires de mots de passe à remplir le formulaire.

### Exercice B.3 : Protéger le site

`includes/auth.php` :

```php
<?php
// Le tableau de l'utilisateur connecté, ou null
function utilisateurConnecte(): ?array
{
    return $_SESSION['utilisateur'] ?? null;
}

// L'utilisateur connecté a-t-il l'un de ces rôles ?
function aLeRole(array $roles): bool
{
    $utilisateur = utilisateurConnecte();
    return $utilisateur !== null && in_array($utilisateur['role'], $roles, true);
}

// Redirige vers la connexion si personne n'est connecté
function exigerConnexion(): array
{
    $utilisateur = utilisateurConnecte();

    if ($utilisateur === null) {
        // On retient la page demandée, pour y revenir après la connexion
        $_SESSION['retour'] = $_SERVER['REQUEST_URI'];
        ajouterFlash('erreur', 'Connectez-vous pour accéder à cette page.');
        rediriger('connexion.php');
    }

    return $utilisateur;
}

// Refuse l'accès si l'utilisateur n'a aucun des rôles demandés
function exigerRole(array $roles): array
{
    $utilisateur = exigerConnexion();

    if (!in_array($utilisateur['role'], $roles, true)) {
        http_response_code(403);
        $titre = 'Accès refusé';
        $pageActive = '';
        require __DIR__ . '/header.php';
        echo '<h1>Accès refusé</h1>';
        echo '<p>Vous n\'avez pas les droits nécessaires pour accéder à cette page.</p>';
        require __DIR__ . '/footer.php';
        exit;
    }

    return $utilisateur;
}

// Libellé français d'un rôle
function libelleRole(string $role): string
{
    return match ($role) {
        'student' => 'Élève',
        'teacher' => 'Enseignant',
        'admin' => 'Administrateur',
        default => $role,
    };
}
```

`includes/header.php` :

```php
<?php $utilisateurEnTete = utilisateurConnecte(); ?>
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
            <a href="<?= BASE_URL ?>matieres.php" class="<?= $pageActive === 'matieres' ? 'actif' : '' ?>">Matières</a>
            <?php if (aLeRole(['student'])): ?>
                <a href="<?= BASE_URL ?>mon-espace.php" class="<?= $pageActive === 'mon-espace' ? 'actif' : '' ?>">Mon espace</a>
            <?php endif; ?>
            <?php if (aLeRole(['teacher', 'admin'])): ?>
                <a href="<?= BASE_URL ?>eleves.php" class="<?= $pageActive === 'eleves' ? 'actif' : '' ?>">Élèves</a>
                <a href="<?= BASE_URL ?>recherche.php" class="<?= $pageActive === 'recherche' ? 'actif' : '' ?>">Recherche</a>
                <a href="<?= BASE_URL ?>admin/ajouter-note.php" class="<?= $pageActive === 'ajouter-note' ? 'actif' : '' ?>">Ajouter une note</a>
            <?php endif; ?>
            <?php if (aLeRole(['admin'])): ?>
                <a href="<?= BASE_URL ?>admin/inscrire.php" class="<?= $pageActive === 'inscrire' ? 'actif' : '' ?>">Inscrire</a>
                <a href="<?= BASE_URL ?>admin/ajouter-eleve.php" class="<?= $pageActive === 'ajouter-eleve' ? 'actif' : '' ?>">Nouvel élève</a>
                <a href="<?= BASE_URL ?>admin/comptes.php" class="<?= $pageActive === 'comptes' ? 'actif' : '' ?>">Comptes</a>
            <?php endif; ?>
        </nav>
        <div class="utilisateur">
            <?php if ($utilisateurEnTete !== null): ?>
                <a href="<?= BASE_URL ?>mon-compte.php"><?= e($utilisateurEnTete['nom']) ?></a>
                <form class="en-ligne" method="post" action="<?= BASE_URL ?>deconnexion.php">
                    <button type="submit">Se déconnecter</button>
                </form>
            <?php else: ?>
                <a href="<?= BASE_URL ?>connexion.php">Se connecter</a>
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
```

Chaque page protégée ajoute une ligne juste après l'inclusion de `init.php`, par exemple :

```php
require_once __DIR__ . '/../includes/init.php';
$utilisateur = exigerRole(['admin']);
```

Résultats des tests, par adresse tapée directement :

| Page | Non connecté | Élève | Enseignant | Administrateur |
|---|---|---|---|---|
| `index.php`, `matieres.php`, `matiere.php` | 200 | 200 | 200 | 200 |
| `eleves.php`, `eleve.php`, `recherche.php`, `admin/ajouter-note.php` | 302 vers la connexion | 403 | 200 | 200 |
| `admin/modifier-eleve.php`, `admin/inscrire.php`, `admin/comptes.php` | 302 vers la connexion | 403 | 403 | 200 |
| `mon-espace.php` | 302 vers la connexion | 200 | 403 | 403 |
| `mon-compte.php` | 302 vers la connexion | 200 | 200 | 200 |

Après une redirection vers la connexion depuis `eleves.php?page=2`, un enseignant qui se connecte revient bien sur `eleves.php?page=2`.

Dans `header.php`, l'utilisateur est lu une seule fois dans `$utilisateurEnTete`. Le nom n'est pas `$utilisateur`, pour ne pas écraser la variable de la page qui inclut l'en-tête. La fonction `libelleRole()` sert aux pages des comptes.

### Exercice B.4 : Mon espace

`mon-espace.php` :

```php
<?php
require_once __DIR__ . '/includes/init.php';
$utilisateur = exigerRole(['student']);

// L'élève vient de la session, jamais de l'adresse
$idEleve = $utilisateur['student_id'];
$eleve = trouverEleve($pdo, $idEleve);

if ($eleve === null) {
    pageIntrouvable('Votre fiche élève est introuvable.');
}

$departements = departementsEleve($pdo, $idEleve);
$notes = notesEleve($pdo, $idEleve);
$moyennes = moyennesParMatiereEleve($pdo, $idEleve);

$titre = 'Mon espace';
$pageActive = 'mon-espace';
require __DIR__ . '/includes/header.php';
?>

<h1>Mon espace</h1>
<p><?= e($eleve['first_name']) ?> <?= e($eleve['last_name']) ?></p>

<?php require __DIR__ . '/includes/sections-eleve.php'; ?>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

`includes/sections-eleve.php` :

```php
<?php
// Sections communes à eleve.php et mon-espace.php
// Variables attendues : $eleve, $departements, $notes, $moyennes
?>
<ul>
    <li>Date de naissance : <?= formaterDate($eleve['birth_date']) ?></li>
    <li>Ville : <?= e($eleve['city']) ?></li>
    <li>Email : <?= e($eleve['email'] ?? 'non renseigné') ?></li>
    <li>Téléphone : <?= e($eleve['phone_number'] ?? 'non renseigné') ?></li>
    <li>Moyenne : <?= $eleve['average_grade'] === null ? 'aucune note' : formaterNote($eleve['average_grade']) . ' / 20' ?></li>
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
            <?php if (aLeRole(['teacher', 'admin'])): ?>
                <th></th>
            <?php endif; ?>
        </tr>
        <?php foreach ($notes as $note): ?>
            <tr>
                <td><?= formaterDate($note['note_date']) ?></td>
                <td><a href="<?= BASE_URL ?>matiere.php?id=<?= $note['subject_id'] ?>"><?= e($note['subject_name']) ?></a></td>
                <td><?= formaterNote($note['grade']) ?></td>
                <?php if (aLeRole(['teacher', 'admin'])): ?>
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
$utilisateur = exigerRole(['teacher', 'admin']);

$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
$eleve = $id === false ? null : trouverEleve($pdo, $id);

if ($eleve === null) {
    pageIntrouvable('Cet élève n\'existe pas.');
}

// Derniers élèves consultés (A.4) : le plus récent en tête, sans doublon, 5 au plus
$consultes = $_SESSION['derniers_eleves'] ?? [];
$consultes = array_diff($consultes, [$id]);          // retire l'élève s'il y était déjà
array_unshift($consultes, $id);                      // l'ajoute en tête
$_SESSION['derniers_eleves'] = array_slice($consultes, 0, 5);

$departements = departementsEleve($pdo, $id);
$notes = notesEleve($pdo, $id);
$moyennes = moyennesParMatiereEleve($pdo, $id);

$titre = $eleve['first_name'] . ' ' . $eleve['last_name'];
$pageActive = 'eleves';
require __DIR__ . '/includes/header.php';
?>

<h1><?= e($eleve['first_name']) ?> <?= e($eleve['last_name']) ?></h1>

<p class="actions">
    <a href="<?= BASE_URL ?>recherche.php?ville=<?= urlencode($eleve['city']) ?>">Voir les élèves de <?= e($eleve['city']) ?></a>
    <?php if (aLeRole(['admin'])): ?>
        <a href="<?= BASE_URL ?>admin/modifier-eleve.php?id=<?= $eleve['student_id'] ?>">Modifier</a>
        <a href="<?= BASE_URL ?>admin/supprimer-eleve.php?id=<?= $eleve['student_id'] ?>">Supprimer l'élève</a>
    <?php endif; ?>
</p>

<?php require __DIR__ . '/includes/sections-eleve.php'; ?>

<p><a href="<?= BASE_URL ?>eleves.php">Retour à la liste des élèves</a></p>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

- `mon-espace.php` ne lit **aucun** paramètre : l'adresse `mon-espace.php?id=1`, ouverte par Claire Lemoine, affiche toujours ses propres notes ;
- `sections-eleve.php` est un morceau de page qui utilise les variables de la page qui l'inclut (`$eleve`, `$departements`, `$notes`, `$moyennes`). Le commentaire en tête les liste, pour qu'on sache quoi définir avant de l'inclure ;
- les boutons de suppression de notes n'apparaissent que pour les enseignants et les administrateurs : un élève voit ses notes sans pouvoir les supprimer. La page `supprimer-note.php` vérifie de toute façon le rôle elle-même ;
- le cas `$eleve === null` dans `mon-espace.php` couvre un compte élève dont l'élève aurait été supprimé. Avec `ON DELETE CASCADE` sur `account.student_id`, le compte est normalement supprimé avec l'élève, mais la session de cet élève peut encore être ouverte.

### Exercice B.5 : Changer son mot de passe

`mon-compte.php` :

```php
<?php
require_once __DIR__ . '/includes/init.php';
$utilisateur = exigerConnexion();

$compte = trouverCompte($pdo, $utilisateur['id']);
$erreurs = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $actuel = $_POST['actuel'] ?? '';
    $nouveau = $_POST['nouveau'] ?? '';
    $confirmation = $_POST['confirmation'] ?? '';

    if (!password_verify($actuel, $compte['password'])) {
        $erreurs['actuel'] = 'Le mot de passe actuel est incorrect.';
    }

    if (mb_strlen($nouveau) < 8
        || preg_match('/[A-Z]/', $nouveau) !== 1
        || preg_match('/[a-z]/', $nouveau) !== 1
        || preg_match('/[0-9]/', $nouveau) !== 1
    ) {
        $erreurs['nouveau'] = 'Le mot de passe doit contenir au moins 8 caractères, dont une majuscule, une minuscule et un chiffre.';
    } elseif ($nouveau === $actuel) {
        $erreurs['nouveau'] = 'Le nouveau mot de passe doit être différent de l\'actuel.';
    }

    if ($confirmation !== $nouveau) {
        $erreurs['confirmation'] = 'La confirmation ne correspond pas au nouveau mot de passe.';
    }

    if (count($erreurs) === 0) {
        modifierMotDePasse($pdo, $compte['account_id'], password_hash($nouveau, PASSWORD_DEFAULT));
        ajouterFlash('succes', 'Votre mot de passe a été modifié.');
        rediriger('mon-compte.php');
    }
}

$titre = 'Mon compte';
$pageActive = '';
require __DIR__ . '/includes/header.php';
?>

<h1>Mon compte</h1>

<ul>
    <li>Nom : <?= e($compte['display_name']) ?></li>
    <li>Email : <?= e($compte['email']) ?></li>
    <li>Rôle : <?= libelleRole($compte['role']) ?></li>
</ul>

<h2>Changer de mot de passe</h2>

<form method="post" class="connexion" novalidate>
    <p>
        <label for="actuel">Mot de passe actuel</label>
        <input type="password" id="actuel" name="actuel" autocomplete="current-password">
        <?php if (isset($erreurs['actuel'])): ?>
            <span class="erreur"><?= $erreurs['actuel'] ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="nouveau">Nouveau mot de passe</label>
        <input type="password" id="nouveau" name="nouveau" autocomplete="new-password">
        <?php if (isset($erreurs['nouveau'])): ?>
            <span class="erreur"><?= $erreurs['nouveau'] ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="confirmation">Confirmation</label>
        <input type="password" id="confirmation" name="confirmation" autocomplete="new-password">
        <?php if (isset($erreurs['confirmation'])): ?>
            <span class="erreur"><?= $erreurs['confirmation'] ?></span>
        <?php endif; ?>
    </p>
    <button type="submit">Modifier le mot de passe</button>
</form>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

- le hachage actuel est relu dans la base : il n'est pas dans la session, et il a pu changer depuis la connexion ;
- l'ancien mot de passe reste valable jusqu'à l'enregistrement du nouveau : test fait, la connexion avec le nouveau mot de passe fonctionne après le changement ;
- `modifierMotDePasse()` est dans `requetes.php`.

Une amélioration possible, pour les plus rapides : appeler `session_regenerate_id(true)` après le changement de mot de passe.

### Exercice B.6 : Gérer les comptes

`admin/comptes.php` :

```php
<?php
require_once __DIR__ . '/../includes/init.php';
$utilisateur = exigerRole(['admin']);

$comptes = listerComptes($pdo);

$titre = 'Comptes';
$pageActive = 'comptes';
require __DIR__ . '/../includes/header.php';
?>

<h1>Comptes</h1>

<p><a href="<?= BASE_URL ?>admin/creer-compte.php">Créer un compte</a></p>

<table>
    <tr>
        <th>Nom affiché</th>
        <th>Email</th>
        <th>Rôle</th>
        <th>Élève relié</th>
    </tr>
    <?php foreach ($comptes as $compte): ?>
        <tr>
            <td><?= e($compte['display_name']) ?></td>
            <td><?= e($compte['email']) ?></td>
            <td><?= libelleRole($compte['role']) ?></td>
            <td>
                <?php if ($compte['student_id'] !== null): ?>
                    <a href="<?= BASE_URL ?>eleve.php?id=<?= $compte['student_id'] ?>">
                        <?= e($compte['first_name']) ?> <?= e($compte['last_name']) ?>
                    </a>
                <?php else: ?>
                    —
                <?php endif; ?>
            </td>
        </tr>
    <?php endforeach; ?>
</table>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

`admin/creer-compte.php` :

```php
<?php
require_once __DIR__ . '/../includes/init.php';
$utilisateur = exigerRole(['admin']);

$roles = ['student', 'teacher', 'admin'];
$eleves = elevesSansCompte($pdo);

$erreurs = [];
$valeurs = ['email' => '', 'display_name' => '', 'role' => 'student', 'student_id' => ''];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    foreach ($valeurs as $champ => $defaut) {
        $valeurs[$champ] = trim($_POST[$champ] ?? '');
    }
    $motDePasse = $_POST['mot_de_passe'] ?? '';

    // Email
    if (filter_var($valeurs['email'], FILTER_VALIDATE_EMAIL) === false) {
        $erreurs['email'] = "L'adresse email n'est pas valide.";
    } elseif (emailCompteExiste($pdo, $valeurs['email'])) {
        $erreurs['email'] = 'Cette adresse est déjà utilisée par un compte.';
    }

    // Rôle
    if (!in_array($valeurs['role'], $roles, true)) {
        $erreurs['role'] = 'Choisissez un rôle dans la liste.';
    }

    // Règle vérifiée par l'application : élève obligatoire pour un compte student,
    // interdit pour les autres rôles
    $idEleve = null;
    $eleve = null;
    if ($valeurs['role'] === 'student') {
        $idEleve = filter_var($valeurs['student_id'], FILTER_VALIDATE_INT);
        $eleve = $idEleve === false ? null : trouverEleve($pdo, $idEleve);
        if ($eleve === null) {
            $erreurs['student_id'] = 'Un compte élève doit être relié à un élève.';
            $idEleve = null;
        }
    } elseif ($valeurs['student_id'] !== '') {
        $erreurs['student_id'] = 'Seul un compte élève peut être relié à un élève.';
    }

    // Nom affiché : rempli automatiquement pour un élève
    if ($valeurs['display_name'] === '' && $eleve !== null) {
        $valeurs['display_name'] = $eleve['first_name'] . ' ' . $eleve['last_name'];
    }
    if ($valeurs['display_name'] === '') {
        $erreurs['display_name'] = 'Le nom affiché est obligatoire.';
    } elseif (mb_strlen($valeurs['display_name']) > 100) {
        $erreurs['display_name'] = 'Le nom affiché ne doit pas dépasser 100 caractères.';
    }

    // Mot de passe provisoire
    if (mb_strlen($motDePasse) < 8
        || preg_match('/[A-Z]/', $motDePasse) !== 1
        || preg_match('/[a-z]/', $motDePasse) !== 1
        || preg_match('/[0-9]/', $motDePasse) !== 1
    ) {
        $erreurs['mot_de_passe'] = 'Le mot de passe doit contenir au moins 8 caractères, dont une majuscule, une minuscule et un chiffre.';
    }

    if (count($erreurs) === 0) {
        try {
            creerCompte(
                $pdo,
                $valeurs['email'],
                password_hash($motDePasse, PASSWORD_DEFAULT),
                $valeurs['display_name'],
                $valeurs['role'],
                $idEleve
            );
            ajouterFlash('succes', 'Le compte de ' . $valeurs['display_name'] . ' a été créé.');
            rediriger('admin/comptes.php');
        } catch (PDOException $e) {
            // 1062 : email déjà utilisé (uq_account_email) ou élève qui a déjà un compte (uq_account_student)
            if ($e->errorInfo[1] === 1062) {
                $erreurs['email'] = 'Cette adresse est déjà utilisée, ou cet élève a déjà un compte.';
            } else {
                throw $e;
            }
        }
    }
}

$titre = 'Créer un compte';
$pageActive = 'comptes';
require __DIR__ . '/../includes/header.php';
?>

<h1>Créer un compte</h1>

<form method="post" novalidate>
    <p>
        <label for="email">Email</label>
        <input type="email" id="email" name="email" value="<?= e($valeurs['email']) ?>">
        <?php if (isset($erreurs['email'])): ?>
            <span class="erreur"><?= $erreurs['email'] ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="role">Rôle</label>
        <select id="role" name="role">
            <?php foreach ($roles as $role): ?>
                <option value="<?= $role ?>" <?= $role === $valeurs['role'] ? 'selected' : '' ?>><?= libelleRole($role) ?></option>
            <?php endforeach; ?>
        </select>
        <?php if (isset($erreurs['role'])): ?>
            <span class="erreur"><?= $erreurs['role'] ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="student_id">Élève (compte élève uniquement)</label>
        <select id="student_id" name="student_id">
            <option value="">Aucun</option>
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
        <label for="display_name">Nom affiché (facultatif pour un élève)</label>
        <input type="text" id="display_name" name="display_name" value="<?= e($valeurs['display_name']) ?>">
        <?php if (isset($erreurs['display_name'])): ?>
            <span class="erreur"><?= $erreurs['display_name'] ?></span>
        <?php endif; ?>
    </p>
    <p>
        <label for="mot_de_passe">Mot de passe provisoire</label>
        <input type="password" id="mot_de_passe" name="mot_de_passe" autocomplete="new-password">
        <?php if (isset($erreurs['mot_de_passe'])): ?>
            <span class="erreur"><?= $erreurs['mot_de_passe'] ?></span>
        <?php endif; ?>
    </p>
    <button type="submit">Créer le compte</button>
</form>

<?php require __DIR__ . '/../includes/footer.php'; ?>
```

- la règle « élève obligatoire pour un compte élève, interdit pour les autres » est entièrement vérifiée en PHP. Le commentaire de `scholar_php.sql` explique pourquoi MySQL ne peut pas la porter (pas de `CHECK` sur une colonne avec `ON DELETE CASCADE`) : c'est l'exemple concret d'une règle « vérifiée par l'application » ;
- la liste déroulante ne propose que les élèves sans compte, grâce au `LEFT JOIN … WHERE a.account_id IS NULL` de `elevesSansCompte()`. Un élève qui a déjà un compte, envoyé en modifiant l'option, est refusé par la contrainte `uq_account_student` : erreur `1062`, interceptée ;
- le message d'erreur du `catch` couvre les deux contraintes `UNIQUE`, puisque les deux donnent le code `1062`. Pour les distinguer, on peut chercher le nom de la contrainte dans `$e->errorInfo[2]` ;
- test : le compte de Bob Martin (n° 2) est créé avec le nom affiché rempli automatiquement, et sa connexion le mène à son espace.

### Requêtes ajoutées dans `requetes.php`

`includes/requetes.php (ajouts de la partie V)` :

```php
<?php
// … fonctions de la partie IV …

// ---------------------------------------------------------------------
// Derniers élèves consultés (A.4)
// ---------------------------------------------------------------------

// Les élèves dont l'identifiant est dans la liste, en une seule requête
function elevesParIds(PDO $pdo, array $ids): array
{
    if (count($ids) === 0) {
        return [];
    }

    $marqueurs = implode(', ', array_fill(0, count($ids), '?'));
    $requete = $pdo->prepare("
        SELECT student_id, first_name, last_name
        FROM student
        WHERE student_id IN ($marqueurs)
    ");
    $requete->execute($ids);

    return $requete->fetchAll();
}

// ---------------------------------------------------------------------
// Comptes (partie B)
// ---------------------------------------------------------------------

function trouverCompteParEmail(PDO $pdo, string $email): ?array
{
    $requete = $pdo->prepare('
        SELECT account_id, email, password, display_name, role, student_id
        FROM account
        WHERE email = ?
    ');
    $requete->execute([$email]);
    $compte = $requete->fetch();

    return $compte === false ? null : $compte;
}

function trouverCompte(PDO $pdo, int $id): ?array
{
    $requete = $pdo->prepare('
        SELECT account_id, email, password, display_name, role, student_id
        FROM account
        WHERE account_id = ?
    ');
    $requete->execute([$id]);
    $compte = $requete->fetch();

    return $compte === false ? null : $compte;
}

function modifierMotDePasse(PDO $pdo, int $idCompte, string $hachage): void
{
    $requete = $pdo->prepare('UPDATE account SET password = ? WHERE account_id = ?');
    $requete->execute([$hachage, $idCompte]);
}

function listerComptes(PDO $pdo): array
{
    return $pdo->query('
        SELECT a.account_id, a.email, a.display_name, a.role, a.student_id, s.first_name, s.last_name
        FROM account AS a
        LEFT JOIN student AS s ON s.student_id = a.student_id
        ORDER BY a.role, a.display_name
    ')->fetchAll();
}

// Les élèves qui n'ont pas encore de compte
function elevesSansCompte(PDO $pdo): array
{
    return $pdo->query('
        SELECT s.student_id, s.first_name, s.last_name
        FROM student AS s
        LEFT JOIN account AS a ON a.student_id = s.student_id
        WHERE a.account_id IS NULL
        ORDER BY s.last_name, s.first_name
    ')->fetchAll();
}

function emailCompteExiste(PDO $pdo, string $email): bool
{
    $requete = $pdo->prepare('SELECT COUNT(*) FROM account WHERE email = ?');
    $requete->execute([$email]);
    return (int) $requete->fetchColumn() > 0;
}

function creerCompte(PDO $pdo, string $email, string $hachage, string $nom, string $role, ?int $idEleve): int
{
    $requete = $pdo->prepare('
        INSERT INTO account (email, password, display_name, role, student_id)
        VALUES (?, ?, ?, ?, ?)
    ');
    $requete->execute([$email, $hachage, $nom, $role, $idEleve]);
    return (int) $pdo->lastInsertId();
}
```
