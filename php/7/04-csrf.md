# La protection CSRF

Cette partie est un **bonus**. Elle présente une attaque qui vise les utilisateurs connectés, et la protection que tous les frameworks appliquent à leurs formulaires.

## 1. L'attaque

### 1.1. Le principe

Martine Garnier, administratrice de Scholar, est connectée au site : son navigateur garde le cookie `PHPSESSID` de sa session. Dans un autre onglet, elle ouvre une page piégée, qui contient ce formulaire invisible :

```html
<form id="piege" method="post" action="http://localhost/php-cours/7-bonus/site/admin/supprimer-eleve.php">
    <input type="hidden" name="student_id" value="13">
</form>
<script>document.getElementById('piege').submit();</script>
```

Au chargement de la page, le script envoie le formulaire. Le navigateur joint **automatiquement** le cookie de session de Scholar à la requête, puisqu'elle part vers Scholar. Pour le site, la requête vient de Martine Garnier, connectée, avec le rôle `admin` : l'élève n° 13 est supprimé, sans qu'elle ait rien vu ni rien cliqué.

Cette attaque s'appelle **CSRF** (*Cross-Site Request Forgery*, « falsification de requête intersite »). Elle ne vole aucune donnée : elle fait **agir** l'utilisateur à son insu, avec ses propres droits.

![L'attaque CSRF et le jeton](img/csrf.png "L'attaque CSRF et le jeton"){ style="display: block; margin: 0 auto" }

### 1.2. Ce qui ne protège pas

- **Le `POST`** : une page piégée peut envoyer un formulaire en `POST` aussi facilement qu'un lien en `GET`. Faire les actions en `POST` reste indispensable, mais ne suffit pas ;
- **La vérification du rôle** : l'attaque utilise justement la session d'un utilisateur qui a le bon rôle ;
- **Un champ caché** : l'attaquant connaît la structure du formulaire, puisque n'importe qui peut lire son HTML.

### 1.3. L'attribut `SameSite` des cookies

Les navigateurs récents ajoutent une protection : un cookie peut porter l'attribut `SameSite=Lax`, qui empêche son envoi avec une requête `POST` venue d'un **autre site**. Chrome et Edge l'appliquent par défaut aux cookies qui ne précisent rien.

Cette protection ne suffit pas à elle seule : tous les navigateurs ne l'appliquent pas par défaut, et elle ne joue pas quand la page piégée est sur le **même site** (une autre application du même domaine, une page où un utilisateur a pu publier du contenu…). On la règle quand même explicitement, en complément du jeton.

## 2. La protection : le jeton CSRF

### 2.1. Le principe

L'attaquant peut deviner tous les champs d'un formulaire, sauf un : une valeur **aléatoire**, propre à chaque session, que le site ajoute dans un champ caché de chacun de ses formulaires. Cette valeur s'appelle un **jeton** (*token*).

1. Le site génère un jeton aléatoire et le range dans la session.
2. Chaque formulaire du site contient ce jeton dans un champ caché.
3. À chaque requête `POST`, le site compare le jeton reçu à celui de la session. S'ils sont différents, ou si le jeton est absent, la requête est refusée.

La page piégée ne peut pas connaître le jeton : il est dans la session de la victime, sur le serveur, et dans les pages de Scholar, que le navigateur ne laisse pas lire par un autre site.

### 2.2. Le code

```php
<?php
// includes/fonctions.php

// Le jeton de la session, créé au premier besoin
function jetonCsrf(): string
{
    if (!isset($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf'];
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

    if (!hash_equals(jetonCsrf(), $recu)) {
        http_response_code(403);
        exit('Requête refusée : le formulaire a expiré ou ne vient pas de ce site. Rechargez la page et recommencez.');
    }
}
```

- `random_bytes(32)` fournit 32 octets imprévisibles, écrits en 64 caractères par `bin2hex()` ;
- `hash_equals()` compare deux chaînes en un temps qui ne dépend pas de leur contenu. Une comparaison avec `===` s'arrête au premier caractère différent, et le temps de réponse pourrait aider un attaquant à deviner le jeton caractère par caractère.

### 2.3. Dans les formulaires

Chaque formulaire `POST` du site, y compris les petits formulaires de suppression et le bouton de déconnexion, reçoit le champ :

```php
<form method="post" action="<?= BASE_URL ?>admin/supprimer-note.php">
    <?= champCsrf() ?>
    <input type="hidden" name="note_id" value="<?= $note['note_id'] ?>">
    <button type="submit">Supprimer</button>
</form>
```

### 2.4. Une vérification pour tout le site

On pourrait appeler `verifierCsrf()` en haut de chaque page qui traite un formulaire. Il est plus sûr de le faire **une seule fois**, dans `init.php`, pour toutes les requêtes `POST` : un formulaire ajouté plus tard est protégé automatiquement, sans risque d'oubli.

```php
<?php
// includes/init.php, après session_start()
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verifierCsrf();
}
```

Un formulaire qui aurait oublié `champCsrf()` ne fonctionne plus du tout : l'oubli se voit tout de suite pendant le développement, au lieu de laisser une faille.

### 2.5. Les options du cookie de session

`session_start()` accepte des options pour le cookie `PHPSESSID` :

```php
<?php
session_start([
    'cookie_httponly' => true,     // le JavaScript de la page ne peut pas lire le cookie
    'cookie_samesite' => 'Lax',    // le cookie n'est pas envoyé avec un POST venu d'un autre site
]);
```

`cookie_httponly` protège la session si une faille XSS a été oubliée quelque part : un script injecté ne peut pas lire le cookie pour voler la session.

## 3. Récapitulatif

| Mesure | Contre quoi |
|---|---|
| Actions en `POST` uniquement | Les liens et les images piégés (`<img src="…/supprimer?id=13">`) |
| Jeton CSRF vérifié pour toute requête `POST` | Les formulaires piégés, sur un autre site ou sur le même |
| Cookie de session `SameSite=Lax` | Les requêtes venues d'un autre site, en complément |
| Cookie de session `HttpOnly` | Le vol de session par un script injecté |
| `htmlspecialchars()` partout | Le XSS, qui permettrait aussi de lire le jeton dans la page |

**Pratiquons !!** Rdv au fichier `exercices.md`, partie D, niveaux 1 à 3.

---

© Vincent Chiofalo
