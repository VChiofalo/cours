# Partie III : Corrections des exercices

Toutes les corrections ont été testées avec PHP 8.3, avec un serveur local et des requêtes `GET` et `POST`, y compris les données piégées de l'exercice B.6. Aucune ne produit d'avertissement PHP.

Dans la partie A, les valeurs reçues sont réaffichées **sans** `htmlspecialchars()` : c'est volontaire, `e()` n'est introduite qu'en III.B. La faille est mise en évidence dans l'exercice B.1, et toutes les corrections suivantes l'utilisent.

---

## Partie A : `GET`, `POST` et paramètres d'URL

### Exercice A.1 : Des liens avec paramètres

`A/bonjour.php` :

```php
<?php
$prenom = $_GET['prenom'] ?? 'inconnu';
$ville = $_GET['ville'] ?? '';
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Bonjour</title>
</head>
<body>
    <?php if ($ville !== ''): ?>
        <p>Bonjour <?= $prenom ?>, de <?= $ville ?> !</p>
    <?php else: ?>
        <p>Bonjour <?= $prenom ?> !</p>
    <?php endif; ?>
</body>
</html>
```

`A/liens.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Liens</title>
</head>
<body>
    <ul>
        <li><a href="bonjour.php?prenom=Alice&amp;ville=Lyon">Alice, de Lyon</a></li>
        <li><a href="bonjour.php?prenom=Noah">Noah, sans ville</a></li>
        <li><a href="bonjour.php?prenom=Ibrahima&amp;ville=<?= urlencode('Saint-Étienne') ?>">Ibrahima, de Saint-Étienne</a></li>
        <li><a href="bonjour.php?<?= http_build_query(['prenom' => 'Claire', 'ville' => 'Paris & sa banlieue']) ?>">Claire, de Paris &amp; sa banlieue</a></li>
    </ul>
</body>
</html>
```

Points à surveiller :

- sans `urlencode()`, le lien vers Saint-Étienne fonctionne souvent quand même : les navigateurs récents encodent eux-mêmes les accents. En revanche, le `&` de « Paris & sa banlieue » est pris pour un séparateur de paramètres : `bonjour.php` reçoit `ville=Paris ` (avec un espace final), et le reste devient un paramètre parasite. C'est ce lien qui montre l'utilité de l'encodage ;
- `http_build_query()` encode toutes les valeurs d'un coup. `urlencode()` sur chaque valeur est aussi correct ;
- dans un attribut `href` écrit à la main, le `&` entre deux paramètres s'écrit `&amp;` en HTML strict. Les navigateurs acceptent aussi `&` seul.

### Exercice A.2 : Choisir une ville

`A/ville.php` :

```php
<?php
$villes = ['Paris', 'Lyon', 'Toulouse', 'Rennes'];
$villeChoisie = $_GET['ville'] ?? '';
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Choisir une ville</title>
</head>
<body>
    <form method="get">
        <label for="ville">Ville</label>
        <select id="ville" name="ville">
            <?php foreach ($villes as $ville): ?>
                <option value="<?= $ville ?>" <?= $ville === $villeChoisie ? 'selected' : '' ?>><?= $ville ?></option>
            <?php endforeach; ?>
        </select>
        <button type="submit">Valider</button>
    </form>

    <?php if ($villeChoisie !== ''): ?>
        <p>Vous avez choisi : <?= $villeChoisie ?></p>
    <?php endif; ?>

    <pre><?php var_dump($_GET); ?></pre>
</body>
</html>
```

Après l'envoi, l'adresse devient `ville.php?ville=Lyon`, et `var_dump($_GET)` affiche `array(1) { ["ville"]=> string(4) "Lyon" }`.

Pour la sélection, une condition dans la balise `<option>` ajoute l'attribut `selected` à la ville choisie. C'est la technique à réutiliser dans toutes les listes déroulantes qui doivent garder leur valeur.

### Exercice A.3 : Recherche d'élèves

`A/recherche.php` :

```php
<?php
require_once __DIR__ . '/../commun/donnees.php';

$q = trim($_GET['q'] ?? '');
$villeChoisie = $_GET['ville'] ?? '';

// Liste des villes, sans doublon, pour la liste déroulante
$villes = [];
foreach ($eleves as $eleve) {
    if (!in_array($eleve['city'], $villes, true)) {
        $villes[] = $eleve['city'];
    }
}
sort($villes);

// Filtrage
$resultats = [];
foreach ($eleves as $eleve) {
    if ($q !== '') {
        $recherche = mb_strtolower($q);
        $trouveDansPrenom = str_contains(mb_strtolower($eleve['first_name']), $recherche);
        $trouveDansNom = str_contains(mb_strtolower($eleve['last_name']), $recherche);
        if (!$trouveDansPrenom && !$trouveDansNom) {
            continue;
        }
    }
    if ($villeChoisie !== '' && $eleve['city'] !== $villeChoisie) {
        continue;
    }
    $resultats[] = $eleve;
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Recherche d'élèves</title>
</head>
<body>
    <h1>Recherche d'élèves</h1>

    <form method="get">
        <label for="q">Nom ou prénom</label>
        <input type="text" id="q" name="q" value="<?= $q ?>">

        <label for="ville">Ville</label>
        <select id="ville" name="ville">
            <option value="">Toutes les villes</option>
            <?php foreach ($villes as $ville): ?>
                <option value="<?= $ville ?>" <?= $ville === $villeChoisie ? 'selected' : '' ?>><?= $ville ?></option>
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
                <th>Prénom</th>
                <th>Nom</th>
                <th>Ville</th>
            </tr>
            <?php foreach ($resultats as $eleve): ?>
                <tr>
                    <td><?= $eleve['first_name'] ?></td>
                    <td><?= $eleve['last_name'] ?></td>
                    <td><?= $eleve['city'] ?></td>
                </tr>
            <?php endforeach; ?>
        </table>
    <?php endif; ?>
</body>
</html>
```

Résultats : `LEM` trouve Claire et Paul Lemoine ; `lem` avec Paris ne trouve personne ; Paris seule trouve 4 élèves ; aucun critère affiche les 10 élèves.

