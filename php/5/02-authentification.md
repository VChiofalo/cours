# Connexion, mots de passe et rôles

## 1. Les comptes

### 1.1. La table `account`

Le script `scholar_php.sql` ajoute à la base `scholar` une table `account`, qui contient les comptes autorisés à se connecter au site. Importez-le dans phpMyAdmin **après** `scholar.sql`.

| Colonne | Contenu |
|---|---|
| `account_id` | Identifiant du compte |
| `email` | Adresse email, qui sert d'identifiant de connexion (`UNIQUE`) |
| `password` | Le **hachage** du mot de passe, jamais le mot de passe lui-même |
| `display_name` | Nom affiché sur le site |
| `role` | `student` (élève), `teacher` (enseignant) ou `admin` (administrateur) |
| `student_id` | Pour un compte élève, l'élève correspondant dans `student` ; `NULL` sinon |

Comptes de test (le mot de passe de tous les comptes est `Campus2026!`) :

| Email | Rôle |
|---|---|
| `martine.garnier@scholar.fr` | admin |
| `julien.roux@scholar.fr` | teacher |
| `nadia.haddad@scholar.fr` | teacher |
| `alice.dupont@mail.com` | student (élève n° 1) |
| `claire.lemoine@mail.com` | student (élève n° 3) |
| `noah.brunet@mail.com` | student (élève n° 13) |
| `sebastien.vidal@mail.com` | student (élève n° 37) |
| `ibrahima.ndiaye@mail.com` | student (élève n° 41) |

La règle « un compte élève est relié à un élève, les autres comptes ne le sont pas » ne peut pas être écrite en `CHECK` : MySQL refuse une contrainte `CHECK` sur une colonne qui a une action `ON DELETE CASCADE`. C'est une règle **vérifiée par l'application**, comme celles évoquées dans le cours de base de données.

### 1.2. Pourquoi hacher les mots de passe

Une base de données peut fuiter : une sauvegarde mal rangée, une injection SQL, un serveur compromis. Si les mots de passe y sont écrits en clair, l'attaquant les obtient tous, et beaucoup d'utilisateurs se servent du même mot de passe sur d'autres sites.

On n'enregistre donc jamais un mot de passe, mais son **hachage** : le résultat d'une fonction à sens unique. On peut calculer le hachage d'un mot de passe, mais on ne peut pas retrouver le mot de passe à partir du hachage. Pour vérifier un mot de passe à la connexion, on calcule de nouveau et on compare.

### 1.3. `password_hash()` et `password_verify()`

```php
<?php
$hachage = password_hash('Campus2026!', PASSWORD_DEFAULT);
// $2y$10$ouvEivQIfYRkOKIAtBPjreL14vwSmm8UmguDa97fTdmnahXXhlmv2 (par exemple)
```

```php
<?php
if (password_verify($motDePasseSaisi, $hachageEnregistre)) {
    // Mot de passe correct
}
```

- `password_hash()` produit une chaîne de 60 caractères qui contient l'algorithme utilisé (`$2y$` : bcrypt), son coût (`10`), un **sel** aléatoire et le hachage. Appelée deux fois avec le même mot de passe, elle donne deux résultats **différents**, à cause du sel : deux utilisateurs qui ont le même mot de passe n'ont pas le même hachage ;
- on ne compare donc jamais deux hachages avec `===` : seule `password_verify()` sait relire le sel et refaire le calcul ;
- `PASSWORD_DEFAULT` laisse PHP choisir l'algorithme recommandé. La colonne qui reçoit le hachage doit pouvoir contenir 255 caractères, pour les algorithmes futurs ;
- les anciennes fonctions `md5()` et `sha1()` ne doivent **jamais** servir pour des mots de passe : elles sont beaucoup trop rapides à calculer, et un attaquant peut en essayer des milliards par seconde.

## 2. Se connecter

### 2.1. La démarche

1. Le formulaire envoie l'email et le mot de passe en `POST`.
2. On cherche le compte qui a cet email, avec une requête préparée.
3. Si un compte existe **et** que `password_verify()` accepte le mot de passe, la connexion réussit : on range les informations utiles du compte dans la session.
4. Sinon, on affiche un message d'erreur **unique**, qui ne dit pas laquelle des deux informations est fausse.

