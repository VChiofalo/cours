# Valider les données, sécuriser l'affichage, rediriger

## 1. Ne jamais faire confiance aux données reçues

Les attributs HTML `required`, `min`, `max`, `type="email"` ou `maxlength` aident le visiteur à bien remplir un formulaire. Ils ne **protègent** rien :

- dans les outils de développement (`F12`), n'importe qui peut supprimer un `required`, modifier le `value` d'une option de `<select>`, ou changer `type="email"` en `type="text"` ;
- les paramètres d'un formulaire `GET` se modifient directement dans la barre d'adresse ;
- une requête peut être envoyée sans navigateur du tout, avec un programme.

Tout ce qui arrive dans `$_GET` et `$_POST` vient du visiteur et peut contenir **n'importe quoi** : une chaîne vide, du texte à la place d'un nombre, un identifiant qui n'existe pas, du code HTML. La validation côté navigateur est un confort ; **la validation côté serveur, en PHP, est obligatoire**.

## 2. La démarche de validation

Un formulaire se traite toujours en quatre étapes :

1. **récupérer** chaque valeur, avec une valeur par défaut si elle est absente ;
2. **nettoyer** : retirer les espaces inutiles avec `trim()`, remplacer une virgule décimale… ;
3. **vérifier** chaque règle, et ranger chaque problème dans un tableau `$erreurs`, sous le nom du champ concerné ;
4. si `$erreurs` est vide, **traiter** les données. Sinon, réafficher le formulaire avec les messages d'erreur **et les valeurs déjà saisies**, pour que le visiteur n'ait pas tout à retaper.

```php
<?php
$erreurs = [];
$nom = '';
$email = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // 1 et 2. Récupérer et nettoyer
    $nom = trim($_POST['nom'] ?? '');
    $email = trim($_POST['email'] ?? '');

    // 3. Vérifier
    if ($nom === '') {
        $erreurs['nom'] = 'Le nom est obligatoire.';
    } elseif (mb_strlen($nom) > 50) {
        $erreurs['nom'] = 'Le nom ne doit pas dépasser 50 caractères.';
    }

    if (filter_var($email, FILTER_VALIDATE_EMAIL) === false) {
        $erreurs['email'] = "L'adresse email n'est pas valide.";
    }

    // 4. Traiter si tout est correct
    if (count($erreurs) === 0) {
        // enregistrement, envoi… puis redirection
    }
}
?>
<form method="post">
    <label for="nom">Nom</label>
    <input type="text" id="nom" name="nom" value="<?= htmlspecialchars($nom) ?>">
    <?php if (isset($erreurs['nom'])): ?>
        <p class="erreur"><?= $erreurs['nom'] ?></p>
    <?php endif; ?>

    <label for="email">Email</label>
    <input type="email" id="email" name="email" value="<?= htmlspecialchars($email) ?>">
    <?php if (isset($erreurs['email'])): ?>
        <p class="erreur"><?= $erreurs['email'] ?></p>
    <?php endif; ?>

    <button type="submit">Envoyer</button>
</form>
```

Les variables `$nom` et `$email` sont déclarées **avant** le `if`, avec une chaîne vide : au premier affichage, le formulaire les utilise déjà, alors qu'aucune donnée n'a été envoyée.

`htmlspecialchars()` est expliquée au chapitre 4.

## 3. Les vérifications courantes

### 3.1. Champ obligatoire et longueur

```php
if ($nom === '') { … }                 // après trim()
if (mb_strlen($nom) < 2) { … }         // mb_strlen pour compter les caractères accentués
```

### 3.2. Nombres : `filter_var()`

`filter_var(valeur, filtre)` vérifie qu'une valeur respecte un format. Elle renvoie la valeur **convertie dans le bon type** si elle est valide, et **`false`** sinon.

```php
<?php
$id = filter_var($_GET['id'] ?? '', FILTER_VALIDATE_INT);

if ($id === false) {
    echo 'Identifiant invalide';
}
```

| Valeur reçue | `FILTER_VALIDATE_INT` |
|---|---|
| `'13'` | `13` (un `int`) |
| `'0'` | `0` |
| `'12.5'` | `false` |
| `'abc'` | `false` |
| `''` | `false` |

