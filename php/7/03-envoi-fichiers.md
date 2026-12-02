# L'envoi de fichiers

Cette partie est un **bonus**. Elle montre comment recevoir un fichier envoyé par un formulaire, une photo par exemple, et le ranger sur le serveur sans ouvrir de faille.

## 1. Le formulaire

Un formulaire qui envoie un fichier a deux particularités :

```html
<form method="post" enctype="multipart/form-data">
    <label for="photo">Photo</label>
    <input type="file" id="photo" name="photo" accept="image/jpeg, image/png, image/webp">
    <button type="submit">Envoyer</button>
</form>
```

- la méthode est obligatoirement `post` ;
- l'attribut **`enctype="multipart/form-data"`** est indispensable. Sans lui, le navigateur n'envoie que le **nom** du fichier, et pas son contenu ;
- l'attribut `accept` filtre les fichiers proposés par la fenêtre de choix. C'est un confort, pas une protection : rien n'empêche d'envoyer un autre type de fichier.

## 2. Ce que reçoit PHP : `$_FILES`

Les fichiers envoyés n'arrivent pas dans `$_POST`, mais dans une autre superglobale, **`$_FILES`**. Pour le champ `photo` :

```php
<?php
// var_dump($_FILES['photo']) après l'envoi de vacances.jpg
[
    'name' => 'vacances.jpg',                      // nom du fichier chez le visiteur
    'full_path' => 'vacances.jpg',
    'type' => 'image/jpeg',                        // type annoncé par le navigateur
    'tmp_name' => 'C:\wamp64\tmp\php3A2F.tmp',     // copie temporaire sur le serveur
    'error' => 0,                                  // code d'erreur (0 = aucune)
    'size' => 245831,                              // taille en octets
]
```

PHP a déjà reçu le fichier et l'a rangé dans un **fichier temporaire**, `tmp_name`. Ce fichier est supprimé automatiquement à la fin du script : si le programme ne le déplace pas, il est perdu.

