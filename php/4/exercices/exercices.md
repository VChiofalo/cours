# Partie IV : Exercices

Les fichiers de cette partie se placent dans le dossier `C:\wamp64\www\php-cours\4-pdo\`, avec un sous-dossier `A` et un sous-dossier `B` pour les pages isolées, et un dossier `site` pour le site Scholar.

Avant de commencer :

- la base `scholar` doit être importée sur votre serveur **MySQL** (et non MariaDB). Si vous l'avez modifiée pendant le cours de base de données, réimportez `scholar.sql` pour repartir des données d'origine ;
- relevez le port de MySQL dans WampServer (`3306` ou `3308`).

Les exercices modifient la base. Pour revenir à l'état de départ à tout moment, supprimez la base dans phpMyAdmin et réimportez `scholar.sql`.

---

## Partie A : Se connecter à MySQL et lire des données

### Niveau 1

#### Exercice A.1 : Tester la connexion

Créez la page `A/connexion.php`.

1. Connectez-vous à la base `scholar` avec PDO et les trois options du cours, à l'intérieur d'un `try … catch`.
2. Si la connexion réussit, affichez `Connexion réussie à MySQL 8.x.x`, avec la version obtenue par la requête `SELECT VERSION()`.
3. Provoquez les erreurs suivantes, l'une après l'autre, en affichant temporairement `$e->getMessage()` dans le `catch`. Recopiez chaque message dans un fichier `notes.txt` :
   - un mot de passe incorrect ;
   - le port de MariaDB à la place de celui de MySQL (ou un port où rien ne répond, comme `3399`) ;
   - le nom de base `scolar` au lieu de `scholar`.
4. Remettez les bonnes valeurs. Dans le `catch`, remplacez l'affichage du message par une phrase destinée au visiteur, et envoyez le code HTTP 500.

#### Exercice A.2 : Les départements

Créez la page `A/departements.php`, qui affiche :

- la liste des départements dans une liste `<ul>`, par ordre alphabétique ;
- sous la liste : `5 départements, 8 matières, 42 élèves.`, chaque nombre étant obtenu par une requête `COUNT(*)` et `fetchColumn()`.

### Niveau 2

#### Exercice A.3 : Matières et inscriptions

Créez la page `A/matieres.php`, avec deux tableaux HTML :

1. toutes les matières avec le nom de leur département, triées par département puis par matière ;
2. pour chaque département, le nombre d'élèves inscrits, du plus grand au plus petit. Physique, qui n'a aucun inscrit, doit apparaître avec `0`.

Chaque tableau est produit par **une seule** requête.

#### Exercice A.4 : Le site passe à la base de données

1. Copiez le site de l'exercice C de la partie III dans le dossier `4-pdo/site`. Si votre site n'est pas terminé, demandez la version de départ à votre enseignant.
2. Mettez à jour `BASE_URL`, et ajoutez dans `config.php` les constantes de connexion du cours.
3. Créez `includes/db.php`, qui crée la connexion `$pdo`. En cas d'échec, il affiche un message pour le visiteur, avec le code HTTP 500, et arrête le script.
4. Modifiez les pages suivantes pour qu'elles lisent leurs données dans la base, et non plus dans `donnees.php` :
   - `index.php` : les trois nombres de l'accueil ;
   - `matieres.php` : les matières regroupées par département ;
   - `eleves.php` : la liste des élèves. La pagination et le tri de la partie III restent faits en PHP pour l'instant.

Les autres pages continuent d'utiliser `donnees.php` : elles seront converties dans les parties B et C. Les 42 élèves de la base apparaissent maintenant dans la liste.

### Niveau 3

#### Exercice A.5 : Le problème N+1

Créez la page `A/dernieres-notes.php`, qui affiche les 20 notes les plus récentes dans un tableau : prénom et nom de l'élève, matière, note, date.

1. Écrivez une première version avec une requête pour les 20 notes, puis, **dans la boucle**, une requête pour l'élève et une requête pour la matière de chaque note. Comptez les requêtes envoyées dans une variable `$nombreRequetes`, et affichez ce nombre sous le tableau.
2. Écrivez une seconde version, `A/dernieres-notes-jointure.php`, qui obtient le même tableau avec **une seule** requête. Affichez aussi le nombre de requêtes.

#### Exercice A.6 : Statistiques

Créez la page `A/statistiques.php`, qui affiche :

1. le nombre total de notes et la moyenne de toutes les notes, au format `14,58 / 20` ;
2. un tableau par matière : nom de la matière, nombre de notes, moyenne, note la plus basse, note la plus haute ;
3. les 5 élèves qui ont la meilleure moyenne (`average_grade`), sans les élèves qui n'ont pas de moyenne ;
4. le nombre d'élèves par ville.

Toutes les valeurs sont calculées par MySQL. PHP ne fait que les mettre en forme.

---

## Partie B : Requêtes préparées et injection SQL

### Niveau 1

#### Exercice B.1 : Une faille d'injection SQL

Créez la page `B/faille.php` et copiez-y ce code, qui contient volontairement une faille :

```php
<?php
require_once __DIR__ . '/../site/includes/config.php';
require_once __DIR__ . '/../site/includes/db.php';

