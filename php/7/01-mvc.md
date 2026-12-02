# Le modèle MVC

Cette partie est un **bonus** : elle n'est pas nécessaire pour le projet. Elle présente l'organisation utilisée par la plupart des frameworks PHP (Symfony, Laravel…).

## 1. Ce qui reste à améliorer

Depuis la partie 3, chaque page suit le même ordre : la logique en haut, l'affichage en bas. Depuis la partie 6, les requêtes SQL sont rangées dans des repositories. Il reste deux défauts :

- chaque page mélange encore, dans un même fichier, la logique (lire les paramètres, vérifier les droits, appeler les repositories, traiter un formulaire) et le HTML ;
- chaque page répète les mêmes premières lignes : inclusion de `init.php`, vérification du rôle, préparation de l'en-tête.

## 2. Le principe

Le modèle **MVC** sépare le code en trois rôles :

| Rôle | Contenu | Dans Scholar |
|---|---|---|
| **Modèle** | Les données et leur accès | Les repositories et l'entité `Eleve` de la partie 6 |
| **Vue** | L'affichage : du HTML, avec seulement des `echo`, des `if` et des `foreach` | Les fichiers du dossier `vues/` |
| **Contrôleur** | La logique d'une page : lire la requête, vérifier les droits, appeler le modèle, choisir la vue | Les classes du dossier `controleurs/` |

Une quatrième pièce fait le lien : le **point d'entrée unique**. Toutes les adresses passent par un seul fichier, `index.php`, qui lit le paramètre `page` et appelle le bon contrôleur.

```
index.php?page=eleves            → EleveControleur, méthode liste()
index.php?page=eleve&id=13       → EleveControleur, méthode fiche()
index.php?page=matieres          → MatiereControleur, méthode liste()
```

