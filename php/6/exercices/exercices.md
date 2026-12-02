# Exercices

Les fichiers de cette partie se placent dans le dossier `C:\wamp64\www\php-cours\6-poo\`, avec un sous-dossier `A` pour les classes isolées, et un dossier `site` pour le site Scholar.

Dans le dossier `A`, chaque classe est rangée dans son propre fichier, dans un sous-dossier `A/classes/`, et les pages de test l'incluent avec `require_once`.

---

## Partie A : Classes et objets

### Niveau 1

#### Exercice A.1 : La classe `Matiere`

1. Créez la classe `Matiere`, avec trois propriétés publiques : `id` (entier), `nom` et `departement` (chaînes).
2. Dans la page `A/matieres.php`, créez trois objets `Matiere` **sans constructeur**, en remplissant leurs propriétés une par une : Algèbre (n° 3, Mathématiques), Génétique (n° 6, Biologie), Programmation (n° 1, Informatique).
3. Ajoutez à la classe une méthode `libelle()` qui renvoie par exemple `Algèbre (Mathématiques)`, et affichez le libellé des trois matières dans une liste.
4. Affichez l'un des objets avec `var_dump()`.

#### Exercice A.2 : La classe `Eleve`

1. Créez la classe `Eleve`, avec un constructeur qui utilise la promotion des propriétés : `id`, `prenom`, `nom`, `dateNaissance`, `ville`, et `moyenne` (`?float`, `null` par défaut).
2. Ajoutez trois méthodes :
   - `nomComplet()` : `Claire LEMOINE` ;
   - `estAdmis()` : `true` si la moyenne est d'au moins 10, `false` sinon ou sans moyenne ;
   - `moyenneAffichee()` : `17,10 / 20`, ou `—` sans moyenne.
3. Dans la page `A/eleves.php`, rangez dans un tableau quatre objets `Eleve` : Claire Lemoine (n° 3, née le 2002-05-08, Lyon, 17.10), David Berger (n° 4, 2001-04-05, Rennes, 9.75), Sébastien Vidal (n° 37, 1999-02-02, Lyon, sans moyenne), Ibrahima N'Diaye (n° 41, 2002-02-13, Paris, 13.75).
4. Affichez-les dans un tableau HTML avec les colonnes : Nom complet, Ville, Moyenne, Admis.

### Niveau 2

#### Exercice A.3 : Une note toujours valide

Créez la classe `Note`, avec trois propriétés **privées** : `valeur` (`float`), `matiere` (`string`) et `date` (`string`, au format `AAAA-MM-JJ`).

- Le constructeur reçoit les trois valeurs, et les range en passant par des mutateurs (`setValeur()`, `setDate()`).
- `setValeur()` lance une `InvalidArgumentException` si la valeur n'est pas comprise entre `Note::MIN` et `Note::MAX`, deux constantes de la classe qui valent 0 et 20.
- `setDate()` lance une `InvalidArgumentException` si la date n'est pas valide (réutilisez votre fonction `dateValide()`, en l'incluant dans le fichier de la classe ou dans la page).
- Des accesseurs `getValeur()`, `getMatiere()` et `getDate()` permettent de lire les trois valeurs.

Dans la page `A/notes.php`, essayez de créer des notes avec les valeurs `15.5`, `-3`, `25`, `20`, et une note de 12 à la date `2026-02-30`. Chaque création est placée dans un `try … catch` qui affiche soit `Note créée : 15,5`, soit le message de l'exception.

#### Exercice A.4 : Le bulletin d'un élève

Créez la classe `Bulletin`. Un bulletin est construit à partir d'un objet `Eleve` (exercice A.2), et contient une liste d'objets `Note` (exercice A.3), vide au départ, dans une propriété privée.

Méthodes à écrire :

| Méthode | Rôle |
|---|---|
| `ajouterNote(Note $note): void` | Ajoute une note au bulletin |
| `getEleve(): Eleve` | Renvoie l'élève |
| `nombreNotes(): int` | Nombre de notes |
| `moyenne(): ?float` | Moyenne de toutes les notes, arrondie à 2 décimales ; `null` sans note |
| `meilleureNote(): ?Note` | La note la plus haute ; `null` sans note |
| `moyennesParMatiere(): array` | Tableau associatif : nom de la matière ⇒ moyenne dans cette matière |

Dans la page `A/bulletin.php`, créez le bulletin de Claire Lemoine avec ses cinq notes : Algèbre 16 (2024-11-12), Calcul différentiel 16 (2025-02-24), Algèbre 18 (2026-01-13), Programmation 18 (2026-03-22), Réseaux 17.5 (2026-05-30). Affichez son nom, le nombre de notes, la moyenne, la meilleure note avec sa matière et sa date, et le tableau des moyennes par matière.

Créez aussi le bulletin de Sébastien Vidal, sans aucune note, et vérifiez que la page l'affiche sans erreur.

### Niveau 3

#### Exercice A.5 : Fabriquer des objets avec des méthodes statiques

1. Ajoutez à la classe `Note` une méthode statique `depuisSaisie(string $saisie, string $matiere, string $date): Note`, qui accepte une note saisie avec une virgule (`'14,5'`) ou entourée d'espaces, et lance une `InvalidArgumentException` si la saisie n'est pas un nombre (`'abc'`, chaîne vide).
2. Ajoutez à la classe `Eleve` une méthode statique `depuisLigne(array $ligne): Eleve`, qui crée un élève à partir d'un tableau qui a la forme d'une ligne de la table `student` (clés `student_id`, `first_name`, `last_name`, `birth_date`, `city`, `average_grade`), avec la moyenne en **chaîne** ou `null`, comme elle arrive de MySQL.
3. Testez-les dans la page `A/statiques.php` : quatre saisies de notes (`'14,5'`, `' 12 '`, `'abc'`, `'21'`), et la création des élèves à partir de ce tableau :

```php
$lignes = [
    ['student_id' => 13, 'first_name' => 'Noah', 'last_name' => 'Brunet', 'birth_date' => '2003-09-07', 'city' => 'Paris', 'average_grade' => '18.40'],
    ['student_id' => 42, 'first_name' => 'Lucas', 'last_name' => 'Moreira', 'birth_date' => '2005-05-15', 'city' => 'Rennes', 'average_grade' => null],
];
```

#### Exercice A.6 : Les objets se partagent

Dans la page `A/partage.php` :

1. Écrivez une fonction `demenagerTableau(array $eleve, string $ville): void` qui modifie la clé `city` d'un tableau, et une fonction `demenagerObjet(Eleve $eleve, string $ville): void` qui modifie la propriété `ville` d'un objet. Appelez chacune avec Claire Lemoine et la ville `Rennes`, puis affichez la ville de Claire dans les deux cas.
2. Écrivez `$copie = $claire;`, modifiez la ville de `$copie`, et affichez la ville de `$claire`. Recommencez avec `$copie = clone $claire;`.
3. Rendez maintenant les propriétés de `Eleve` en lecture seule (`readonly`), et ajoutez une méthode `avecVille(string $ville): Eleve` qui **renvoie un nouvel élève** identique, avec la nouvelle ville, sans modifier l'élève d'origine. Adaptez la page : les fonctions de l'étape 1 qui modifient l'objet ne peuvent plus fonctionner, remplacez-les.

---

## Partie B : Des classes pour accéder aux données

Pour démarrer, copiez le site de la partie 5 dans `6-poo/site`, et mettez à jour `BASE_URL`. Si votre site n'est pas terminé, demandez la version de départ à votre enseignant.

### Niveau 1

#### Exercice B.1 : Les premiers repositories

1. Créez le dossier `classes/`, et les classes `DepartementRepository` et `MatiereRepository`. Chacune reçoit `$pdo` dans son constructeur, avec la promotion des propriétés.
2. Déplacez-y les fonctions de `requetes.php` qui concernent les départements et les matières, en les transformant en méthodes. Exemples de noms : `MatiereRepository::listerTout()`, `trouver()`, `compter()`, `existe()`, `listerAutresDuDepartement()`.
3. Dans `init.php`, incluez les deux classes et créez les objets `$departementRepository` et `$matiereRepository`.
4. Adaptez les pages qui utilisaient ces fonctions : `index.php`, `matieres.php`, `matiere.php`, et les listes déroulantes des pages d'administration.

#### Exercice B.2 : `EleveRepository`

Créez la classe `EleveRepository` et déplacez-y toutes les fonctions qui lisent ou modifient la table `student` : compter, lister avec pagination et tri, lister par nom, trouver, vérifier l'existence, rechercher, lister les villes, trouver plusieurs élèves par leurs identifiants, modifier, supprimer, compter les notes et inscriptions d'un élève, ajouter un élève avec son inscription.

Adaptez toutes les pages concernées. La constante `COLONNES_TRIABLES` devient une constante de la classe : `EleveRepository::COLONNES_TRIABLES`.

### Niveau 2

#### Exercice B.3 : Plus de `requetes.php`

1. Créez les classes `NoteRepository`, `InscriptionRepository` (table `student_department`) et `CompteRepository`, et déplacez-y les fonctions restantes. La mise à jour de la moyenne devient une méthode **privée** de `NoteRepository`, appelée par `ajouter()` et `supprimer()`.
2. Adaptez les dernières pages, puis supprimez `requetes.php` et son inclusion.
3. Vérifiez qu'aucune page du site n'utilise plus `$pdo` directement : seuls les repositories s'en servent.

#### Exercice B.4 : Une classe pour l'utilisateur connecté

Remplacez les fonctions de `auth.php` par une classe `Authentification`, dans `classes/Authentification.php`.

L'en-tête (`header.php`) a besoin de savoir qui est connecté. Or il est aussi inclus depuis des fonctions et des méthodes (`pageIntrouvable()`, `exigerRole()`), où les variables de la page, comme un objet `$auth`, n'existent pas. Les méthodes qui ne font que **lire la session** sont donc **statiques** : elles s'appellent partout avec `Authentification::`, sans objet. Seule la connexion a besoin du repository des comptes, et donc d'un objet.

| Méthode | Rôle |
|---|---|
| `__construct(CompteRepository $comptes)` | Reçoit le repository des comptes |
| `connecter(string $email, string $motDePasse): ?array` | Vérifie l'email et le mot de passe ; en cas de succès, régénère l'identifiant de session, range l'utilisateur dans la session et le renvoie ; sinon renvoie `null` |
| `static deconnecter(): void` | Vide et détruit la session |
| `static utilisateur(): ?array` | L'utilisateur connecté, ou `null` |
| `static aLeRole(array $roles): bool` | L'utilisateur connecté a-t-il l'un de ces rôles ? |
| `static exigerConnexion(): array` et `static exigerRole(array $roles): array` | Comme dans la partie 5 |

Une méthode statique se déclare avec `public static function`, et une autre méthode statique de la même classe s'appelle avec `self::` (par exemple `self::utilisateur()`).

Adaptez `init.php` (il crée l'objet `$auth` et n'inclut plus `auth.php`), `connexion.php`, `deconnexion.php`, `header.php`, `sections-eleve.php`, `index.php` et toutes les pages protégées : `$utilisateur = Authentification::exigerRole(['admin']);`.

### Niveau 3

#### Exercice B.5 : Des entités

1. Copiez la classe `Eleve` de l'exercice A.5 dans `classes/Eleve.php`, et complétez-la avec les propriétés qui manquent pour la fiche : email et téléphone, tous deux facultatifs. Toutes les propriétés sont en lecture seule.
2. `EleveRepository::trouver()` renvoie maintenant un objet `Eleve`, ou `null`.
3. Adaptez `eleve.php`, `mon-espace.php`, `sections-eleve.php` et toutes les pages qui utilisent `trouver()`, pour qu'elles lisent les propriétés de l'objet (`$eleve->prenom`) et utilisent ses méthodes (`$eleve->nomComplet()`, `$eleve->moyenneAffichee()`).
4. Les autres méthodes du repository continuent de renvoyer des tableaux.

#### Exercice B.6 : Une classe de validation

Les pages d'administration répètent les mêmes vérifications. Créez une classe `Validateur`, qui accumule les erreurs dans une propriété privée :

```php
$validateur = new Validateur();
$validateur->obligatoire('city', $ville, 'La ville');
$validateur->longueurMax('city', $ville, 50, 'La ville');
$validateur->emailFacultatif('email', $email);
$validateur->telephoneFacultatif('phone_number', $telephone);

if ($validateur->estValide()) {
    // enregistrement
}
$erreurs = $validateur->erreurs();
```

- Chaque méthode de vérification n'enregistre une erreur que si le champ n'en a pas déjà une : la première erreur d'un champ est la seule affichée.
- Ajoutez au moins les méthodes `obligatoire()`, `longueurMax()`, `emailFacultatif()`, `telephoneFacultatif()`, `date()`, `dateDansLePasse()`, `entierDansListe()` (l'identifiant fait partie d'une liste d'identifiants autorisés) et `noteSur20()` (virgule acceptée), et une méthode `erreur(string $champ): ?string`, qui renvoie l'erreur d'un champ ou `null`.
- Utilisez la classe dans `admin/modifier-eleve.php` et `admin/ajouter-note.php`.
