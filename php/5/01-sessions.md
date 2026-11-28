# Les sessions et les messages flash

## 1. HTTP n'a pas de mémoire

Chaque requête HTTP est **indépendante** : quand le navigateur demande une page, le serveur ne sait pas que ce même visiteur a demandé une autre page dix secondes plus tôt. Chaque exécution d'un script PHP repart de zéro : les variables de la requête précédente n'existent plus.

Pourtant, un site doit se souvenir de certaines choses d'une page à l'autre : l'utilisateur connecté, le contenu d'un panier, un message à afficher après une redirection. Deux outils permettent de le faire : les **cookies** et les **sessions**.

## 2. Les cookies

Un **cookie** est une petite donnée que le serveur demande au navigateur de conserver. Le navigateur la renvoie ensuite **automatiquement** avec chaque requête vers le même site.

```php
<?php
// Demander au navigateur de garder le cookie « theme » pendant 30 jours
setcookie('theme', 'sombre', [
    'expires' => time() + 30 * 24 * 3600,
    'path' => '/',
]);
```

```php
<?php
// Lire le cookie, dans une requête suivante
$theme = $_COOKIE['theme'] ?? 'clair';
```

- `setcookie()` envoie un en-tête HTTP : comme `header()`, il doit être appelé **avant tout affichage** ;
- `time()` renvoie l'heure actuelle en secondes : `time() + 30 * 24 * 3600` désigne une date dans 30 jours ;
- le cookie n'est disponible dans `$_COOKIE` qu'à partir de la **requête suivante**.

Un cookie est stocké **chez le visiteur**. Il peut le lire, le modifier ou le supprimer dans les outils de développement (`F12`, onglet **Application** ou **Stockage**). On n'y range donc que des informations sans importance, comme une préférence d'affichage, et on valide sa valeur comme toute donnée reçue. On n'y range jamais une information qui donne des droits : « je suis connecté », « je suis administrateur »…

## 3. Les sessions

### 3.1. Le principe

Une **session** conserve les données **sur le serveur**. Le navigateur ne reçoit qu'un identifiant de session, long et aléatoire, dans un cookie nommé `PHPSESSID`. À chaque requête, il renvoie ce cookie ; PHP retrouve alors les données qui correspondent à cet identifiant.