![Le parcours d'une requête en MVC](img/mvc.png "Le parcours d'une requête en MVC"){ style="display: block; margin: 0 auto" }

## 3. L'arborescence

```
mvc/
├── index.php                  le point d'entrée unique
├── config/
│   ├── config.php
│   └── db.php
├── src/
│   ├── init.php
│   ├── fonctions.php
│   ├── controleurs/
│   │   ├── AccueilControleur.php
│   │   ├── EleveControleur.php
│   │   └── MatiereControleur.php
│   ├── modeles/               les repositories et l'entité Eleve
│   └── outils/                Authentification, Validateur
├── vues/
│   ├── layout.php             le gabarit commun (en-tête, menu, pied de page)
│   ├── accueil.php
│   ├── eleves/
│   │   ├── liste.php
│   │   └── fiche.php
│   ├── matieres/
│   │   └── liste.php
│   └── erreurs/
│       ├── 403.php
│       └── 404.php
└── css/
    └── style.css
```

Seuls `index.php` et les fichiers de `css/` sont destinés à être ouverts par le navigateur.

## 4. Le point d'entrée et le routeur

```php
<?php
// index.php
require_once __DIR__ . '/src/init.php';

// La table des routes : nom de la page => [classe du contrôleur, méthode]
$routes = [
    'accueil' => [AccueilControleur::class, 'index'],
    'eleves' => [EleveControleur::class, 'liste'],
    'eleve' => [EleveControleur::class, 'fiche'],
    'matieres' => [MatiereControleur::class, 'liste'],
];

$page = $_GET['page'] ?? 'accueil';

if (!array_key_exists($page, $routes)) {
    pageIntrouvable("La page demandée n'existe pas.");
}

[$classe, $methode] = $routes[$page];

$controleur = new $classe($pdo);
$controleur->$methode();
```

- `EleveControleur::class` est une chaîne qui contient le nom de la classe : `'EleveControleur'`. L'écrire ainsi, plutôt qu'entre apostrophes, permet à l'éditeur de vérifier que la classe existe ;
- `[$classe, $methode] = …` range les deux valeurs du tableau dans deux variables ;
- `new $classe($pdo)` crée un objet de la classe dont le nom est **dans la variable** `$classe`, et `$controleur->$methode()` appelle la méthode dont le nom est dans `$methode` ;
- le tableau `$routes` est une **liste blanche**, comme celle des colonnes triables : la valeur de `$_GET['page']` ne sert qu'à choisir une entrée de ce tableau. Elle n'est jamais utilisée directement comme nom de classe, de méthode ou de fichier. Sans cette précaution, un visiteur pourrait faire appeler n'importe quelle méthode, ou inclure n'importe quel fichier.

## 5. Les contrôleurs

Un contrôleur est une classe ; chacune de ses méthodes publiques correspond à une page. Le constructeur reçoit la connexion et crée les repositories dont le contrôleur a besoin :

```php
<?php
// src/controleurs/EleveControleur.php
class EleveControleur
{
    private EleveRepository $eleves;
    private NoteRepository $notes;
    private InscriptionRepository $inscriptions;

    public function __construct(PDO $pdo)
    {
        $this->eleves = new EleveRepository($pdo);
        $this->notes = new NoteRepository($pdo);
        $this->inscriptions = new InscriptionRepository($pdo);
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
}
```

La méthode contient exactement la partie « logique » de l'ancienne page `eleve.php`, et se termine par l'affichage d'une vue, à laquelle elle passe les données dont la vue a besoin.

## 6. Les vues

### 6.1. Afficher une vue

```php
<?php
// src/fonctions.php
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
```

- `extract()` crée une variable pour chaque clé d'un tableau associatif. Les clés viennent du contrôleur, jamais du visiteur : n'utilisez jamais `extract()` sur `$_GET` ou `$_POST` ;
- `ob_start()` démarre la **mise en mémoire tampon** : ce que la vue affiche est retenu au lieu d'être envoyé au navigateur. `ob_get_clean()` renvoie ce contenu sous forme de chaîne et arrête la mise en mémoire tampon ;
- le gabarit `layout.php` affiche l'en-tête, le menu, puis `$contenu`, puis le pied de page. L'ancien couple `header.php` et `footer.php` devient un seul fichier.

### 6.2. Le gabarit

```php
<!-- vues/layout.php -->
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
            <!-- … -->
        </nav>
    </header>
    <main>
        <?= $contenu ?>
    </main>
    <footer>© <?= date('Y') ?> · <?= NOM_SITE ?></footer>
</body>
</html>
```

`$contenu` est affiché **sans** `e()` : c'est du HTML produit par la vue, dans lequel chaque valeur a déjà été échappée.

### 6.3. Une vue

```php
<!-- vues/eleves/fiche.php -->
<h1><?= e($eleve->nomComplet()) ?></h1>

<ul>
    <li>Ville : <?= e($eleve->ville) ?></li>
    <li>Moyenne : <?= $eleve->moyenneAffichee() ?></li>
</ul>

<h2>Notes</h2>
<?php foreach ($notes as $note): ?>
    <!-- … -->
<?php endforeach; ?>
```

Une vue ne contient ni requête, ni lecture de `$_GET` ou `$_POST`, ni redirection : seulement l'affichage des variables reçues.

## 7. Les adresses

Toutes les adresses du site pointent maintenant vers `index.php`. Une petite fonction les construit :

```php
<?php
function url(string $page, array $parametres = []): string
{
    return BASE_URL . 'index.php?' . http_build_query(['page' => $page] + $parametres);
}

function rediriger(string $page, array $parametres = []): void
{
    header('Location: ' . url($page, $parametres));
    exit;
}
```

```php
<a href="<?= url('eleve', ['id' => $eleve->id]) ?>">Fiche</a>
<form method="post" action="<?= url('ajouter-note') ?>">
```

L'opérateur `+` entre deux tableaux associatifs les réunit : `['page' => 'eleve'] + ['id' => 13]` donne `['page' => 'eleve', 'id' => 13]`.

## 8. Un formulaire en MVC

Une même route traite l'affichage du formulaire (`GET`) et son envoi (`POST`). La méthode du contrôleur reprend la démarche habituelle :

```php
<?php
public function ajouter(): void
{
    Authentification::exigerRole(['teacher', 'admin']);

    $valeurs = ['student_id' => '', 'subject_id' => '', 'grade' => '', 'note_date' => ''];
    $validateur = new Validateur();

    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        // … récupération, validation, enregistrement
        ajouterFlash('succes', 'La note a bien été enregistrée.');
        rediriger('ajouter-note');
    }

    afficherVue('notes/ajouter', [
        'titre' => 'Ajouter une note',
        'pageActive' => 'ajouter-note',
        'valeurs' => $valeurs,
        'validateur' => $validateur,
        // … les listes des élèves et des matières
    ]);
}
```

## 9. Protéger les autres fichiers

Avec un point d'entrée unique, aucun autre fichier PHP ne doit être ouvert directement. Sous Apache, un fichier `.htaccess` placé dans un dossier peut en interdire l'accès. Dans `src/`, `config/` et `vues/` :

```
Require all denied
```

Une adresse comme `http://localhost/…/mvc/config/config.php` répond alors avec le code 403. Sur un serveur en ligne, on va plus loin : seuls `index.php` et les fichiers statiques sont placés dans le dossier public du serveur, et tout le reste en dehors.

## 10. Ce qui a changé

| Avant (partie 6) | Après (MVC) |
|---|---|
| Une page = un fichier PHP, logique et HTML | Une page = une méthode de contrôleur et une vue |
| `eleve.php?id=13` | `index.php?page=eleve&id=13` |
| `header.php` et `footer.php` inclus par chaque page | Un gabarit `layout.php`, appliqué par `afficherVue()` |
| Inclusion de `init.php` dans chaque page | Inclusion une seule fois, dans `index.php` |

Les repositories, l'entité `Eleve` et `Validateur` sont **réutilisés tels quels** : c'est le bénéfice de les avoir séparés des pages en partie 6. Seuls `pageIntrouvable()` et la méthode `exigerRole()` d'`Authentification`, qui incluaient `header.php`, affichent maintenant les vues `erreurs/404` et `erreurs/403`.

**Pratiquons !!** Rdv au fichier `exercices.md`, partie A, niveaux 1 à 3.

---

© Vincent Chiofalo