La liste des villes est calculée à partir des données plutôt qu'écrite à la main : une nouvelle ville apparaîtra d'elle-même. Les `continue` excluent un élève dès qu'un critère n'est pas respecté ; une seule condition combinée avec `&&` et `||` est aussi correcte, mais plus difficile à relire.

`mb_strtolower()` sur les deux côtés de la comparaison rend la recherche insensible à la casse, y compris pour les lettres accentuées.

### Exercice A.4 : La fiche d'un élève

`A/eleves.php` :

```php
<?php
require_once __DIR__ . '/../commun/donnees.php';
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Élèves</title>
</head>
<body>
    <h1>Élèves</h1>
    <ul>
        <?php foreach ($eleves as $eleve): ?>
            <li>
                <a href="eleve.php?id=<?= $eleve['student_id'] ?>">
                    <?= $eleve['first_name'] ?> <?= $eleve['last_name'] ?>
                </a>
            </li>
        <?php endforeach; ?>
    </ul>
</body>
</html>
```

`A/eleve.php` :

```php
<?php
require_once __DIR__ . '/../commun/donnees.php';

$id = (int) ($_GET['id'] ?? 0);

$eleveTrouve = null;
foreach ($eleves as $eleve) {
    if ($eleve['student_id'] === $id) {
        $eleveTrouve = $eleve;
        break;
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Fiche élève</title>
</head>
<body>
    <?php if ($eleveTrouve === null): ?>
        <p>Élève introuvable.</p>
    <?php else: ?>
        <h1><?= $eleveTrouve['first_name'] ?> <?= $eleveTrouve['last_name'] ?></h1>
        <ul>
            <li>Date de naissance : <?= $eleveTrouve['birth_date'] ?></li>
            <li>Ville : <?= $eleveTrouve['city'] ?></li>
            <li>Email : <?= $eleveTrouve['email'] ?? 'non renseigné' ?></li>
            <li>Téléphone : <?= $eleveTrouve['phone_number'] ?></li>
            <li>Moyenne : <?= $eleveTrouve['average_grade'] ?? 'aucune note' ?></li>
        </ul>
        <p>
            <a href="recherche.php?ville=<?= urlencode($eleveTrouve['city']) ?>">
                Voir les élèves de <?= $eleveTrouve['city'] ?>
            </a>
        </p>
    <?php endif; ?>
    <p><a href="eleves.php">Retour à la liste des élèves</a></p>
</body>
</html>
```

`(int) ($_GET['id'] ?? 0)` suffit ici : un identifiant absent ou non numérique donne `0`, qui ne correspond à aucun élève. La partie III.C remplace cette conversion par `filter_var()`, plus stricte, et ajoute le code 404.

Le lien vers la recherche utilise `urlencode()` : sans lui, une ville comme Saint-Étienne poserait problème.

### Exercice A.5 : Inscription à un département

`A/inscription.php` :

```php
<?php
require_once __DIR__ . '/../commun/donnees.php';

function nomEleve(array $eleves, int $id): ?string
{
    foreach ($eleves as $eleve) {
        if ($eleve['student_id'] === $id) {
            return $eleve['first_name'] . ' ' . $eleve['last_name'];
        }
    }
    return null;
}

function nomDepartement(array $departements, int $id): ?string
{
    foreach ($departements as $departement) {
        if ($departement['department_id'] === $id) {
            return $departement['department_name'];
        }
    }
    return null;
}

function nomMatiere(array $matieres, int $id): ?string
{
    foreach ($matieres as $matiere) {
        if ($matiere['subject_id'] === $id) {
            return $matiere['subject_name'];
        }
    }
    return null;
}

$envoye = $_SERVER['REQUEST_METHOD'] === 'POST';

if ($envoye) {
    $eleve = nomEleve($eleves, (int) ($_POST['student_id'] ?? 0));
    $departement = nomDepartement($departements, (int) ($_POST['department_id'] ?? 0));

    $nomsMatieres = [];
    foreach ($_POST['matieres'] ?? [] as $idMatiere) {
        $nom = nomMatiere($matieres, (int) $idMatiere);
        if ($nom !== null) {
            $nomsMatieres[] = $nom;
        }
    }

    $reglement = isset($_POST['reglement']);
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Inscription à un département</title>
</head>
<body>
    <h1>Inscription à un département</h1>

    <form method="post">
        <p>
            <label for="student_id">Élève</label>
            <select id="student_id" name="student_id">
                <?php foreach ($eleves as $e): ?>
                    <option value="<?= $e['student_id'] ?>"><?= $e['first_name'] ?> <?= $e['last_name'] ?></option>
                <?php endforeach; ?>
            </select>
        </p>

        <fieldset>
            <legend>Département</legend>
            <?php foreach ($departements as $d): ?>
                <input type="radio" id="dep<?= $d['department_id'] ?>" name="department_id" value="<?= $d['department_id'] ?>">
                <label for="dep<?= $d['department_id'] ?>"><?= $d['department_name'] ?></label><br>
            <?php endforeach; ?>
        </fieldset>

        <fieldset>
            <legend>Matières</legend>
            <?php foreach ($matieres as $m): ?>
                <input type="checkbox" id="mat<?= $m['subject_id'] ?>" name="matieres[]" value="<?= $m['subject_id'] ?>">
                <label for="mat<?= $m['subject_id'] ?>"><?= $m['subject_name'] ?></label><br>
            <?php endforeach; ?>
        </fieldset>

        <p>
            <input type="checkbox" id="reglement" name="reglement" value="1">
            <label for="reglement">J'accepte le règlement intérieur</label>
        </p>

        <button type="submit">S'inscrire</button>
    </form>

    <?php if ($envoye): ?>
        <h2>Récapitulatif</h2>
        <ul>
            <li>Élève : <?= $eleve ?? 'inconnu' ?></li>
            <li>Département : <?= $departement ?? 'aucun' ?></li>
            <li>Matières choisies : <?= count($nomsMatieres) > 0 ? implode(', ', $nomsMatieres) : 'aucune' ?></li>
            <li>Règlement accepté : <?= $reglement ? 'oui' : 'non' ?></li>
        </ul>
    <?php endif; ?>
</body>
</html>
```

