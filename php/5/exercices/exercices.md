# Exercices

Les fichiers de cette partie se placent dans le dossier `C:\wamp64\www\php-cours\5-sessions\`, avec un sous-dossier `A` pour les pages isolées, et un dossier `site` pour le site Scholar.

Pour démarrer, copiez le site de la partie 4 dans `5-sessions/site`, et mettez à jour `BASE_URL`. Si votre site n'est pas terminé, demandez la version de départ à votre enseignant.

Pour observer les cookies : outils de développement (`F12`), onglet **Application** (Chrome, Edge) ou **Stockage** (Firefox), rubrique **Cookies**.

---

## Partie A : Les sessions et les messages flash

### Niveau 1

#### Exercice A.1 : Compteur de visites

Créez la page `A/compteur.php`.

1. À chaque chargement, la page augmente de 1 un compteur rangé dans la session, et affiche `Vous avez chargé cette page 3 fois.`.
2. Ajoutez un bouton `Remettre à zéro` (formulaire `POST`), qui supprime le compteur de la session puis redirige vers la page.
3. Dans les outils de développement, retrouvez le cookie `PHPSESSID` et sa valeur. Ouvrez ensuite la même page dans une fenêtre de navigation privée, et comparez le compteur et la valeur du cookie.
4. Supprimez le cookie `PHPSESSID` dans les outils de développement, puis rechargez la page.

#### Exercice A.2 : Un thème d'affichage

Créez deux pages, `A/page1.php` et `A/page2.php`, reliées par un lien. Chacune affiche en haut un petit formulaire `POST` avec une liste déroulante `Thème : clair / sombre` et un bouton `Appliquer`.

- Le thème choisi est rangé dans la session, et s'applique aux **deux** pages : en thème sombre, la balise `<body>` reçoit la classe `sombre` (fond foncé, texte clair).
- Seules les valeurs `clair` et `sombre` sont acceptées.
- Placez le code commun (traitement du formulaire, lecture du thème) dans un fichier `A/theme.php`, inclus par les deux pages.

### Niveau 2

#### Exercice A.3 : Un fichier de démarrage et des messages flash

Dans le site :

1. Créez `includes/init.php`, qui inclut `config.php`, `db.php`, `fonctions.php` et `requetes.php`, puis démarre la session. Remplacez les inclusions en haut de **toutes** les pages par l'inclusion de `init.php`.
2. Ajoutez dans `fonctions.php` les fonctions `ajouterFlash()` et `recupererFlashs()` du cours, et affichez les messages dans `header.php`. Ajoutez au CSS une classe `erreur` et une classe `succes` pour ces messages.
3. Remplacez tous les paramètres de message du site (`?note=…` sur la page d'ajout de note, `?modifie=1`, `?note_supprimee=1`, `?supprime=1`) par des messages flash. Le message d'ajout de note garde son lien vers la fiche de l'élève : ajoutez à `ajouterFlash()` un troisième paramètre facultatif, l'adresse d'un lien `Voir`, affiché après le message. Le texte du message ne contient jamais de HTML : il est affiché avec `e()`.
4. Ajoutez des messages flash après l'inscription d'un élève dans un département et après la création d'un élève.

Vérifiez qu'un `F5` après un message ne le réaffiche pas.

#### Exercice A.4 : Les derniers élèves consultés

1. Dans `eleve.php`, rangez dans la session l'identifiant de l'élève affiché, dans une liste des **5** derniers élèves consultés : le plus récent en premier, sans doublon (un élève consulté de nouveau remonte en tête).
2. Sur la page d'accueil, affichez cette liste avec le prénom et le nom de chaque élève, et un lien vers sa fiche. Si la liste est vide, la section n'apparaît pas.
3. Les noms sont lus avec **une seule** requête, quel que soit le nombre d'élèves de la liste. Pour une condition `WHERE student_id IN (…)` avec un nombre variable de valeurs, on construit autant de marqueurs que de valeurs :

   ```php
   $marqueurs = implode(', ', array_fill(0, count($ids), '?'));   // '?, ?, ?'
   $requete = $pdo->prepare("SELECT … FROM student WHERE student_id IN ($marqueurs)");
   $requete->execute($ids);
   ```

   MySQL ne renvoie pas les lignes dans l'ordre de la liste : remettez-les dans l'ordre de la session en PHP.

4. Un élève supprimé entre-temps ne doit provoquer aucune erreur.

### Niveau 3

#### Exercice A.5 : Un formulaire en plusieurs étapes

Transformez `admin/ajouter-eleve.php` en un formulaire en trois étapes, avec le paramètre `etape` dans l'adresse :

1. **Identité** : prénom, nom, date de naissance ;
2. **Coordonnées** : email, téléphone, ville ;
3. **Département et récapitulatif** : choix du département, puis affichage de toutes les informations saisies et bouton `Créer l'élève`.

- Chaque étape est validée avant de passer à la suivante ; ses valeurs sont rangées dans la session, sous une seule clé (`$_SESSION['nouvel_eleve']`).
- Un lien `Étape précédente` permet de revenir en arrière ; les champs sont alors préremplis.
- Une étape ne peut pas être ouverte si les précédentes n'ont pas été validées : l'utilisateur est renvoyé vers la première étape incomplète.
- Après la création de l'élève, les données du formulaire sont supprimées de la session.
- Un bouton `Annuler` supprime les données de la session et revient à l'étape 1.

#### Exercice A.6 : Un choix qui dure

Reprenez l'exercice A.2. Le thème choisi doit être conservé **30 jours**, même après la fermeture du navigateur : rangez-le dans un cookie au lieu de la session.

