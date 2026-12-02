# Sujet – Campus Troc

## Le site d'annonces entre étudiants

---

### 1. Le contexte

En cours de base de données, votre groupe a conçu et rempli la base de **Campus Troc**, la plateforme sur laquelle les étudiants de l'école vendent, donnent ou proposent des objets et des services entre eux.

Le bureau des élèves vous confie maintenant la suite : développer le **site** en PHP, à partir de **votre** base et des requêtes que vous avez déjà écrites dans `requetes.sql`.

---

### 2. Le point de départ

- **Votre base `campus_troc`**, créée par vos scripts `creation.sql` et `donnees.sql`. Vous gardez vos noms de tables et de colonnes.
- **Vos requêtes** `requetes.sql` : chacune correspond à une page du site. Les valeurs d'exemple (un numéro d'annonce, un mot recherché…) deviennent des paramètres de requêtes préparées.
- **Les comptes de test** : tous vos utilisateurs ont le mot de passe `Campus2026!`, ce qui vous permet de vous connecter avec n'importe lequel d'entre eux, administrateurs compris.

Si vous découvrez une erreur dans votre base en cours de route (une contrainte qui manque, une colonne mal pensée), vous pouvez la corriger. Chaque modification de structure est alors écrite dans un script `modifications.sql`, exécuté après `creation.sql` et `donnees.sql`.

---

### 3. Le cahier des charges

Le bureau des élèves vous a transmis la description suivante.