Comparez toujours le résultat avec `=== false` : un simple `if (!$id)` rejetterait aussi la valeur valide `0`.

On peut imposer un intervalle avec l'option `min_range` / `max_range`. Elle fonctionne aussi avec `FILTER_VALIDATE_FLOAT`, pour les nombres à virgule :

```php
<?php
$saisie = str_replace(',', '.', trim($_POST['note'] ?? ''));   // 14,5 → 14.5

$note = filter_var($saisie, FILTER_VALIDATE_FLOAT, [
    'options' => ['min_range' => 0, 'max_range' => 20],
]);

if ($note === false) {
    $erreurs['note'] = 'La note doit être un nombre entre 0 et 20.';
}
```

### 3.3. Email

```php
if (filter_var($email, FILTER_VALIDATE_EMAIL) === false) { … }
```

### 3.4. Valeur choisie dans une liste

Pour un `<select>` ou des boutons radio, vérifiez que la valeur reçue fait bien partie des valeurs proposées. Le visiteur a pu la modifier :

```php
<?php
$villesAutorisees = ['Paris', 'Lyon', 'Toulouse', 'Rennes'];
$ville = $_POST['ville'] ?? '';

if (!in_array($ville, $villesAutorisees, true)) {
    $erreurs['ville'] = 'Ville inconnue.';
}
```

Le troisième paramètre `true` impose une comparaison stricte (`===`). Pour un identifiant (un élève, une matière), vérifiez qu'il **existe** dans vos données, et non seulement que c'est un nombre.

### 3.5. Date

Un champ `<input type="date">` envoie une date au format `AAAA-MM-JJ`. Il faut vérifier que la valeur reçue respecte ce format, et que la date existe vraiment (pas de 30 février). `checkdate(mois, jour, année)` fait la seconde vérification ; pour la première, on reconstruit la date avec `sprintf()` et on la compare à la saisie :

```php
<?php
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

`sprintf('%04d-%02d-%02d', 2026, 2, 5)` produit `2026-02-05` : chaque `%0Nd` écrit un entier sur `N` chiffres, complété par des zéros. Sans cette comparaison, une saisie comme `2026-11-10abc` serait acceptée, car `(int) '10abc'` vaut `10`.

```php
<?php
$date = $_POST['date'] ?? '';

if (!dateValide($date)) {
    $erreurs['date'] = 'La date n\'est pas valide.';
} elseif ($date > date('Y-m-d')) {
    $erreurs['date'] = 'La date ne peut pas être dans le futur.';
}
```

Au format `AAAA-MM-JJ`, deux dates se comparent directement comme des chaînes : l'ordre alphabétique est aussi l'ordre chronologique.

## 4. Afficher sans danger : `htmlspecialchars()`

### 4.1. Le problème

Reprenons le formulaire de recherche du fichier précédent, qui réaffiche la ville saisie. Un visiteur saisit à la place d'une ville :

```html
<script>alert('Piégé !')</script>
```

La page affiche alors `Recherche des élèves de <script>alert('Piégé !')</script>…`. Le navigateur ne voit pas du texte, mais une balise `<script>`, et **exécute** le code. Une boîte d'alerte n'est pas grave ; mais le même procédé permet d'exécuter n'importe quel JavaScript dans la page d'un autre utilisateur : lire ce qu'il saisit, le rediriger vers un faux site, agir à sa place. Il suffit que la valeur piégée soit enregistrée en base, puis affichée sur une page que d'autres consultent (un commentaire, un nom d'utilisateur…).

Cette attaque s'appelle le **XSS** (*Cross-Site Scripting*). Elle fait partie des failles les plus répandues sur le web.

### 4.2. La solution

`htmlspecialchars()` remplace les caractères qui ont un sens en HTML par leur écriture neutre, appelée **entité** :

| Caractère | Devient |
|---|---|
| `<` | `&lt;` |
| `>` | `&gt;` |
| `&` | `&amp;` |
| `"` | `&quot;` |
| `'` | `&#039;` |

```php
<?php
$ville = "<script>alert('Piégé !')</script>";
echo htmlspecialchars($ville);
// &lt;script&gt;alert(&#039;Piégé !&#039;)&lt;/script&gt;
```