![Le trajet d'un fichier envoyé](img/envoi-fichier.png "Le trajet d'un fichier envoyé"){ style="display: block; margin: 0 auto" }

## 3. Les vérifications

Comme toute donnée reçue, un fichier envoyé peut contenir n'importe quoi. Seuls deux éléments de `$_FILES` sont fiables, parce qu'ils sont calculés par PHP : `error` et `size`. Le nom et le type viennent du navigateur, et le visiteur peut les choisir.

### 3.1. L'erreur

| Constante | Valeur | Signification |
|---|---|---|
| `UPLOAD_ERR_OK` | 0 | Aucune erreur |
| `UPLOAD_ERR_INI_SIZE` | 1 | Fichier plus gros que `upload_max_filesize` (`php.ini`) |
| `UPLOAD_ERR_FORM_SIZE` | 2 | Fichier plus gros que la limite indiquée dans le formulaire |
| `UPLOAD_ERR_PARTIAL` | 3 | Fichier reçu en partie seulement |
| `UPLOAD_ERR_NO_FILE` | 4 | Aucun fichier choisi |

```php
<?php
$fichier = $_FILES['photo'] ?? null;

if ($fichier === null || $fichier['error'] === UPLOAD_ERR_NO_FILE) {
    $erreur = 'Choisissez un fichier.';
} elseif ($fichier['error'] !== UPLOAD_ERR_OK) {
    $erreur = "L'envoi du fichier a échoué.";
}
```

Deux réglages de `php.ini` limitent la taille des envois : `upload_max_filesize` (taille d'un fichier) et `post_max_size` (taille totale de la requête). Si un envoi dépasse `post_max_size`, PHP ne remplit ni `$_FILES` ni `$_POST` : la page reçoit un formulaire vide. Le test `$fichier === null` couvre ce cas.

### 3.2. La taille

```php
<?php
const TAILLE_MAX = 2 * 1024 * 1024;   // 2 Mo

if ($fichier['size'] > TAILLE_MAX) {
    $erreur = 'Le fichier ne doit pas dépasser 2 Mo.';
}
```

### 3.3. Le type réel du fichier

Le type annoncé (`$fichier['type']`) et l'extension du nom (`.jpg`) sont choisis par le navigateur, donc par le visiteur : un fichier `virus.php` renommé `photo.jpg` les passerait tous les deux. Le type réel se détermine en lisant **le contenu** du fichier, avec l'extension `fileinfo` de PHP :

```php
<?php
const TYPES_AUTORISES = [
    'image/jpeg' => 'jpg',
    'image/png' => 'png',
    'image/webp' => 'webp',
];

$typeReel = (new finfo(FILEINFO_MIME_TYPE))->file($fichier['tmp_name']);

if (!array_key_exists($typeReel, TYPES_AUTORISES)) {
    $erreur = 'Seules les images JPEG, PNG et WebP sont acceptées.';
}
```

`finfo` examine les premiers octets du fichier, qui indiquent son format réel. Le tableau `TYPES_AUTORISES` est une liste blanche : il associe chaque type accepté à l'extension que le fichier recevra. Avec WampServer, vérifiez que l'extension `fileinfo` est activée (menu **PHP > Extensions PHP**).

## 4. Ranger le fichier

### 4.1. Un nouveau nom

On ne garde **jamais** le nom choisi par le visiteur : il peut contenir des caractères interdits, des `../` pour sortir du dossier, une double extension (`photo.php.jpg`), ou écraser le fichier d'un autre utilisateur. On génère un nom aléatoire, avec l'extension qui correspond au **type réel** :

```php
<?php
$nom = bin2hex(random_bytes(16)) . '.' . TYPES_AUTORISES[$typeReel];
// par exemple : 9f86d081884c7d659a2feaa0c55ad015.jpg
```

`random_bytes(16)` produit 16 octets aléatoires, et `bin2hex()` les écrit en 32 caractères hexadécimaux. Deux fichiers ne peuvent pas recevoir le même nom.

### 4.2. `move_uploaded_file()`

```php
<?php
$dossier = __DIR__ . '/uploads/eleves/';

if (!move_uploaded_file($fichier['tmp_name'], $dossier . $nom)) {
    $erreur = "Le fichier n'a pas pu être enregistré.";
}
```

`move_uploaded_file()` déplace le fichier temporaire vers son emplacement définitif. Elle vérifie au passage que le fichier vient bien d'un envoi de formulaire. Le dossier de destination doit exister.

### 4.3. Enregistrer le chemin, pas le fichier

La base de données ne contient pas l'image : seulement son **nom**, dans une colonne `VARCHAR`. Pour la photo d'un élève, on ajoute une colonne à la table `student` :

```sql
ALTER TABLE student ADD COLUMN photo VARCHAR(255) NULL;
```

```php
<?php
$requete = $this->pdo->prepare('UPDATE student SET photo = ? WHERE student_id = ?');
$requete->execute([$nom, $id]);
```

À l'affichage, on reconstruit l'adresse de l'image :

```php
<?php if ($eleve->photo !== null): ?>
    <img src="<?= BASE_URL ?>uploads/eleves/<?= e($eleve->photo) ?>" alt="Photo de <?= e($eleve->nomComplet()) ?>">
<?php endif; ?>
```

### 4.4. Supprimer un fichier

Quand une photo est remplacée, ou quand l'élève est supprimé, l'ancien fichier doit être supprimé du disque avec `unlink()`. La base ne le fera pas : un `ON DELETE CASCADE` supprime des lignes, jamais des fichiers.

```php
<?php
$ancien = $dossier . $ancienNom;
if ($ancienNom !== null && is_file($ancien)) {
    unlink($ancien);
}
```

## 5. Protéger le dossier des envois

Même avec toutes ces vérifications, on prend une dernière précaution : le dossier `uploads/` ne doit **jamais** pouvoir exécuter de PHP. Sous Apache, un fichier `.htaccess` dans ce dossier refuse l'accès à tout, puis l'autorise seulement pour les images :

```
Require all denied

<FilesMatch "\.(jpe?g|png|webp)$">
    Require all granted
</FilesMatch>
```

Si un fichier PHP parvenait malgré tout dans ce dossier, son adresse répondrait 403 au lieu de l'exécuter.

## 6. Récapitulatif

| Règle | Pourquoi |
|---|---|
| `enctype="multipart/form-data"` | Sinon le fichier n'est pas envoyé |
| Vérifier `error` et `size` | Ce sont les seules valeurs calculées par PHP |
| Type réel avec `finfo`, comparé à une liste blanche | Le type annoncé et l'extension sont choisis par le visiteur |
| Nom aléatoire et extension déduite du type réel | Le nom d'origine peut être dangereux ou déjà pris |
| `move_uploaded_file()` | Garantit que le fichier vient d'un envoi |
| Seul le nom est en base | La base stocke des données, le disque des fichiers |
| Supprimer les fichiers devenus inutiles | Les cascades ne suppriment pas les fichiers |
| Dossier d'envoi sans exécution de PHP | Dernière barrière si une vérification a été oubliée |

**Pratiquons !!** Rdv au fichier `exercices.md`, partie C, niveaux 1 à 3.

---

© Vincent Chiofalo