> **Les visiteurs.** Sans compte, on peut consulter le site : la page d'accueil avec les dernières annonces, les annonces d'une catégorie, la recherche et la page détaillée d'une annonce. Pour tout le reste, il faut être connecté.
>
> **Le compte.** Un visiteur peut créer un compte (nom, prénom, email, téléphone facultatif, mot de passe saisi deux fois). Il se connecte avec son email et son mot de passe, et se déconnecte quand il le souhaite. Une fois connecté, il peut modifier ses informations, changer son mot de passe (en saisissant l'ancien) et supprimer son compte.
>
> **Les annonces.** Un utilisateur connecté publie une annonce : titre, description, catégorie, prix, ville et, pour un objet, son état. Il retrouve toutes ses annonces sur une page « Mes annonces », d'où il peut les modifier et changer leur statut (réservée, vendue, retirée, ou de nouveau en ligne). Personne d'autre que l'auteur ne peut modifier une annonce.
>
> **Les favoris.** Depuis la page d'une annonce, un utilisateur connecté l'ajoute à ses favoris ou l'en retire. Il retrouve ses favoris sur une page dédiée.
>
> **La messagerie.** Depuis la page d'une annonce, un utilisateur connecté écrit à son auteur. Le vendeur répond depuis sa messagerie. Chaque utilisateur voit la liste de ses conversations, puis le détail d'une conversation, dont les messages reçus passent alors à « lu ». Le nombre de messages non lus apparaît dans le menu, sur toutes les pages.
>
> **L'administration.** Un administrateur dispose d'un espace réservé : le nombre d'annonces par catégorie, le prix moyen par catégorie, les annonces en ligne sans photo. Il gère les catégories (ajout, renommage, suppression) et peut retirer n'importe quelle annonce.

---

### 4. Ce qui est demandé

#### 4.1 Les pages publiques

| Page | Contenu |
|---|---|
| Accueil | Les 10 annonces en ligne les plus récentes, avec leur catégorie et leur photo principale si elle existe |
| Catégorie | La liste des catégories, puis les annonces en ligne de la catégorie choisie, de la moins chère à la plus chère |
| Recherche | Un formulaire (mot recherché, prix maximum facultatif, catégorie facultative) et les annonces en ligne correspondantes |
| Annonce | Toutes les informations d'une annonce, sa catégorie, le prénom du vendeur et ses photos dans l'ordre d'affichage. Un prix à 0 s'affiche « Don ». Une annonce qui n'est pas en ligne n'est visible que par son auteur et par les administrateurs |
| Inscription | La création d'un compte |
| Connexion | La connexion et la déconnexion |

Le téléphone du vendeur n'est affiché qu'aux utilisateurs connectés.

#### 4.2 Les pages des utilisateurs connectés

| Page | Contenu |
|---|---|
| Publier une annonce | Le formulaire de création d'une annonce |
| Mes annonces | Les annonces de l'utilisateur, tous statuts confondus, avec pour chacune un lien de modification et le changement de statut |
| Modifier une annonce | Le même formulaire, prérempli |
| Mes favoris | Les annonces mises en favori, de la plus récemment ajoutée à la plus ancienne, avec leur statut actuel |
| Messagerie | Les conversations de l'utilisateur : l'annonce, l'interlocuteur, la date du dernier message et le nombre de messages non lus |
| Conversation | Les messages échangés avec un interlocuteur au sujet d'une annonce, du plus ancien au plus récent, et le formulaire de réponse |
| Mon compte | La modification des informations, le changement de mot de passe et la suppression du compte |

#### 4.3 Les pages de l'administration

| Page | Contenu |
|---|---|
| Tableau de bord | Le nombre d'annonces par catégorie (y compris les catégories vides), le prix moyen des annonces en ligne par catégorie (sans les dons), les annonces en ligne sans photo |
| Catégories | La liste des catégories, un formulaire d'ajout, le renommage et la suppression |
| Modération | Le retrait de n'importe quelle annonce, depuis sa page |

#### 4.4 Les règles à faire respecter par le site

Votre base contrôle déjà une partie des règles. Le site doit contrôler les autres, **côté serveur**, et afficher un message clair à l'utilisateur quand une action est refusée.

- **Le compte** : l'email a un format valide et n'est pas déjà utilisé ; le mot de passe fait au moins 8 caractères et les deux saisies sont identiques ; il est enregistré avec `password_hash()`.
- **L'annonce** : le titre et la description ne sont pas vides ; le prix est un nombre positif ou nul ; la catégorie existe ; un objet a un état, un logement ou un service n'en a pas.
- **Les favoris** : on ne met pas sa propre annonce en favori, et une annonce n'est en favori qu'une seule fois.
- **Les messages** : on n'écrit pas à soi-même ; une conversation se déroule toujours entre l'auteur de l'annonce et un autre utilisateur ; le texte n'est pas vide.
- **Les droits** : seul l'auteur modifie son annonce ou change son statut ; seuls l'expéditeur et le destinataire lisent une conversation ; seuls les administrateurs accèdent à l'administration. Modifier un numéro dans l'adresse ne doit jamais donner accès aux données d'un autre utilisateur.
- **Les catégories** : deux catégories ne portent pas le même nom ; une catégorie qui contient encore des annonces ne peut pas être supprimée.

Quand un formulaire est refusé, il est réaffiché avec les messages d'erreur **et** les valeurs déjà saisies.

---

### 5. Consignes techniques

- **Environnement** : WampServer, PHP 8, MySQL 8.
- **Organisation du code** : un fichier de configuration, une connexion PDO unique, des fichiers communs pour l'en-tête et le pied de page. Les requêtes SQL sont regroupées dans des fonctions, dans un ou plusieurs fichiers du dossier `includes/` : **aucune requête SQL dans les pages**.
- **Base de données** : PDO, uniquement des **requêtes préparées** dès qu'une valeur vient de l'utilisateur, et des **transactions** quand une action modifie plusieurs tables à la fois.
- **Sécurité** : toute donnée affichée passe par `htmlspecialchars()` ; les mots de passe sont hachés avec `password_hash()` et vérifiés avec `password_verify()` ; l'identifiant de session est régénéré à la connexion ; les pages protégées vérifient la session et le rôle.
- **Formulaires** : un formulaire qui modifie des données utilise `POST`, puis redirige (POST/Redirect/GET). Les confirmations s'affichent avec des messages flash.
- **Erreurs** : une annonce, une catégorie ou une conversation qui n'existe pas affiche une page 404 ; un accès interdit, une page 403. Une erreur SQL attendue (email déjà utilisé, catégorie encore utilisée…) donne un message compréhensible, jamais le message brut de MySQL.
- **Photos** : la base contient les chemins des photos, mais pas les fichiers. Placez quelques images dans le dossier correspondant, et affichez une image par défaut quand le fichier n'existe pas (`file_exists()`).
- **Mise en page** : une feuille de style simple et lisible suffit. Le travail porte sur le PHP.
- **Git** : un dépôt par groupe. Chaque membre travaille sur ses propres branches et fait ses propres commits.

---

### 6. Pour aller plus loin

Une fois toutes les pages demandées fonctionnelles, le groupe peut améliorer son site.

#### 6.1 Les classes d'accès aux données

Réorganisez l'accès aux données en classes : une classe par table (`UtilisateurRepository`, `AnnonceRepository`, `CategorieRepository`…), qui reçoit l'objet PDO dans son constructeur et contient toutes les requêtes de cette table. Vous pouvez y ajouter une classe `Authentification` pour la session et les droits, et une classe `Validateur` pour les formulaires.

#### 6.2 Le modèle MVC

Réorganisez le site selon le modèle MVC : un point d'entrée unique, des contrôleurs, des vues et un gabarit commun. Cette réorganisation s'appuie sur les classes d'accès aux données du paragraphe 6.1. Elle concerne tout le site : décidez-la ensemble, et faites-la sur une branche dédiée.

#### 6.3 Autres améliorations

- **L'envoi de photos** : l'auteur ajoute jusqu'à 5 photos à son annonce, les réordonne et les supprime.
- **La protection CSRF** sur tous les formulaires.
- **La pagination** de l'accueil, des catégories et de la recherche.

---

### 7. Organisation du groupe

L'organisation du code (arborescence, fichiers communs, connexion, fonctions d'authentification) se met en place **ensemble**, au début : toutes les pages en dépendent.

Ensuite, une répartition possible :

| Membre | Responsabilité |
|---|---|
| 1 | Inscription, connexion, mon compte, contrôle des droits |
| 2 | Accueil, catégories, recherche, page d'une annonce |
| 3 | Publication, modification et statut des annonces, mes annonces |
| 4 | Favoris et messagerie |
| 5 (groupe de 5) | Administration : tableau de bord, catégories, modération |

Dans un groupe de 4, l'administration est répartie entre tous. Chaque membre écrit les fonctions d'accès aux données de ses pages.

---

### 8. Le rendu

Le dépôt Git du groupe, contenant :

- le code du site ;
- un dossier `sql/` avec `creation.sql`, `donnees.sql` et, si besoin, `modifications.sql` ;
- les images de test des annonces ;
- un fichier `README.md` qui indique comment installer le site (où placer le dossier, quels scripts exécuter, quel fichier de configuration adapter), donne deux comptes de test (un membre et un administrateur) et précise les améliorations réalisées, le cas échéant.