Les trois fonctions de recherche se ressemblent beaucoup : c'est normal à ce stade. En partie IV, chacune sera remplacée par une requête SQL avec `WHERE`.

Points à surveiller :

- `$_POST['matieres'] ?? []` : sans case cochée, la clé n'existe pas ;
- `isset($_POST['reglement'])` : une case non cochée n'est pas envoyée du tout ;
- les identifiants reçus sont convertis avec `(int)` avant d'être comparés avec `===` aux identifiants des données, qui sont des entiers ;
- dans les boucles du formulaire, les variables s'appellent `$e`, `$d`, `$m` pour ne pas écraser les variables `$eleve` et `$departement` du récapitulatif.

### Exercice A.6 : Calculer une moyenne

`A/calcul-moyenne.php` :

```php
<?php
$saisies = $_POST['notes'] ?? ['', '', '', '', ''];

$notes = [];
foreach ($saisies as $saisie) {
    $saisie = trim($saisie);
    if ($saisie !== '') {
        $notes[] = (float) str_replace(',', '.', $saisie);
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Calcul de moyenne</title>
</head>
<body>
    <h1>Calcul de moyenne</h1>

    <form method="post">
        <?php for ($i = 0; $i < 5; $i++): ?>
            <label for="note<?= $i ?>">Note <?= $i + 1 ?></label>
            <input type="text" id="note<?= $i ?>" name="notes[]" value="<?= $saisies[$i] ?? '' ?>"><br>
        <?php endfor; ?>
        <button type="submit">Calculer</button>
    </form>

    <?php if (count($notes) > 0): ?>
        <p>Notes prises en compte : <?= implode(' · ', $notes) ?></p>
        <p>Moyenne : <?= round(array_sum($notes) / count($notes), 2) ?></p>
    <?php elseif ($_SERVER['REQUEST_METHOD'] === 'POST'): ?>
        <p>Aucune note saisie.</p>
    <?php endif; ?>
</body>
</html>
```

Avec `14,5`, `16` et trois champs vides : notes `14.5 · 16`, moyenne `15.25`.

La valeur par défaut `['', '', '', '', '']` permet d'utiliser `$saisies[$i]` dès le premier affichage. Une saisie comme `abc` est convertie en `0` par `(float)` et comptée dans la moyenne : la validation de ce type de valeur est l'objet de la partie B.

---

## Partie B : Valider les données, sécuriser l'affichage, rediriger

`commun/fonctions.php` :

```php
<?php
function e(?string $texte): string
{
    return htmlspecialchars($texte ?? '');
}

// Ajoutée pour l'exercice B.5 (reprise de la partie II)
function calculerAge(string $dateNaissance): int
{
    $age = (int) date('Y') - (int) substr($dateNaissance, 0, 4);
    if (date('m-d') < substr($dateNaissance, 5, 5)) {
        $age--;
    }
    return $age;
}

// Ajoutée pour les exercices B.4 et B.5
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
```

Le fichier contient `e()` dès l'exercice B.1, puis `dateValide()` (B.4) et `calculerAge()` (B.5).


### Exercice B.1 : Une faille XSS

`B/message.php (version corrigée)` :

```php
<?php
require_once __DIR__ . '/../commun/fonctions.php';

$pseudo = $_GET['pseudo'] ?? '';
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Message</title>
</head>
<body>
    <form method="get">
        <label for="pseudo">Pseudo</label>
        <input type="text" id="pseudo" name="pseudo" value="<?= e($pseudo) ?>">
        <button type="submit">Envoyer</button>
    </form>

    <?php if ($pseudo !== ''): ?>
        <p>Bienvenue, <?= e($pseudo) ?></p>
    <?php endif; ?>
</body>
</html>
```

Observations avec la version **sans** `e()` (`value="<?= $pseudo ?>"` et `Bienvenue, <?= $pseudo ?>`) :

| Pseudo | Résultat |
|---|---|
| `<b>Alice</b>` | `Alice` s'affiche en gras |
| `<h1 style="color:red">Alice</h1>` | Un grand titre rouge apparaît dans la page |
| `<script>alert('Piégé !')</script>` | Une boîte d'alerte s'ouvre : le script est exécuté |
| `Alice" style="background:red` | Le champ du formulaire devient rouge : le `"` a fermé l'attribut `value`, et la suite est devenue un nouvel attribut de la balise `<input>` |
| `N'Diaye` | Affiché correctement : l'apostrophe ne pose pas de problème dans un attribut délimité par `"` |

Avec `e()`, chaque pseudo s'affiche exactement comme il a été saisi. Le code source montre les entités `&lt;`, `&gt;`, `&quot;`, `&#039;`.

L'exemple du `style` est le plus parlant pour montrer que le danger ne se limite pas à `<script>` : on peut ajouter n'importe quel attribut, y compris un `onfocus="…"` qui exécute du JavaScript.

### Exercice B.2 : Une redirection

`B/ancienne-page.php` :

```php
<?php
header('Location: nouvelle-page.php');
exit;
```

`B/nouvelle-page.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Nouvelle page</title>
</head>
<body>
    <p>Vous avez été redirigé.</p>
</body>
</html>
```

1. L'adresse affichée devient `nouvelle-page.php`. Dans l'onglet **Réseau**, `ancienne-page.php` a le code `302`, et `nouvelle-page.php` le code `200`.
2. Avec du HTML avant le `header()` et `output_buffering` à `Off`, la page affiche `Redirection en cours…` suivi de `Warning: Cannot modify header information - headers already sent by (output started at …ancienne-page.php:1)`, et la redirection n'a pas lieu. Avec `output_buffering = 4096` (la valeur du `php.ini` de développement fourni avec PHP), la redirection fonctionne malgré tout, car le HTML n'a pas encore été envoyé. C'est ce qui rend l'erreur si déroutante quand le site est mis en ligne.
3. Sans `exit`, une ligne est ajoutée à `trace.txt` à chaque chargement : le code après `header()` est exécuté, alors que le visiteur ne voit rien. Avec `exit`, le fichier n'est plus créé. Sur une page qui supprime ou enregistre des données, l'oubli de `exit` peut avoir de vraies conséquences, par exemple dans une page protégée qui redirige les visiteurs non connectés (partie V) : sans `exit`, la suite de la page est exécutée pour eux.