![Le fonctionnement d'une session](img/session-cookie.png "Le fonctionnement d'une session"){ style="display: block; margin: 0 auto" }

Le visiteur ne voit et ne peut modifier que l'identifiant, pas les données. C'est pourquoi on utilise les sessions pour tout ce qui compte, et en particulier pour l'utilisateur connecté.

### 3.2. `session_start()`

Chaque page qui utilise la session commence par :

```php
<?php
session_start();
```

`session_start()` lit le cookie `PHPSESSID` envoyé par le navigateur et charge les données de la session. S'il n'y a pas encore de session, elle en crée une et envoie le cookie au navigateur.

Comme `setcookie()`, `session_start()` envoie un en-tête : elle s'appelle **en haut du fichier, avant tout affichage**. Sinon, PHP affiche `Warning: session_start(): Session cannot be started after headers have already been sent`.

### 3.3. `$_SESSION`

Les données de la session se trouvent dans la superglobale **`$_SESSION`**, un tableau associatif qu'on lit et qu'on modifie comme n'importe quel tableau. PHP l'enregistre automatiquement à la fin du script.

```php
<?php
session_start();

// Écrire
$_SESSION['prenom'] = 'Claire';

// Lire, avec une valeur par défaut si la clé n'existe pas
$prenom = $_SESSION['prenom'] ?? 'visiteur';

// Supprimer une clé
unset($_SESSION['prenom']);
```

Un compteur de pages vues pendant la visite :

```php
<?php
session_start();

$_SESSION['pages_vues'] = ($_SESSION['pages_vues'] ?? 0) + 1;
?>
<p>Vous avez vu <?= $_SESSION['pages_vues'] ?> page(s) depuis le début de votre visite.</p>
```

Une session peut contenir des tableaux, ce qui permet par exemple de garder la liste des derniers élèves consultés.

### 3.4. La durée d'une session

Par défaut, le cookie `PHPSESSID` est un cookie **de session de navigateur** : il disparaît à la fermeture du navigateur. Côté serveur, les données d'une session inactive sont supprimées au bout d'un certain temps (24 minutes par défaut, réglage `session.gc_maxlifetime` de `php.ini`).

Chaque navigateur a sa propre session. Une fenêtre de navigation privée en a une autre : c'est le moyen le plus simple de tester un site avec deux utilisateurs différents en même temps.

### 3.5. Détruire la session

Pour effacer toutes les données d'une session (à la déconnexion, par exemple) :

```php
<?php
session_start();

$_SESSION = [];      // vide les données
session_destroy();   // supprime la session côté serveur
```

## 4. Un fichier de démarrage pour le site

Chaque page du site commence déjà par quatre inclusions. Avec `session_start()`, et bientôt la vérification des droits, le début de chaque page s'allonge encore. On regroupe tout dans un seul fichier, `includes/init.php` :

```php
<?php
// includes/init.php : inclus en premier par toutes les pages
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/fonctions.php';
require_once __DIR__ . '/requetes.php';

session_start();
```

Chaque page commence alors par une seule ligne :

```php
<?php
require_once __DIR__ . '/includes/init.php';          // à la racine du site
require_once __DIR__ . '/../includes/init.php';       // dans admin/
```

## 5. Les messages flash

### 5.1. Le besoin

Ue page qui vient de traiter un formulaire redirige vers une autre page, qui affiche un message de confirmation. Le message était signalé par un paramètre d'adresse : `?succes=1`, `?modifie=1`… Cette technique a des défauts :

- le paramètre reste dans l'adresse : un `F5` ou un marque-page réaffiche le message ;
- chaque page doit connaître et tester tous les paramètres possibles ;
- le texte du message est écrit dans la page qui l'affiche, et non dans celle qui sait ce qui s'est passé.

### 5.2. Le principe

Un **message flash** est un message rangé dans la session par la page qui traite le formulaire, puis **affiché une seule fois** par la page suivante, qui le supprime aussitôt de la session.

```php
<?php
// includes/fonctions.php

// Ajoute un message à afficher sur la prochaine page
function ajouterFlash(string $type, string $message): void
{
    $_SESSION['flash'][] = ['type' => $type, 'message' => $message];
}

// Renvoie les messages en attente, et les retire de la session
function recupererFlashs(): array
{
    $messages = $_SESSION['flash'] ?? [];
    unset($_SESSION['flash']);
    return $messages;
}
```

- `$_SESSION['flash'][] = …` ajoute un message à la fin d'un tableau, créé automatiquement s'il n'existe pas encore : une page peut ajouter plusieurs messages ;
- `$type` vaut par exemple `'succes'` ou `'erreur'`, et sert de classe CSS à l'affichage.

### 5.3. Utilisation

Dans la page qui traite le formulaire, juste avant la redirection :

```php
<?php
modifierEleve($pdo, $id, $email, $telephone, $ville);
ajouterFlash('succes', 'Les informations ont été mises à jour.');
rediriger('eleve.php?id=' . $id);
```

L'affichage se fait une fois pour toutes dans `header.php`, au début du `<main>` : toutes les pages affichent ainsi les messages en attente, sans rien écrire de plus.

```php
<main>
    <?php foreach (recupererFlashs() as $flash): ?>
        <p class="<?= e($flash['type']) ?>"><?= e($flash['message']) ?></p>
    <?php endforeach; ?>
```

Après l'affichage, le message est supprimé de la session : un `F5` ne le réaffiche pas.

**Pratiquons !!** Rdv au fichier `exercices.md`, partie A, niveaux 1 à 3.

---

© Vincent Chiofalo