![La connexion d'un utilisateur](img/connexion-flux.png "La connexion d'un utilisateur"){ style="display: block; margin: 0 auto" }

### 2.2. Le code

```php
<?php
// includes/requetes.php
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
```

```php
<?php
// connexion.php
require_once __DIR__ . '/includes/init.php';

$erreur = '';
$email = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = trim($_POST['email'] ?? '');
    $motDePasse = $_POST['mot_de_passe'] ?? '';

    $compte = trouverCompteParEmail($pdo, $email);

    if ($compte !== null && password_verify($motDePasse, $compte['password'])) {
        // Nouvel identifiant de session à chaque connexion
        session_regenerate_id(true);

        $_SESSION['utilisateur'] = [
            'id' => $compte['account_id'],
            'nom' => $compte['display_name'],
            'role' => $compte['role'],
            'student_id' => $compte['student_id'],
        ];

        ajouterFlash('succes', 'Bienvenue, ' . $compte['display_name'] . ' !');
        rediriger('index.php');
    }

    $erreur = 'Email ou mot de passe incorrect.';
}
```

Points de sécurité :

- **un seul message d'erreur.** Dire « cet email n'existe pas » permettrait à n'importe qui de vérifier si une personne a un compte sur le site ;
- **le hachage ne va pas dans la session.** La session garde seulement ce dont les pages ont besoin : l'identifiant, le nom affiché, le rôle ;
- **`session_regenerate_id(true)`** donne une nouvelle valeur au cookie `PHPSESSID` au moment de la connexion. Sans lui, quelqu'un qui aurait réussi à imposer un identifiant de session à la victime avant sa connexion (attaque par **fixation de session**) se retrouverait connecté avec son compte ;
- le mot de passe ne passe pas par `trim()`, et n'est jamais réaffiché dans le formulaire.

### 2.3. Se déconnecter

La déconnexion modifie l'état du site : elle se fait par un petit formulaire en `POST` (III.A), placé dans l'en-tête.

```php
<form method="post" action="<?= BASE_URL ?>deconnexion.php">
    <button type="submit">Se déconnecter</button>
</form>
```

```php
<?php
// deconnexion.php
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

## 3. Qui est connecté ?

Deux fonctions, rangées dans un nouveau fichier `includes/auth.php` (inclus par `init.php`), répondent à cette question pour toutes les pages :

```php
<?php
// includes/auth.php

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
```

`$_SESSION` est une superglobale : elle est visible à l'intérieur des fonctions, contrairement aux variables de la page.

Dans l'en-tête, le menu s'adapte à l'utilisateur :

```php
<nav>
    <a href="<?= BASE_URL ?>">Accueil</a>
    <?php if (aLeRole(['teacher', 'admin'])): ?>
        <a href="<?= BASE_URL ?>eleves.php">Élèves</a>
        <a href="<?= BASE_URL ?>admin/ajouter-note.php">Ajouter une note</a>
    <?php endif; ?>
    <?php if (aLeRole(['student'])): ?>
        <a href="<?= BASE_URL ?>mon-espace.php">Mon espace</a>
    <?php endif; ?>
</nav>

<?php if (utilisateurConnecte() !== null): ?>
    <span><?= e(utilisateurConnecte()['nom']) ?></span>
    <form method="post" action="<?= BASE_URL ?>deconnexion.php">
        <button type="submit">Se déconnecter</button>
    </form>
<?php else: ?>
    <a href="<?= BASE_URL ?>connexion.php">Se connecter</a>
<?php endif; ?>
```

## 4. Protéger les pages

### 4.1. Cacher un lien ne protège rien

Retirer le lien `Élèves` du menu d'un élève ne l'empêche pas de taper l'adresse `eleves.php` dans son navigateur. **Chaque page protégée vérifie elle-même**, tout en haut, que l'utilisateur a le droit d'être là.

### 4.2. `exigerConnexion()` et `exigerRole()`

```php
<?php
// includes/auth.php (suite)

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
```

Une page réservée aux enseignants et aux administrateurs commence alors ainsi :

```php
<?php
require_once __DIR__ . '/../includes/init.php';
$utilisateur = exigerRole(['teacher', 'admin']);
```

- un visiteur non connecté est envoyé vers la page de connexion ;
- un utilisateur connecté, mais sans le bon rôle, reçoit une page **403** (« accès interdit »), qui se distingue de la 404 (« introuvable ») ;
- les deux fonctions renvoient l'utilisateur connecté : la page peut s'en servir.

`$_SERVER['REQUEST_URI']` contient l'adresse de la page demandée, à partir de la racine du serveur (par exemple `/php-cours/5-sessions/site/eleves.php?page=2`). Après une connexion réussie, `connexion.php` y renvoie l'utilisateur au lieu de l'accueil :

```php
<?php
$retour = $_SESSION['retour'] ?? BASE_URL . 'index.php';
unset($_SESSION['retour']);
header('Location: ' . $retour);
exit;
```

Cette adresse vient du serveur, et non d'un paramètre de l'URL : un visiteur ne peut pas s'en servir pour rediriger quelqu'un vers un autre site.

## 5. Les données d'un utilisateur

Un élève connecté doit voir **ses** notes, et seulement les siennes. La page qui les affiche ne lit donc **pas** l'identifiant de l'élève dans l'adresse, que n'importe qui peut modifier, mais dans la **session** :

```php
<?php
// mon-espace.php
require_once __DIR__ . '/includes/init.php';
$utilisateur = exigerRole(['student']);

$eleve = trouverEleve($pdo, $utilisateur['student_id']);
$notes = notesEleve($pdo, $utilisateur['student_id']);
```

Avec une adresse `mes-notes.php?id=3`, il suffirait de remplacer `3` par `4` pour lire les notes d'un autre élève. Cette faille, très fréquente, consiste à faire confiance à un identifiant fourni par le visiteur pour décider à quelles données il a accès.

C'est la règle de gestion « un utilisateur ne peut consulter et modifier que ses propres données » : elle se vérifie en PHP, à partir de l'utilisateur connecté.

## 6. Récapitulatif de sécurité

| Règle | Pourquoi |
|---|---|
| Mots de passe hachés avec `password_hash()`, vérifiés avec `password_verify()` | Une fuite de la base ne révèle pas les mots de passe |
| Un seul message d'erreur à la connexion | Ne pas révéler quels emails ont un compte |
| `session_regenerate_id(true)` à la connexion | Empêcher la fixation de session |
| Pas de mot de passe ni de hachage dans la session | La session ne garde que le nécessaire |
| Chaque page protégée appelle `exigerRole()` | Un lien caché n'est pas une protection |
| L'identité vient de la session, jamais de l'adresse ou d'un champ caché | Un visiteur peut modifier tout ce qu'il envoie |
| Déconnexion en `POST` | Elle modifie l'état du site |

**Pratiquons !!** Rdv au fichier `exercices.md`, partie B, niveaux 1 à 3.

---

© Vincent Chiofalo
