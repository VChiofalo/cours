# `GET`, `POST` et paramètres d'URL

Jusqu'ici, vos pages affichaient des données écrites dans le code. Un site doit aussi **recevoir** des informations du visiteur : quel élève afficher, quel mot rechercher, quelle note enregistrer. Le navigateur peut les transmettre de deux façons : dans l'adresse de la page, ou dans le corps de la requête.

## 1. Les paramètres d'URL

### 1.1. La chaîne de requête

Une adresse peut se terminer par des **paramètres**, placés après un point d'interrogation :

```
http://localhost/php-cours/3-formulaires/eleve.php?id=13&onglet=notes
```

- `?` sépare le chemin de la page des paramètres ;
- chaque paramètre s'écrit `nom=valeur` ;
- `&` sépare deux paramètres.

Cette partie de l'adresse s'appelle la **chaîne de requête** (*query string*).

### 1.2. Les lire en PHP : `$_GET`

PHP range automatiquement ces paramètres dans un tableau associatif, **`$_GET`**. Les noms des paramètres deviennent les clés :

![Les paramètres de l'adresse et le tableau $_GET](img/url-parametres.png "Les paramètres de l'adresse et le tableau $_GET"){ style="display: block; margin: 0 auto" }

```php
<?php
// eleve.php?id=13&onglet=notes
echo $_GET['id'];       // 13
echo $_GET['onglet'];   // notes
```

`$_GET` est une **superglobale** : un tableau fourni par PHP, disponible partout, même à l'intérieur de vos fonctions. Son nom commence par `$_` et s'écrit en majuscules.

Deux points sont essentiels :

- **Les valeurs sont toujours des chaînes.** `$_GET['id']` vaut `'13'`, pas `13`. Comparer avec `=== 13` donne `false` : il faut convertir.
- **Un paramètre peut être absent.** Le visiteur peut taper l'adresse `eleve.php` sans rien après. Lire `$_GET['id']` provoque alors `Warning: Undefined array key "id"`. On utilise donc `??` :

```php
<?php
$id = $_GET['id'] ?? null;
$onglet = $_GET['onglet'] ?? 'infos';
```

### 1.3. Créer des liens avec paramètres

Les paramètres servent surtout à construire des liens. Une liste d'élèves peut pointer vers une seule page `eleve.php`, qui affiche l'élève demandé :

```php
<ul>
    <?php foreach ($eleves as $eleve): ?>
        <li>
            <a href="eleve.php?id=<?= $eleve['student_id'] ?>">
                <?= $eleve['first_name'] ?> <?= $eleve['last_name'] ?>
            </a>
        </li>
    <?php endforeach; ?>
</ul>
```

Une seule page `eleve.php` suffit pour tous les élèves, présents et futurs. C'est le principe de toutes les pages de détail d'un site.

### 1.4. Les caractères spéciaux dans l'adresse

Une adresse ne peut pas contenir n'importe quel caractère. Les espaces, les accents, `&`, `?` ou `=` doivent être **encodés** :

```php
<?php
echo urlencode('Saint-Étienne');   // Saint-%C3%89tienne
```

```php
<a href="recherche.php?ville=<?= urlencode($ville) ?>">Élèves de <?= $ville ?></a>
```

Quand une adresse a plusieurs paramètres, `http_build_query()` construit toute la chaîne de requête à partir d'un tableau, en encodant chaque valeur :

```php
<?php
$parametres = ['ville' => 'Saint-Étienne', 'page' => 2];
echo 'recherche.php?' . http_build_query($parametres);
// recherche.php?ville=Saint-%C3%89tienne&page=2
```

PHP décode les valeurs à l'arrivée : `$_GET['ville']` contient bien `Saint-Étienne`.

## 2. Les formulaires

### 2.1. Rappel : ce qu'envoie un formulaire

Vous connaissez les formulaires HTML. Trois attributs décident de ce qui est envoyé, et où :

```html
<form action="recherche.php" method="get">
    <label for="ville">Ville</label>
    <input type="text" id="ville" name="ville">
    <button type="submit">Rechercher</button>
</form>
```

| Attribut | Rôle |
|---|---|
| `action` | La page qui reçoit les données. Sans `action`, c'est la page en cours |
| `method` | `get` ou `post` : la façon d'envoyer les données |
| `name` (sur chaque champ) | Le nom sous lequel la valeur arrive en PHP |

**Un champ sans attribut `name` n'est pas envoyé.** L'attribut `id` sert au `<label>` et au CSS, pas à PHP. C'est la première chose à vérifier quand une valeur « n'arrive pas ».

### 2.2. Un formulaire en `GET`

Avec `method="get"`, le navigateur ajoute les champs à l'adresse, exactement comme des paramètres d'URL. Le formulaire ci-dessus produit l'adresse `recherche.php?ville=Lyon`, et PHP lit la valeur dans `$_GET['ville']`.

Une même page peut afficher le formulaire **et** traiter sa réponse. Sans attribut `action`, le formulaire s'envoie à la page en cours :

```php
<?php
$ville = $_GET['ville'] ?? '';
?>
<form method="get">
    <label for="ville">Ville</label>
    <input type="text" id="ville" name="ville" value="<?= $ville ?>">
    <button type="submit">Rechercher</button>
</form>

<?php if ($ville !== ''): ?>
    <p>Recherche des élèves de <?= $ville ?>…</p>
<?php endif; ?>
```

Au premier affichage, `$_GET['ville']` n'existe pas : `$ville` vaut `''` et seul le formulaire s'affiche. Après l'envoi, la page affiche aussi le résultat, et l'attribut `value` garde la saisie dans le champ.

> Cet exemple a un défaut de sécurité : la valeur saisie est réaffichée telle quelle dans la page. Il sera corrigé avec `htmlspecialchars()` qui sera vu plus tard.

### 2.3. Un formulaire en `POST`

Avec `method="post"`, les données sont envoyées dans le **corps** de la requête HTTP, et non dans l'adresse. PHP les range dans une autre superglobale, **`$_POST`** :

```php
<form method="post">
    <label for="note">Note</label>
    <input type="text" id="note" name="note">
    <button type="submit">Enregistrer</button>
</form>
```

```php
<?php
$note = $_POST['note'] ?? '';
```

Pour savoir si la page est affichée pour la première fois ou si le formulaire vient d'être envoyé, on teste la **méthode** de la requête :

```php
<?php
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // Le formulaire vient d'être envoyé : on traite les données
}
```

`$_SERVER` est une autre superglobale, qui contient des informations sur la requête et sur le serveur.

### 2.4. `GET` ou `POST` ?

| | `GET` | `POST` |
|---|---|---|
| Où sont les données | Dans l'adresse | Dans le corps de la requête |
| Visibles dans l'historique, les marque-pages, les journaux du serveur | Oui | Non |
| On peut partager le lien du résultat | Oui | Non |
| Actualiser la page (`F5`) | Sans conséquence | Le navigateur propose de **renvoyer** les données |
| Usage | **Lire** : rechercher, filtrer, trier, paginer, afficher un élément | **Modifier** : créer, modifier, supprimer, se connecter |

La règle : **`GET` pour consulter, `POST` pour agir.** Un formulaire qui enregistre une note, crée un compte ou envoie un mot de passe utilise toujours `POST`.

`POST` ne rend pas les données secrètes pour autant : elles circulent en clair sur le réseau, sauf avec `https`, et le visiteur peut les voir et les modifier dans les outils de développement de son navigateur.

## 3. Ce qu'envoient les différents champs

| Champ | Ce qui arrive en PHP |
|---|---|
| `<input type="text">`, `email`, `password`, `<textarea>` | Le texte saisi, éventuellement une chaîne vide `''` |
| `<input type="number">`, `date` | Une **chaîne** : `'15'`, `'2026-11-18'`, ou `''` si le champ est vide |
| `<select>` | L'attribut `value` de l'option choisie, pas le texte affiché |
| `<input type="radio">` | Le `value` du bouton coché. **Rien du tout** si aucun n'est coché |
| `<input type="checkbox">` | Son `value` (ou `'on'` sans `value`) si la case est cochée. **Rien du tout** si elle ne l'est pas |

Une case à cocher non cochée n'est pas envoyée : la clé n'existe pas dans `$_POST`. On teste donc sa présence avec `isset()` :

```php
<input type="checkbox" id="reglement" name="reglement" value="1">
<label for="reglement">J'accepte le règlement</label>
```

```php
<?php
$reglementAccepte = isset($_POST['reglement']);
```

### 3.1. Plusieurs valeurs pour un même nom

Pour une série de cases à cocher, on ajoute `[]` à la fin du nom. PHP range alors les valeurs cochées dans un **tableau** :

```php
<p>Matières suivies :</p>
<input type="checkbox" id="m1" name="matieres[]" value="1"> <label for="m1">Programmation</label>
<input type="checkbox" id="m2" name="matieres[]" value="2"> <label for="m2">Réseaux</label>
<input type="checkbox" id="m3" name="matieres[]" value="3"> <label for="m3">Algèbre</label>
```

```php
<?php
$matieres = $_POST['matieres'] ?? [];   // par exemple ['1', '3']

foreach ($matieres as $idMatiere) {
    echo "Matière n° $idMatiere<br>";
}
```

Si aucune case n'est cochée, la clé n'existe pas : `?? []` donne un tableau vide, et la boucle ne fait rien.

## 4. Voir ce qui arrive

Quand un formulaire ne se comporte pas comme prévu, commencez par regarder ce que PHP a réellement reçu :

```php
<pre><?php var_dump($_POST); ?></pre>
```

Le navigateur montre aussi ce qu'il envoie : outils de développement (`F12`), onglet **Réseau**, puis cliquez sur la requête. Les données d'un formulaire `POST` apparaissent dans l'onglet **Charge utile** (*Payload*) ou **Requête**, selon le navigateur.

**Pratiquons !!** Rdv au fichier `exercices.md`, partie 01, niveaux 1 à 3.

---

© Vincent Chiofalo