- La valeur du cookie est validée à la lecture : modifiez-la dans les outils de développement (par exemple en `rouge`, ou en `<script>`), et vérifiez que la page revient au thème clair, sans erreur.
- Ajoutez un bouton `Oublier mon choix`, qui supprime le cookie. Pour supprimer un cookie, on le renvoie avec une date d'expiration passée : `'expires' => time() - 3600`.

---

## Partie B : Connexion, mots de passe et rôles

Importez `scholar_php.sql` dans phpMyAdmin, après `scholar.sql`. Le mot de passe de tous les comptes de test est `Campus2026!`.

### Niveau 1

#### Exercice B.1 : Le hachage

Créez la page `A/hachage.php`, qui affiche :

1. deux hachages de `Campus2026!` produits par `password_hash()`, l'un sous l'autre, et la longueur de chacun ;
2. le résultat de `password_verify()` pour `Campus2026!` avec chacun des deux hachages ;
3. le résultat de `password_verify()` pour `Campus2026!`, puis pour `campus2026!`, avec le hachage de la colonne `password` de la table `account` ;
4. le résultat de `password_get_info()` pour ce même hachage, avec `print_r()`.

#### Exercice B.2 : Connexion et déconnexion

Dans le site :

1. Créez `connexion.php`, avec un formulaire email et mot de passe, et le traitement du cours : requête préparée, `password_verify()`, `session_regenerate_id(true)`, informations du compte dans la session, message flash de bienvenue.
2. Créez `deconnexion.php`, qui détruit la session et affiche le message `Vous êtes déconnecté.`.
3. Dans l'en-tête, affichez le nom de l'utilisateur connecté et un bouton `Se déconnecter`, ou un lien `Se connecter` si personne n'est connecté.
4. Testez avec un compte de chaque rôle, avec un mot de passe faux et avec un email inconnu. Vérifiez dans les outils de développement que la valeur du cookie `PHPSESSID` change au moment de la connexion.

### Niveau 2

#### Exercice B.3 : Protéger le site

Créez `includes/auth.php` avec les fonctions `utilisateurConnecte()`, `aLeRole()`, `exigerConnexion()` et `exigerRole()` du cours, et incluez-le dans `init.php`. Puis protégez toutes les pages selon ce tableau :

| Page | Accès |
|---|---|
| `index.php`, `connexion.php`, `matieres.php`, `matiere.php` | Tout le monde |
| `eleves.php`, `eleve.php`, `recherche.php` | Enseignants et administrateurs |
| `admin/ajouter-note.php`, `admin/supprimer-note.php` | Enseignants et administrateurs |
| `admin/modifier-eleve.php`, `admin/supprimer-eleve.php`, `admin/inscrire.php`, `admin/ajouter-eleve.php` | Administrateurs |

- Le menu n'affiche que les liens auxquels l'utilisateur a accès. Sur la fiche d'un élève, les liens `Modifier`, `Supprimer l'élève` et les boutons de suppression de notes n'apparaissent que pour les rôles autorisés.
- Après la connexion, l'utilisateur revient à la page qu'il avait demandée.
- Vérifiez chaque ligne du tableau en tapant directement les adresses, connecté avec chaque rôle et sans être connecté.

#### Exercice B.4 : Mon espace

Créez la page `mon-espace.php`, réservée aux élèves. Elle affiche les informations de l'élève connecté, ses départements, ses notes et ses moyennes par matière, en réutilisant les fonctions de `requetes.php`.

- L'élève est identifié par la session, **jamais** par un paramètre de l'adresse.
- Ajoutez le lien `Mon espace` dans le menu des élèves.
- Après la connexion d'un élève, il arrive directement sur son espace.
- Les mêmes sections existent déjà dans `eleve.php` : placez leur affichage dans un fichier `includes/sections-eleve.php`, inclus par les deux pages, plutôt que de le recopier.

### Niveau 3

#### Exercice B.5 : Changer son mot de passe

Créez la page `mon-compte.php`, accessible à tout utilisateur connecté, avec un formulaire : mot de passe actuel, nouveau mot de passe, confirmation.

- Le mot de passe actuel est vérifié avec `password_verify()`.
- Le nouveau mot de passe respecte les règles de l'exercice B.5 de la partie 3 (8 caractères, une majuscule, une minuscule, un chiffre) et doit être différent de l'actuel.
- Le nouveau hachage est enregistré avec `password_hash()`, puis la page redirige avec un message flash.
- Ajoutez un lien `Mon compte` près du nom de l'utilisateur dans l'en-tête.

#### Exercice B.6 : Gérer les comptes

Créez deux pages réservées aux administrateurs :

1. `admin/comptes.php` : la liste des comptes (nom affiché, email, rôle en français, élève relié avec un lien vers sa fiche), en une seule requête ;
2. `admin/creer-compte.php` : un formulaire pour créer un compte, avec email, nom affiché, rôle, mot de passe provisoire, et une liste déroulante des élèves **qui n'ont pas encore de compte**.

Règles à vérifier en PHP :

- un compte `student` est obligatoirement relié à un élève, un compte `teacher` ou `admin` ne l'est jamais ;
- l'email n'est pas déjà utilisé : vérifiez-le par une requête, puis interceptez aussi l'erreur `1062` ;
- un élève ne peut avoir qu'un seul compte (contrainte `uq_account_student`) ;
- pour un compte élève, le nom affiché est rempli automatiquement avec le prénom et le nom de l'élève s'il est laissé vide.

Après la création, la page redirige vers la liste des comptes avec un message flash. Créez un compte pour Bob Martin (n° 2), connectez-vous avec, et vérifiez qu'il arrive sur son espace.
