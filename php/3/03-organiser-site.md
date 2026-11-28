# Organiser un site en plusieurs pages

Vous savez maintenant inclure un en-tête commun, lire des paramètres et traiter un formulaire. Ce support rassemble ces éléments pour construire un site complet, organisé de façon à rester lisible quand le nombre de pages augmente.

## 1. Une page, un fichier

Dans ce cours, chaque page du site est un fichier PHP : `eleves.php` affiche la liste des élèves, `eleve.php?id=13` la fiche d'un élève, `recherche.php` le formulaire de recherche. L'adresse d'une page correspond directement à un fichier, ce qui rend le site facile à parcourir et à déboguer.

Il existe une autre organisation, où toutes les adresses passent par un fichier unique qui choisit quoi afficher. Elle est présentée dans la partie bonus sur le modèle MVC.

## 2. L'arborescence du site

Les fichiers sont rangés selon leur rôle :

![Arborescence du site et chemins](img/arborescence-site.png "Arborescence du site et chemins"){ style="display: block; margin: 0 auto" }

| Dossier ou fichier | Contenu |
|---|---|
| Racine du site | Les pages publiques, celles que le visiteur ouvre : `index.php`, `eleves.php`, `eleve.php`… |
| `admin/` | Les pages réservées à l'administration. Elles seront protégées par une connexion en partie V |
| `includes/` | Les fichiers inclus par les pages, jamais ouverts directement : configuration, fonctions, en-tête, pied de page |
| `css/`, `img/` | Les fichiers statiques : feuilles de style, images |

## 3. Le fichier de configuration

`includes/config.php` rassemble les réglages du site dans des constantes. Toutes les pages l'incluent en premier.

```php
<?php
// includes/config.php

const NOM_SITE = 'École Scholar';

// Adresse de la racine du site, depuis http://localhost
const BASE_URL = '/php-cours/3-formulaires/site/';
```

Plus loin, ce fichier recevra aussi les informations de connexion à la base de données.

## 4. Deux sortes de chemins

Un site manipule deux sortes de chemins, qu'il ne faut pas confondre :

| | Chemin **sur le disque** | Chemin **dans l'adresse** |
|---|---|---|
| Utilisé par | PHP, sur le serveur | Le navigateur |
| Sert à | `require`, `include`, lire un fichier | `href`, `src`, `action`, `header('Location: …')` |
| Exemple | `C:\wamp64\www\php-cours\3-formulaires\site\includes\header.php` | `/php-cours/3-formulaires/site/css/style.css` |
| Construit avec | `__DIR__` | `BASE_URL` |

### 4.1. Sur le disque : `__DIR__`

Chaque `require` utilise `__DIR__`. Depuis une page du dossier `admin/`, on remonte d'un niveau avec `..` :

```php
<?php
// À la racine du site (eleves.php)
require_once __DIR__ . '/includes/config.php';

// Dans admin/ (admin/ajouter-note.php)
require_once __DIR__ . '/../includes/config.php';
```

### 4.2. Dans l'adresse : `BASE_URL`

Le fichier `header.php` est inclus aussi bien par `eleves.php` que par `admin/ajouter-note.php`. Un lien relatif comme `href="css/style.css"` est interprété par le navigateur à partir de l'adresse de la **page affichée** :

- depuis `/php-cours/3-formulaires/site/eleves.php`, il désigne `/php-cours/3-formulaires/site/css/style.css` : correct ;
- depuis `/php-cours/3-formulaires/site/admin/ajouter-note.php`, il désigne `/php-cours/3-formulaires/site/admin/css/style.css` : ce fichier n'existe pas, la page s'affiche sans style.

La solution est d'écrire, dans les fichiers inclus, des adresses qui partent de la racine du serveur, grâce à `BASE_URL` :

```php
<link rel="stylesheet" href="<?= BASE_URL ?>css/style.css">
<a href="<?= BASE_URL ?>eleves.php">Élèves</a>
<a href="<?= BASE_URL ?>admin/ajouter-note.php">Ajouter une note</a>
```

Une adresse qui commence par `/` part de la racine du serveur (`http://localhost`), quelle que soit la page affichée. Le jour où le site change de dossier, ou est mis en ligne, seule la constante `BASE_URL` est à modifier.

## 5. Le gabarit commun

### 5.1. L'en-tête et le menu