$nom = $_GET['nom'] ?? '';
$eleves = [];
$erreur = '';

if ($nom !== '') {
    $sql = "SELECT first_name, last_name FROM student WHERE last_name LIKE '%$nom%' ORDER BY last_name";
    try {
        $eleves = $pdo->query($sql)->fetchAll();
    } catch (PDOException $e) {
        $erreur = $e->getMessage();
    }
}
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Recherche (version avec faille)</title>
</head>
<body>
    <form method="get">
        <label for="nom">Nom</label>
        <input type="text" id="nom" name="nom" value="<?= htmlspecialchars($nom) ?>">
        <button type="submit">Rechercher</button>
    </form>

    <p>Requête envoyée : <code><?= htmlspecialchars($sql ?? '') ?></code></p>

    <?php if ($erreur !== ''): ?>
        <p>Erreur SQL : <?= htmlspecialchars($erreur) ?></p>
    <?php endif; ?>

    <ul>
        <?php foreach ($eleves as $eleve): ?>
            <li><?= htmlspecialchars($eleve['first_name'] ?? '') ?> <?= htmlspecialchars($eleve['last_name'] ?? '') ?></li>
        <?php endforeach; ?>
    </ul>
</body>
</html>
```

La page affiche la requête envoyée à MySQL, pour vous permettre de l'observer. Saisissez successivement dans le champ, et observez à chaque fois la requête et le résultat :

1. `Lemoine`
2. `N'Diaye`
3. `x' OR 1=1 OR '`
4. `x' UNION SELECT email, phone_number FROM student -- ` (avec un espace après les deux tirets)

Créez ensuite `B/faille-corrigee.php`, une copie de la page qui utilise une requête préparée, et refaites les quatre essais.

#### Exercice B.2 : La fiche d'un élève

Dans le site, modifiez `eleve.php` pour que l'élève soit lu dans la base avec une requête préparée. Un identifiant invalide ou inconnu affiche toujours la page 404. Vérifiez avec `eleve.php?id=41`, `eleve.php?id=999`, `eleve.php?id=abc` et `eleve.php?id=13 OR 1=1`.

### Niveau 2

#### Exercice B.3 : La recherche

Dans le site, modifiez `recherche.php` pour que la recherche soit faite par MySQL :

- la liste déroulante des villes est remplie par une requête `SELECT DISTINCT` ;
- les deux critères facultatifs (texte dans le prénom ou le nom, ville) construisent la requête comme dans le cours (IV.B, partie 3.4) ;
- toutes les valeurs du visiteur passent par des marqueurs.

Vérifiez que `sebastien` trouve Sébastien Vidal, et que `N'Diaye` trouve Ibrahima N'Diaye.

#### Exercice B.4 : Une fiche élève complète

Complétez `eleve.php` avec trois nouvelles sections :

1. **Départements** : les départements de l'élève et leur date d'inscription, au format `01/09/2025` ;
2. **Notes** : toutes les notes de l'élève, de la plus récente à la plus ancienne, avec la matière, la note et la date ;
3. **Moyennes par matière** : pour chaque matière, le nombre de notes et la moyenne de l'élève.