Le navigateur affiche alors le texte `<script>alert('Piégé !')</script>` tel quel, sans l'exécuter.

L'échappement des guillemets compte aussi dans les attributs : sans lui, une valeur contenant `"` fermerait l'attribut `value="…"` et permettrait d'ajouter d'autres attributs à la balise. Le nom `N'Diaye` de la base `scholar` est un bon test : il doit s'afficher correctement, dans le texte comme dans un champ.

### 4.3. La règle

**Toute valeur qui ne vient pas de votre propre code passe par `htmlspecialchars()` au moment de l'afficher** : ce qui vient de `$_GET`, de `$_POST`, et plus tard de la base de données.

On n'échappe pas les données à leur arrivée, ni avant de les enregistrer : on les garde telles quelles, et on les échappe **au dernier moment**, à l'affichage dans le HTML.

Comme cette fonction s'écrit très souvent, on lui donne un raccourci, rangé dans le fichier de fonctions :

```php
<?php
function e(?string $texte): string
{
    return htmlspecialchars($texte ?? '');
}
```

```php
<input type="text" name="ville" value="<?= e($ville) ?>">
<p>Recherche des élèves de <?= e($ville) ?>…</p>
```

La fonction accepte `null` (une colonne vide de la base, par exemple) : `htmlspecialchars(null)` est déconseillé depuis PHP 8.1 et provoque un message `Deprecated`.

## 5. Rediriger le navigateur

### 5.1. `header('Location: …')`

La fonction `header()` ajoute une ligne aux **en-têtes** de la réponse HTTP. L'en-tête `Location` demande au navigateur de charger immédiatement une autre page :

```php
<?php
header('Location: merci.php');
exit;
```

`exit` arrête le script tout de suite. Sans lui, PHP continuerait d'exécuter la suite de la page, même si le navigateur ne l'affichera pas. **`header('Location: …')` est toujours suivi de `exit`.**

### 5.2. Avant tout affichage

Les en-têtes HTTP sont envoyés **avant** le contenu de la page. Dès que PHP a commencé à envoyer du HTML, il est trop tard pour en ajouter :

```
Warning: Cannot modify header information - headers already sent by (output started at …\page.php:3)
```

Le message indique le fichier et la ligne où l'affichage a commencé. Un simple espace ou une ligne vide avant `<?php` suffit à provoquer l'erreur.

Selon la configuration de PHP (réglage `output_buffering` de `php.ini`), cette erreur n'apparaît pas toujours sur votre poste, car PHP retient le début de la page avant de l'envoyer. Elle apparaîtra sur un serveur configuré autrement : respectez la règle dans tous les cas. C'est pour cela que tout le traitement d'un formulaire se place **en haut** du fichier, avant le moindre HTML.

### 5.3. Le schéma POST, redirection, GET

Après un formulaire `POST` réussi, si la page de résultat s'affiche directement, un `F5` du visiteur renvoie le formulaire : la note est enregistrée deux fois, la commande passée deux fois. On évite cela en **redirigeant** après chaque traitement réussi :

![Le schéma POST, redirection, GET](img/post-redirection-get.png "Le schéma POST, redirection, GET"){ style="display: block; margin: 0 auto" }

1. Le navigateur envoie le formulaire en `POST`.
2. PHP valide et traite les données, puis répond par une **redirection**.
3. Le navigateur charge la page indiquée, en `GET`.
4. Un `F5` recharge seulement cette dernière page, sans renvoyer le formulaire.

Ce schéma s'appelle **POST/Redirect/GET** (PRG). En cas d'erreur de validation, on ne redirige pas : on réaffiche le formulaire avec les erreurs, dans la même requête `POST`.

Pour afficher un message de confirmation après la redirection, le plus simple pour l'instant est un paramètre d'adresse :

```php
<?php
// Traitement réussi
header('Location: ajouter-note.php?succes=1');
exit;
```

```php
<?php if (isset($_GET['succes'])): ?>
    <p class="succes">La note a bien été enregistrée.</p>
<?php endif; ?>
```

Les sessions permettront plus tard de transmettre un message sans le faire apparaître dans l'adresse.

**Pratiquons !!** Rdv au fichier `exercices.md`, partie 02, niveaux 1 à 3.

---

© Vincent Chiofalo