```php
<?php
// includes/header.php
?>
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
            <a href="<?= BASE_URL ?>recherche.php" class="<?= $pageActive === 'recherche' ? 'actif' : '' ?>">Recherche</a>
        </nav>
    </header>
    <main>
```

Chaque page définit deux variables avant d'inclure l'en-tête :

- `$titre`, pour la balise `<title>` ;
- `$pageActive`, pour mettre en évidence l'entrée du menu correspondante avec la classe CSS `actif`.

### 5.2. Le pied de page

```php
<?php
// includes/footer.php
?>
    </main>
    <footer>© <?= date('Y') ?> · <?= NOM_SITE ?></footer>
</body>
</html>
```

## 6. La structure d'une page

Toutes les pages suivent le même ordre. Il découle d'une règle vue en : une redirection n'est possible qu'avant tout affichage. **La logique se place en haut, l'affichage en bas.**

```php
<?php
// 1. Inclure la configuration et les fonctions
require_once __DIR__ . '/includes/config.php';
require_once __DIR__ . '/includes/fonctions.php';
require_once __DIR__ . '/includes/donnees.php';

// 2. Récupérer et valider les paramètres
// 3. Traiter : chercher les données, traiter un formulaire, rediriger si besoin

// 4. Préparer l'affichage
$titre = 'Élèves';
$pageActive = 'eleves';
require __DIR__ . '/includes/header.php';
?>

<!-- 5. Afficher -->
<h1>Liste des élèves</h1>

<?php require __DIR__ . '/includes/footer.php'; ?>
```

Les parties 1 à 3 ne contiennent aucun `echo` et aucun HTML. La partie 5 ne contient aucun calcul : seulement des affichages de variables, des `if` et des `foreach` en syntaxe alternative.

## 7. Les pages de détail

### 7.1. Récupérer l'identifiant

Une page de détail reçoit l'identifiant de l'élément à afficher dans l'adresse : `eleve.php?id=13`. Elle doit d'abord vérifier que ce paramètre est bien un nombre entier :

```php
<?php
$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);
```

### 7.2. Chercher l'élément

Les données sont encore écrites dans `includes/donnees.php`. Une fonction cherche l'élève dont l'identifiant correspond, et renvoie `null` s'il n'existe pas :

```php
<?php
function trouverEleve(array $eleves, int $id): ?array
{
    foreach ($eleves as $eleve) {
        if ($eleve['student_id'] === $id) {
            return $eleve;
        }
    }
    return null;
}
```

Plus loin dans le cour, cette recherche deviendra une requête `SELECT … WHERE student_id = ?`, et la fonction gardera le même rôle.

### 7.3. L'élément introuvable : erreur 404

Si l'identifiant est invalide ou ne correspond à aucun élève, la page ne doit pas afficher une fiche vide ou des avertissements PHP. Elle répond avec le code HTTP **404** (« page introuvable ») et un message clair :

```php
<?php
$eleve = $id === false ? null : trouverEleve($eleves, $id);

if ($eleve === null) {
    http_response_code(404);
    $titre = 'Élève introuvable';
    $pageActive = 'eleves';
    require __DIR__ . '/includes/header.php';
    echo '<h1>Élève introuvable</h1>';
    echo '<p><a href="' . BASE_URL . 'eleves.php">Retour à la liste des élèves</a></p>';
    require __DIR__ . '/includes/footer.php';
    exit;
}
```

`http_response_code(404)` modifie le code de la réponse HTTP. Comme `header()`, il doit être appelé avant tout affichage. Le code 404 indique aux navigateurs et aux moteurs de recherche que l'adresse ne correspond à rien, même si une page d'explication est affichée.

## 8. Rediriger à l'intérieur du site

Les redirections utilisent aussi `BASE_URL`. Une petite fonction évite d'oublier le `exit` :

```php
<?php
function rediriger(string $chemin): void
{
    header('Location: ' . BASE_URL . $chemin);
    exit;
}
```

```php
rediriger('admin/ajouter-note.php?succes=1');
```

## 9. Récapitulatif : le fichier de fonctions

Le fichier `includes/fonctions.php` du site regroupe les fonctions générales vues jusqu'ici :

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
```

**Pratiquons !!** Rdv au fichier `exercices.md`, partie 03, niveaux 1 à 3.

---

© Vincent Chiofalo