Chaque section affiche un message adapté quand elle est vide (Sébastien Vidal n'a ni département ni note). Dans les tableaux, chaque matière est un lien vers sa page.

Modifiez aussi `matiere.php` pour qu'il lise la base : la matière et son département, les autres matières du département, et la liste des élèves qui ont au moins une note dans cette matière, avec leur moyenne dans cette matière.

### Niveau 3

#### Exercice B.5 : Pagination et tri par MySQL

Modifiez `eleves.php` pour que MySQL fasse la pagination et le tri, sur les 42 élèves :

- 10 élèves par page ; le nombre de pages est calculé à partir d'un `COUNT(*)` ;
- `LIMIT` et `OFFSET` reçoivent des marqueurs, liés avec `bindValue()` et `PDO::PARAM_INT` ;
- le tri garde la liste blanche de la partie III, et la colonne choisie est écrite dans le `ORDER BY`. En cas d'égalité, les élèves sont départagés par nom puis par prénom ;
- l'ordre décroissant est traité par `DESC` dans la requête, et non plus par `array_reverse()`.

#### Exercice B.6 : Plus de SQL dans les pages

Créez le fichier `includes/requetes.php`, et déplacez-y **toutes** les requêtes du site sous forme de fonctions qui reçoivent `$pdo` en premier paramètre. Par exemple :

```php
function trouverEleve(PDO $pdo, int $id): ?array
function compterEleves(PDO $pdo): int
function listerEleves(PDO $pdo, string $tri, string $ordre, int $limite, int $debut): array
function rechercherEleves(PDO $pdo, string $q, string $ville): array
```

À la fin, aucune page du site ne contient de requête SQL, et le fichier `donnees.php` n'est plus utilisé que par `admin/ajouter-note.php`.

---

## Partie C : Écrire dans la base, gérer les erreurs SQL, utiliser les transactions

### Niveau 1

#### Exercice C.1 : Ajouter une note

Modifiez `admin/ajouter-note.php` :

- les listes des élèves et des matières sont lues dans la base, triées par nom ;
- l'existence de l'élève et de la matière est vérifiée par des requêtes ;
- si tout est correct, la note est insérée, puis la page redirige vers `admin/ajouter-note.php?note=…`, avec l'identifiant de la nouvelle note ;
- le message de succès devient `La note n° 105 a bien été enregistrée.`, avec un lien vers la fiche de l'élève.

Supprimez ensuite `includes/donnees.php`. Vérifiez la nouvelle note dans phpMyAdmin et sur la fiche de l'élève.

#### Exercice C.2 : Modifier un élève

Créez la page `admin/modifier-eleve.php?id=…`, avec un formulaire prérempli pour modifier l'email, le téléphone et la ville d'un élève :

| Champ | Règles |
|---|---|
| Email | Facultatif ; s'il est rempli, adresse valide. Vide, il est enregistré à `NULL` |
| Téléphone | Facultatif ; s'il est rempli, 10 chiffres commençant par `0`. Vide, il est enregistré à `NULL` |
| Ville | Obligatoire, 50 caractères au plus |

Après l'enregistrement, la page redirige vers la fiche de l'élève, qui affiche `Les informations ont été mises à jour.`. Ajoutez sur la fiche un lien `Modifier`. Un identifiant inconnu affiche la page 404.

Pour le téléphone, le motif `'/^0[0-9]{9}$/'` de `preg_match()` signifie : un `0` en début de chaîne, puis exactement 9 chiffres, puis la fin de la chaîne.

### Niveau 2

#### Exercice C.3 : Inscrire un élève dans un département

Créez la page `admin/inscrire.php`, avec un formulaire : élève et département (listes lues dans la base), date d'inscription (par défaut, la date du jour).

- Si l'élève est déjà inscrit dans ce département, le formulaire affiche `Cet élève est déjà inscrit dans ce département.`. Vérifiez-le d'abord par une requête ; puis interceptez aussi l'erreur `1062`.
- Pour tester l'interception seule, mettez la vérification préalable en commentaire et inscrivez Claire Lemoine (n° 3) en Mathématiques, où elle est déjà inscrite.
- En cas de succès, la page redirige vers la fiche de l'élève.

Ajoutez le lien de cette page au menu.

#### Exercice C.4 : Supprimer

1. Sur la fiche d'un élève, ajoutez à chaque note un bouton `Supprimer`, dans un petit formulaire `POST` vers `admin/supprimer-note.php`. Cette page supprime la note, puis redirige vers la fiche de l'élève avec le message `La note a été supprimée.`. Une note inexistante affiche la page 404.
2. Ajoutez sur la fiche un bouton `Supprimer l'élève`, qui mène à `admin/supprimer-eleve.php?id=…`. Cette page affiche d'abord une confirmation : `Supprimer Claire Lemoine ? Ses 5 notes et ses 2 inscriptions seront aussi supprimées.`, avec un bouton de confirmation (formulaire `POST`) et un lien d'annulation. Après la suppression, elle redirige vers la liste des élèves avec le message `L'élève a été supprimé.`.

Vérifiez dans phpMyAdmin que les notes et les inscriptions de l'élève supprimé ont disparu.

### Niveau 3

#### Exercice C.5 : Une moyenne toujours à jour

La colonne `average_grade` doit rester égale à la moyenne des notes de l'élève, arrondie à 2 décimales.

1. Écrivez une fonction `mettreAJourMoyenne(PDO $pdo, int $idEleve): void`, qui recalcule la moyenne dans la base.
2. Dans `ajouter-note.php` et `supprimer-note.php`, l'écriture de la note et la mise à jour de la moyenne se font dans une **transaction**.
3. Vérifiez qu'un élève dont on supprime la dernière note retrouve une moyenne `NULL`.
4. Pour vérifier le `rollBack()`, faites volontairement une faute dans le nom d'une colonne de la requête de mise à jour, puis ajoutez une note : une erreur s'affiche, et la note ne doit **pas** apparaître dans la table `note`. Corrigez ensuite la requête.

#### Exercice C.6 : Créer un élève et l'inscrire

Créez la page `admin/ajouter-eleve.php`, avec un formulaire : prénom, nom, date de naissance, email (facultatif), téléphone (facultatif), ville, département.

- Les règles de validation sont celles des exercices précédents ; le prénom et le nom sont obligatoires (50 caractères au plus), la date de naissance est valide et dans le passé.
- L'élève et son inscription dans le département sont créés dans **une seule transaction**.
- Après la création, la page redirige vers la fiche du nouvel élève.
- Pour vérifier la transaction, remplacez dans l'inspecteur la valeur d'un département par `99`, puis envoyez le formulaire. L'inscription échoue (erreur `1452`), le formulaire affiche `Ce département n'existe pas.`, et **aucun** élève n'est créé : vérifiez le nombre d'élèves avant et après.