### Exercice B.3 : Formulaire de contact

`B/contact.php` :

```php
<?php
require_once __DIR__ . '/../commun/fonctions.php';

$sujets = [
    'information' => 'Demande d\'information',
    'inscription' => 'Inscription',
    'reclamation' => 'Réclamation',
];

$erreurs = [];
$nom = '';
$email = '';
$sujet = '';
$message = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $nom = trim($_POST['nom'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $sujet = $_POST['sujet'] ?? '';
    $message = trim($_POST['message'] ?? '');

    if ($nom === '') {
        $erreurs['nom'] = 'Le nom est obligatoire.';
    } elseif (mb_strlen($nom) < 2 || mb_strlen($nom) > 50) {
        $erreurs['nom'] = 'Le nom doit contenir entre 2 et 50 caractères.';
    }

    if ($email === '') {
        $erreurs['email'] = "L'adresse email est obligatoire.";
    } elseif (filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
        $erreurs['email'] = "L'adresse email n'est pas valide.";
    }

    if (!array_key_exists($sujet, $sujets)) {
        $erreurs['sujet'] = 'Choisissez un sujet dans la liste.';
    }

    if ($message === '') {
        $erreurs['message'] = 'Le message est obligatoire.';
    } elseif (mb_strlen($message) < 10 || mb_strlen($message) > 1000) {
        $erreurs['message'] = 'Le message doit contenir entre 10 et 1000 caractères.';
    }

    if (count($erreurs) === 0) {
        header('Location: merci.php?' . http_build_query(['nom' => $nom]));
        exit;
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Contact</title>
    <style>
        .erreur { color: #c62828; margin-top: 0.2rem; }
    </style>
</head>
<body>
    <h1>Nous contacter</h1>

    <form method="post" novalidate>
        <div>
            <label for="nom">Nom</label><br>
            <input type="text" id="nom" name="nom" value="<?= e($nom) ?>" required>
            <?php if (isset($erreurs['nom'])): ?>
                <p class="erreur"><?= $erreurs['nom'] ?></p>
            <?php endif; ?>
        </div>

        <div>
            <label for="email">Email</label><br>
            <input type="email" id="email" name="email" value="<?= e($email) ?>" required>
            <?php if (isset($erreurs['email'])): ?>
                <p class="erreur"><?= $erreurs['email'] ?></p>
            <?php endif; ?>
        </div>

        <div>
            <label for="sujet">Sujet</label><br>
            <select id="sujet" name="sujet">
                <option value="">Choisissez…</option>
                <?php foreach ($sujets as $valeur => $libelle): ?>
                    <option value="<?= $valeur ?>" <?= $valeur === $sujet ? 'selected' : '' ?>><?= $libelle ?></option>
                <?php endforeach; ?>
            </select>
            <?php if (isset($erreurs['sujet'])): ?>
                <p class="erreur"><?= $erreurs['sujet'] ?></p>
            <?php endif; ?>
        </div>

        <div>
            <label for="message">Message</label><br>
            <textarea id="message" name="message" rows="6" cols="50"><?= e($message) ?></textarea>
            <?php if (isset($erreurs['message'])): ?>
                <p class="erreur"><?= $erreurs['message'] ?></p>
            <?php endif; ?>
        </div>

        <button type="submit">Envoyer</button>
    </form>
</body>
</html>
```

`B/merci.php` :

```php
<?php
require_once __DIR__ . '/../commun/fonctions.php';

$nom = $_GET['nom'] ?? '';
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Merci</title>
</head>
<body>
    <p>Merci <?= e($nom) ?>, votre message a bien été envoyé.</p>
    <p><a href="contact.php">Envoyer un autre message</a></p>
</body>
</html>
```

Points à surveiller :

- les messages d'erreur sont écrits par le développeur : ils n'ont pas besoin de `e()`. Les valeurs saisies, si ;
- la liste des sujets est un tableau associatif `valeur => libellé` : `array_key_exists()` vérifie que la valeur reçue en fait partie, et la même liste sert à construire le `<select>` ;
- le nom transmis à `merci.php` passe par `http_build_query()` (il peut contenir des espaces ou une apostrophe), puis par `e()` à l'affichage : il vient de l'adresse, donc du visiteur ;
- après la redirection, un `F5` sur `merci.php` recharge seulement cette page.

### Exercice B.4 : Ajouter une note

`B/ajouter-note.php` :

```php
<?php
require_once __DIR__ . '/../commun/donnees.php';
require_once __DIR__ . '/../commun/fonctions.php';

$erreurs = [];
$valeurs = ['student_id' => '', 'subject_id' => '', 'grade' => '', 'note_date' => ''];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // 1 et 2. Récupérer et nettoyer
    foreach ($valeurs as $champ => $vide) {
        $valeurs[$champ] = trim($_POST[$champ] ?? '');
    }

    // 3. Vérifier
    // Élève : un entier, et un élève qui existe
    $studentId = filter_var($valeurs['student_id'], FILTER_VALIDATE_INT);
    $idsEleves = array_column($eleves, 'student_id');
    if ($studentId === false || !in_array($studentId, $idsEleves, true)) {
        $erreurs['student_id'] = 'Choisissez un élève dans la liste.';
    }

    // Matière : même principe
    $subjectId = filter_var($valeurs['subject_id'], FILTER_VALIDATE_INT);
    $idsMatieres = array_column($matieres, 'subject_id');
    if ($subjectId === false || !in_array($subjectId, $idsMatieres, true)) {
        $erreurs['subject_id'] = 'Choisissez une matière dans la liste.';
    }

    // Note : virgule acceptée, entre 0 et 20
    $grade = filter_var(str_replace(',', '.', $valeurs['grade']), FILTER_VALIDATE_FLOAT, [
        'options' => ['min_range' => 0, 'max_range' => 20],
    ]);
    if ($grade === false) {
        $erreurs['grade'] = 'La note doit être un nombre entre 0 et 20.';
    }

    // Date : valide et pas dans le futur
    if (!dateValide($valeurs['note_date'])) {
        $erreurs['note_date'] = 'La date n\'est pas valide.';
    } elseif ($valeurs['note_date'] > date('Y-m-d')) {
        $erreurs['note_date'] = 'La date ne peut pas être dans le futur.';
    }

    // 4. Traiter
    if (count($erreurs) === 0) {
        // Enregistrement en base de données : partie IV
        header('Location: ajouter-note.php?succes=1');
        exit;
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Ajouter une note</title>
    <style>
        .erreur { color: #c62828; }
        .succes { color: #2e7d32; font-weight: bold; }
    </style>
</head>
<body>
    <h1>Ajouter une note</h1>

    <?php if (isset($_GET['succes'])): ?>
        <p class="succes">La note a bien été enregistrée.</p>
    <?php endif; ?>

    <form method="post" novalidate>
        <p>
            <label for="student_id">Élève</label>
            <select id="student_id" name="student_id">
                <option value="">Choisissez…</option>
                <?php foreach ($eleves as $eleve): ?>
                    <option value="<?= $eleve['student_id'] ?>" <?= (string) $eleve['student_id'] === $valeurs['student_id'] ? 'selected' : '' ?>>
                        <?= e($eleve['first_name'] . ' ' . $eleve['last_name']) ?>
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
</body>
</html>
```

Points à surveiller :

- un tableau `$valeurs` regroupe les champs : il évite de déclarer quatre variables et permet de tout récupérer avec une boucle. Quatre variables séparées sont aussi correctes ;
- l'existence de l'élève et de la matière est vérifiée avec `array_column()` et `in_array(…, true)`. `filter_var()` a déjà converti l'identifiant en entier, ce qui permet la comparaison stricte. En partie IV, cette vérification deviendra une requête `SELECT` ;
- pour garder l'élève sélectionné, on compare `(string) $eleve['student_id']` avec la valeur reçue, qui est une chaîne ;
- l'attribut `max` du champ date est un confort pour le visiteur ; la vérification qui compte est celle de PHP.

### Exercice B.5 : Création de compte

`B/creer-compte.php` :

```php
<?php
require_once __DIR__ . '/../commun/donnees.php';
require_once __DIR__ . '/../commun/fonctions.php';

$erreurs = [];
$email = '';
$birthDate = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = trim($_POST['email'] ?? '');
    $motDePasse = $_POST['mot_de_passe'] ?? '';
    $confirmation = $_POST['confirmation'] ?? '';
    $birthDate = trim($_POST['birth_date'] ?? '');

    // Email
    if (filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
        $erreurs['email'] = "L'adresse email n'est pas valide.";
    } else {
        foreach ($eleves as $eleve) {
            if ($eleve['email'] !== null && mb_strtolower($eleve['email']) === mb_strtolower($email)) {
                $erreurs['email'] = 'Cette adresse est déjà utilisée.';
                break;
            }
        }
    }

    // Mot de passe
    if (mb_strlen($motDePasse) < 8
        || preg_match('/[A-Z]/', $motDePasse) !== 1
        || preg_match('/[a-z]/', $motDePasse) !== 1
        || preg_match('/[0-9]/', $motDePasse) !== 1
    ) {
        $erreurs['mot_de_passe'] = 'Le mot de passe doit contenir au moins 8 caractères, dont une majuscule, une minuscule et un chiffre.';
    }

    if ($confirmation !== $motDePasse) {
        $erreurs['confirmation'] = 'La confirmation ne correspond pas au mot de passe.';
    }

    // Date de naissance et âge
    if (!dateValide($birthDate)) {
        $erreurs['birth_date'] = 'La date de naissance n\'est pas valide.';
    } elseif (calculerAge($birthDate) < 15) {
        $erreurs['birth_date'] = 'Vous devez avoir au moins 15 ans.';
    }

    if (count($erreurs) === 0) {
        header('Location: compte-cree.php');
        exit;
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Créer un compte</title>
    <style>
        .erreur { color: #c62828; }
    </style>
</head>
<body>
    <h1>Créer un compte</h1>

    <form method="post" novalidate>
        <p>
            <label for="email">Email</label>
            <input type="email" id="email" name="email" value="<?= e($email) ?>">
            <?php if (isset($erreurs['email'])): ?>
                <span class="erreur"><?= $erreurs['email'] ?></span>
            <?php endif; ?>
        </p>
        <p>
            <label for="mot_de_passe">Mot de passe</label>
            <input type="password" id="mot_de_passe" name="mot_de_passe">
            <?php if (isset($erreurs['mot_de_passe'])): ?>
                <span class="erreur"><?= $erreurs['mot_de_passe'] ?></span>
            <?php endif; ?>
        </p>
        <p>
            <label for="confirmation">Confirmation</label>
            <input type="password" id="confirmation" name="confirmation">
            <?php if (isset($erreurs['confirmation'])): ?>
                <span class="erreur"><?= $erreurs['confirmation'] ?></span>
            <?php endif; ?>
        </p>
        <p>
            <label for="birth_date">Date de naissance</label>
            <input type="date" id="birth_date" name="birth_date" value="<?= e($birthDate) ?>">
            <?php if (isset($erreurs['birth_date'])): ?>
                <span class="erreur"><?= $erreurs['birth_date'] ?></span>
            <?php endif; ?>
        </p>
        <button type="submit">Créer mon compte</button>
    </form>
</body>
</html>
```

Points à surveiller :

- le mot de passe n'est **pas** passé par `trim()` : un espace peut faire partie d'un mot de passe ;
- les champs mot de passe n'ont pas d'attribut `value` : ils sont toujours vides après une erreur ;
- la comparaison des emails se fait en minuscules : `Claire.Lemoine@mail.com` est détecté comme déjà utilisé ;
- `preg_match()` renvoie `1` ou `0` (et `false` en cas d'erreur de motif) : la comparaison `!== 1` couvre les deux cas ;
- avec l'âge exact, une personne qui aura 15 ans demain est encore refusée aujourd'hui.

Le mot de passe n'est enregistré nulle part : son hachage avec `password_hash()` sera vu en partie V.

### Exercice B.6 : Résister aux données piégées

La correction de l'exercice B.4 passe tous les tests :

| Test | Résultat |
|---|---|
| Note `abc`, `-3`, `20,5`, vide | `La note doit être un nombre entre 0 et 20.` |
| Note `14,5` | Acceptée : redirection vers `?succes=1` |
| Élève `999` | `Choisissez un élève dans la liste.` |
| Matière `abc` | `Choisissez une matière dans la liste.` |
| Date `2026-02-30` | `La date n'est pas valide.` |
| Date du lendemain | `La date ne peut pas être dans le futur.` |
| Date `<b>hier</b>` | `La date n'est pas valide.`, et le champ contient `value="&lt;b&gt;hier&lt;/b&gt;"` |
| Formulaire envoyé vide | Les quatre erreurs à la fois, sans avertissement PHP |

Les erreurs les plus fréquentes chez les élèves, révélées par ces tests :

- élève `999` accepté : seule la forme (un entier) a été vérifiée, pas l'existence ;
- note `abc` acceptée à `0` : conversion `(float)` sans vérification ;
- `Warning: Undefined array key` sur un formulaire vide : oubli de `?? ''` ;
- `Deprecated: htmlspecialchars(): Passing null…` : une valeur `null` passée directement à `htmlspecialchars()` au lieu de `e()`.

Un test supplémentaire à proposer aux plus rapides : la date `2026-11-10abc`. Une vérification qui ne compare pas la date reconstruite avec la saisie (`sprintf()` dans `dateValide()`) l'accepte, car `(int) '10abc'` vaut `10`.

---

## Partie C : Organiser un site en plusieurs pages

La correction présente l'état final du site, après l'exercice C.6. Arborescence :

```
site/
├── index.php
├── eleves.php
├── eleve.php
├── matieres.php
├── matiere.php
├── recherche.php
├── admin/
│   └── ajouter-note.php
├── includes/
│   ├── config.php
│   ├── fonctions.php
│   ├── donnees.php      (copie de commun/donnees.php)
│   ├── header.php
│   └── footer.php
└── css/
    └── style.css
```

### Exercice C.1 : Le squelette du site

`includes/config.php` :

```php
<?php
const NOM_SITE = 'École Scholar';

// Adresse de la racine du site, depuis http://localhost
const BASE_URL = '/php-cours/3-formulaires/C/site/';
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

function trouverEleve(array $eleves, int $id): ?array
{
    foreach ($eleves as $eleve) {
        if ($eleve['student_id'] === $id) {
            return $eleve;
        }
    }
    return null;
}

function trouverMatiere(array $matieres, int $id): ?array
{
    foreach ($matieres as $matiere) {
        if ($matiere['subject_id'] === $id) {
            return $matiere;
        }
    }
    return null;
}

function trouverDepartement(array $departements, int $id): ?array
{
    foreach ($departements as $departement) {
        if ($departement['department_id'] === $id) {
            return $departement;
        }
    }
    return null;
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

`fonctions.php` contient aussi les fonctions des exercices suivants : `trouverMatiere()`, `trouverDepartement()`, `dateValide()` et `pageIntrouvable()`.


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
        </nav>
    </header>
    <main>
```

`includes/footer.php` :

```php
    </main>
    <footer>© <?= date('Y') ?> · <?= NOM_SITE ?></footer>
</body>
</html>
```

`css/style.css` :

```css
body {
    font-family: system-ui, sans-serif;
    margin: 0;
    color: #263238;
    background: #fafafa;
}

header {
    display: flex;
    align-items: center;
    gap: 2rem;
    padding: 0.8rem 2rem;
    background: #4527a0;
}

.logo {
    color: #fff;
    font-weight: bold;
    text-decoration: none;
}

nav {
    display: flex;
    gap: 1.2rem;
}

nav a {
    color: #d1c4e9;
    text-decoration: none;
    padding: 0.3rem 0;
}

nav a:hover,
nav a.actif {
    color: #fff;
    border-bottom: 2px solid #fff;
}

main {
    max-width: 900px;
    margin: 0 auto;
    padding: 1rem 2rem;
}

table {
    border-collapse: collapse;
    width: 100%;
    background: #fff;
}

th, td {
    border: 1px solid #cfd8dc;
    padding: 0.5rem 0.8rem;
    text-align: left;
}

th {
    background: #ede7f6;
}

.erreur {
    color: #c62828;
}

.succes {
    color: #2e7d32;
    font-weight: bold;
}

.pagination {
    display: flex;
    gap: 0.6rem;
    margin-top: 1rem;
}

footer {
    text-align: center;
    padding: 1rem;
    color: #607d8b;
    font-size: 0.85rem;
}
```

`index.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/donnees.php';

$titre = 'Accueil';
$pageActive = 'accueil';
require __DIR__ . '/includes/header.php';
?>

<h1>Bienvenue à l'<?= NOM_SITE ?></h1>
<ul>
    <li><?= count($eleves) ?> élèves</li>
    <li><?= count($departements) ?> départements</li>
    <li><?= count($matieres) ?> matières</li>
</ul>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

`matieres.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/donnees.php';

// Regroupement : pour chaque département, la liste de ses matières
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

Pour `matieres.php`, le tableau `$matieresParDepartement` est d'abord rempli avec un tableau vide pour **chaque** département : sans cette étape, Physique n'aurait pas de clé, et la lecture `$matieresParDepartement[5]` provoquerait un avertissement. Autre solution acceptable : une boucle sur les matières à l'intérieur de la boucle sur les départements, avec un test sur `department_id`.

Pour `eleves.php` et `eleve.php` dans leur version de l'exercice C.1, voir les versions finales ci-dessous, sans la pagination et le tri.

### Exercice C.2 : Une page d'administration

`admin/ajouter-note.php` :

```php
<?php
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/fonctions.php';
require_once __DIR__ . '/../includes/donnees.php';

$erreurs = [];
$valeurs = ['student_id' => '', 'subject_id' => '', 'grade' => '', 'note_date' => ''];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // 1 et 2. Récupérer et nettoyer
    foreach ($valeurs as $champ => $vide) {
        $valeurs[$champ] = trim($_POST[$champ] ?? '');
    }

    // 3. Vérifier
    // Élève : un entier, et un élève qui existe
    $studentId = filter_var($valeurs['student_id'], FILTER_VALIDATE_INT);
    $idsEleves = array_column($eleves, 'student_id');
    if ($studentId === false || !in_array($studentId, $idsEleves, true)) {
        $erreurs['student_id'] = 'Choisissez un élève dans la liste.';
    }

    // Matière : même principe
    $subjectId = filter_var($valeurs['subject_id'], FILTER_VALIDATE_INT);
    $idsMatieres = array_column($matieres, 'subject_id');
    if ($subjectId === false || !in_array($subjectId, $idsMatieres, true)) {
        $erreurs['subject_id'] = 'Choisissez une matière dans la liste.';
    }

    // Note : virgule acceptée, entre 0 et 20
    $grade = filter_var(str_replace(',', '.', $valeurs['grade']), FILTER_VALIDATE_FLOAT, [
        'options' => ['min_range' => 0, 'max_range' => 20],
    ]);
    if ($grade === false) {
        $erreurs['grade'] = 'La note doit être un nombre entre 0 et 20.';
    }

    // Date : valide et pas dans le futur
    if (!dateValide($valeurs['note_date'])) {
        $erreurs['note_date'] = 'La date n\'est pas valide.';
    } elseif ($valeurs['note_date'] > date('Y-m-d')) {
        $erreurs['note_date'] = 'La date ne peut pas être dans le futur.';
    }

    // 4. Traiter
    if (count($erreurs) === 0) {
        // Enregistrement en base de données : partie IV
        rediriger('admin/ajouter-note.php?succes=1');
    }
}

$titre = 'Ajouter une note';
$pageActive = 'ajouter-note';
require __DIR__ . '/../includes/header.php';
?>

<h1>Ajouter une note</h1>

<?php if (isset($_GET['succes'])): ?>
    <p class="succes">La note a bien été enregistrée.</p>
<?php endif; ?>

<form method="post" novalidate>
    <p>
        <label for="student_id">Élève</label>
        <select id="student_id" name="student_id">
            <option value="">Choisissez…</option>
            <?php foreach ($eleves as $eleve): ?>
                <option value="<?= $eleve['student_id'] ?>" <?= (string) $eleve['student_id'] === $valeurs['student_id'] ? 'selected' : '' ?>>
                    <?= e($eleve['first_name'] . ' ' . $eleve['last_name']) ?>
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

Les changements par rapport à l'exercice B.4 :

- les inclusions remontent d'un dossier : `__DIR__ . '/../includes/…'` ;
- la redirection passe par `rediriger('admin/ajouter-note.php?succes=1')`, qui ajoute `BASE_URL` et le `exit` ;
- le HTML de la page est remplacé par l'inclusion du gabarit, avec `$titre` et `$pageActive`.

Si la page s'affiche sans style, ou si les liens du menu mènent à `admin/eleves.php`, c'est qu'un chemin relatif est resté dans `header.php`.

### Exercice C.3 : Recherche et fiche reliées

`recherche.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/donnees.php';

$q = trim($_GET['q'] ?? '');
$villeChoisie = $_GET['ville'] ?? '';

$villes = [];
foreach ($eleves as $eleve) {
    if (!in_array($eleve['city'], $villes, true)) {
        $villes[] = $eleve['city'];
    }
}
sort($villes);

$resultats = [];
foreach ($eleves as $eleve) {
    if ($q !== '') {
        $recherche = mb_strtolower($q);
        $trouveDansPrenom = str_contains(mb_strtolower($eleve['first_name']), $recherche);
        $trouveDansNom = str_contains(mb_strtolower($eleve['last_name']), $recherche);
        if (!$trouveDansPrenom && !$trouveDansNom) {
            continue;
        }
    }
    if ($villeChoisie !== '' && $eleve['city'] !== $villeChoisie) {
        continue;
    }
    $resultats[] = $eleve;
}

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

`eleve.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/donnees.php';

$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
$eleve = $id === false ? null : trouverEleve($eleves, $id);

if ($eleve === null) {
    pageIntrouvable('Cet élève n\'existe pas.');
}

$titre = $eleve['first_name'] . ' ' . $eleve['last_name'];
$pageActive = 'eleves';
require __DIR__ . '/includes/header.php';
?>

<h1><?= e($eleve['first_name']) ?> <?= e($eleve['last_name']) ?></h1>

<ul>
    <li>Date de naissance : <?= e($eleve['birth_date']) ?></li>
    <li>Ville : <?= e($eleve['city']) ?></li>
    <li>Email : <?= e($eleve['email'] ?? 'non renseigné') ?></li>
    <li>Téléphone : <?= e($eleve['phone_number']) ?></li>
    <li>Moyenne : <?= $eleve['average_grade'] ?? 'aucune note' ?></li>
</ul>

<p>
    <a href="<?= BASE_URL ?>recherche.php?ville=<?= urlencode($eleve['city']) ?>">
        Voir les élèves de <?= e($eleve['city']) ?>
    </a>
</p>
<p><a href="<?= BASE_URL ?>eleves.php">Retour à la liste des élèves</a></p>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

`filter_var(…, FILTER_VALIDATE_INT)` renvoie `false` pour un identifiant absent ou non numérique ; dans ce cas, on ne cherche même pas l'élève. Les adresses `eleve.php`, `eleve.php?id=abc` et `eleve.php?id=999` répondent toutes avec le code 404.

Dans la version de l'exercice C.3, sans `pageIntrouvable()`, le bloc 404 est écrit directement dans `eleve.php`, comme dans le support de cours (partie 7.3).

`$titre` reçoit le nom de l'élève sans `e()` : c'est `header.php` qui l'échappe au moment de l'afficher. Le titre de l'onglet affiche bien `Ibrahima N'Diaye`.

### Exercice C.4 : Une page 404 réutilisable

Voir `pageIntrouvable()` dans `includes/fonctions.php`.

Le point délicat : `header.php` utilise `$titre` et `$pageActive`. Quand il est inclus **à l'intérieur d'une fonction**, il ne voit que les variables de cette fonction (portée des variables, II.E). La fonction doit donc les définir elle-même. La variable `$titre` de la page appelante, si elle existe, n'est pas visible.

Le HTML au milieu de la fonction s'écrit en refermant `?>` puis en rouvrant `<?php` : c'est correct, et plus lisible qu'une série de `echo`.

`matiere.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/donnees.php';

$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
$matiere = $id === false ? null : trouverMatiere($matieres, $id);

if ($matiere === null) {
    pageIntrouvable('Cette matière n\'existe pas.');
}

$departement = trouverDepartement($departements, $matiere['department_id']);

$autresMatieres = [];
foreach ($matieres as $m) {
    if ($m['department_id'] === $matiere['department_id'] && $m['subject_id'] !== $matiere['subject_id']) {
        $autresMatieres[] = $m;
    }
}

$titre = $matiere['subject_name'];
$pageActive = 'matieres';
require __DIR__ . '/includes/header.php';
?>

<h1><?= e($matiere['subject_name']) ?></h1>
<p>Département : <?= e($departement['department_name']) ?></p>

<h2>Autres matières du département</h2>
<?php if (count($autresMatieres) === 0): ?>
    <p>Aucune autre matière.</p>
<?php else: ?>
    <ul>
        <?php foreach ($autresMatieres as $m): ?>
            <li><a href="<?= BASE_URL ?>matiere.php?id=<?= $m['subject_id'] ?>"><?= e($m['subject_name']) ?></a></li>
        <?php endforeach; ?>
    </ul>
<?php endif; ?>

<p><a href="<?= BASE_URL ?>matieres.php">Toutes les matières</a></p>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

### Exercices C.5 et C.6 : Pagination et tri

`eleves.php` :

```php
<?php
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/donnees.php';

// Tri (exercice C.6) : seules ces colonnes sont acceptées
$colonnesTriables = [
    'first_name' => 'Prénom',
    'last_name' => 'Nom',
    'city' => 'Ville',
    'average_grade' => 'Moyenne',
];

$tri = $_GET['tri'] ?? 'last_name';
$ordre = $_GET['ordre'] ?? 'asc';
if (!array_key_exists($tri, $colonnesTriables) || !in_array($ordre, ['asc', 'desc'], true)) {
    $tri = 'last_name';
    $ordre = 'asc';
}

usort($eleves, fn($a, $b) => $a[$tri] <=> $b[$tri]);
if ($ordre === 'desc') {
    $eleves = array_reverse($eleves);
}

// Pagination (exercice C.5)
$parPage = 3;
$nombrePages = (int) ceil(count($eleves) / $parPage);

$page = filter_var($_GET['page'] ?? '', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
if ($page === false) {
    $page = 1;
}
if ($page > $nombrePages) {
    pageIntrouvable("La page $page n'existe pas.");
}

$elevesPage = array_slice($eleves, ($page - 1) * $parPage, $parPage);

// Adresse d'une page de la liste, en conservant le tri
function lienPage(int $numero, string $tri, string $ordre): string
{
    return BASE_URL . 'eleves.php?' . http_build_query(['tri' => $tri, 'ordre' => $ordre, 'page' => $numero]);
}

$titre = 'Élèves';
$pageActive = 'eleves';
require __DIR__ . '/includes/header.php';
?>

<h1>Liste des élèves</h1>

<table>
    <tr>
        <?php foreach ($colonnesTriables as $colonne => $libelle): ?>
            <?php
            // Un second clic sur la colonne déjà triée par ordre croissant inverse l'ordre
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
    <?php foreach ($elevesPage as $eleve): ?>
        <tr>
            <td><a href="<?= BASE_URL ?>eleve.php?id=<?= $eleve['student_id'] ?>"><?= e($eleve['first_name']) ?></a></td>
            <td><?= e($eleve['last_name']) ?></td>
            <td><?= e($eleve['city']) ?></td>
            <td><?= $eleve['average_grade'] ?? '—' ?></td>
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

Pagination :

- 10 élèves par pages de 3 donnent 4 pages : `ceil()` arrondit au supérieur, et renvoie un `float`, d'où la conversion `(int)` ;
- l'option `min_range => 1` de `filter_var()` refuse `0` et les nombres négatifs, qui donnent la page 1 ;
- la page `n` commence à l'indice `(n - 1) × 3` : c'est le même calcul que l'`OFFSET` d'une requête SQL paginée (`LIMIT 3 OFFSET 6` pour la page 3).

Tri :

- la liste blanche `$colonnesTriables` est indispensable. Elle prépare une règle importante de la partie IV : un nom de colonne ne peut pas être passé en paramètre d'une requête préparée, et le seul moyen sûr d'accepter un tri choisi par le visiteur est de comparer sa valeur à une liste de colonnes autorisées ;
- avec le tri par moyenne croissante, Sébastien Vidal (`null`) apparaît en premier : `null <=> 9.75` vaut `-1`. En SQL, `ORDER BY average_grade` place aussi les `NULL` en premier dans MySQL ;
- la fonction `lienPage()` est déclarée dans la page, car elle ne sert qu'ici. Elle peut aussi aller dans `fonctions.php`.

Les liens de tri ne contiennent pas de paramètre `page` : ils ramènent donc à la page 1. Les liens de pagination conservent `tri` et `ordre` grâce à `http_build_query()`.
