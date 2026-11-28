# Le rôle de PHP dans le développement web

## 1. Du site statique au site dynamique

Les pages HTML et CSS que vous avez écrites jusqu'ici sont **statiques** : le fichier envoyé au visiteur est exactement celui que vous avez écrit. Tous les visiteurs reçoivent la même page, et elle ne change que si vous modifiez le fichier.

Imaginons le site d'une école, qui permet à chaque élève de consulter ses notes. Les notes changent chaque semaine, chaque élève doit voir les siennes, et elles sont rangées dans une base de données, comme la base `scholar` que vous connaissez. Impossible d'écrire une page par élève et de la mettre à jour à la main : il faut un **programme** qui fabrique la page au moment où quelqu'un la demande, en allant chercher les notes dans la base.

C'est le rôle de **PHP**. Une page fabriquée par un programme au moment de la demande s'appelle une page **dynamique**.

> **PHP** est un langage de programmation exécuté **sur le serveur**. Son rôle principal est de produire des pages HTML, en s'appuyant si besoin sur une base de données.

PHP a été créé en 1994 par Rasmus Lerdorf. Nous utiliserons la version 8, celle que propose WampServer.

## 2. Client, serveur et requête HTTP

Deux machines interviennent dans l'affichage d'une page web :

- le **client** : le navigateur du visiteur (Firefox, Chrome, Edge…) ;
- le **serveur** : la machine qui héberge le site. Un logiciel, le **serveur web**, y attend les demandes des navigateurs. Avec WampServer, ce logiciel s'appelle **Apache**.

Ils communiquent avec le protocole **HTTP** :

- le navigateur envoie une **requête** : « donne-moi la page `/accueil.php` ». Une requête qui demande une page utilise la méthode **GET** ; une requête qui envoie un formulaire utilise souvent la méthode **POST** (vue en partie III) ;
- le serveur renvoie une **réponse** : un code (`200` si tout va bien, `404` si la page n'existe pas…) suivi du contenu de la page.

Ce que fait Apache dépend du fichier demandé :

- pour un fichier `.html`, `.css` ou une image, il renvoie le fichier **tel quel** ;
- pour un fichier `.php`, il confie le fichier à **PHP**. PHP exécute le programme, interroge MySQL si besoin, et rend à Apache le HTML produit. Apache renvoie ce HTML au navigateur.

![Le parcours d'une requête vers une page PHP](img/php-cycle-requete.png "Le parcours d'une requête vers une page PHP"){ style="display: block; margin: 0 auto" }

Une conséquence est très importante pour la suite : **le navigateur ne reçoit jamais le code PHP**, seulement ce que ce code a produit. Si vous affichez le code source d'une page PHP dans le navigateur (`Ctrl + U`), vous ne voyez que du HTML. Le code PHP, et ce qu'il contient (par exemple le mot de passe de connexion à MySQL), reste sur le serveur.

## 3. PHP et JavaScript

Vous connaissez déjà JavaScript. Les deux langages se ressemblent sur beaucoup de points de syntaxe, mais ils ne s'exécutent pas au même endroit, ni au même moment.

| | JavaScript (dans le navigateur) | PHP |
|---|---|---|
| Où il s'exécute | Dans le navigateur du visiteur | Sur le serveur |
| Quand | Après la réception de la page | Avant l'envoi de la page |
| Accès à la base de données | Non, pas directement | Oui |
| Le visiteur voit le code | Oui | Non |
| Usage typique | Réagir aux clics, animer, modifier la page sans la recharger | Construire les pages, traiter les formulaires, gérer les comptes et les droits |

Les deux langages se complètent. Une précaution découle de ce tableau : un contrôle fait en JavaScript peut être contourné par le visiteur, puisque le code est chez lui. **Toute vérification importante doit être refaite en PHP**, sur le serveur.

## 4. À quoi ressemble un fichier PHP

Un fichier PHP porte l'extension **`.php`**. Il contient du HTML ordinaire, dans lequel on insère du code PHP entre les balises **`<?php`** et **`?>`**.

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Ma première page PHP</title>
</head>
<body>
    <h1>Bienvenue</h1>
    <p>Nous sommes le <?php echo date('d/m/Y'); ?>.</p>
</body>
</html>
```

Tout ce qui se trouve **en dehors** des balises PHP est envoyé tel quel au navigateur. Ce qui se trouve **entre** les balises est exécuté, et seul le résultat est envoyé :

![Le fichier PHP et le HTML reçu par le navigateur](img/php-source-et-resultat.png "Le fichier PHP et le HTML reçu par le navigateur"){ style="display: block; margin: 0 auto" }

### 4.1. `echo` : envoyer du texte vers la page

L'instruction **`echo`** écrit du texte dans la page. Ce texte peut contenir du HTML :

```php
<?php
echo 'Bonjour';
echo '<p>Ceci est un <strong>paragraphe</strong> écrit par PHP.</p>';
```

Chaque instruction se termine par un **point-virgule** `;`. Un oubli provoque une erreur (vous apprendrez à la lire en I.B).

### 4.2. La forme courte `<?= ?>`

Pour afficher une seule valeur au milieu du HTML, PHP propose une écriture plus courte :

```php
<p>Nous sommes le <?= date('d/m/Y') ?>.</p>
```

`<?= … ?>` est équivalent à `<?php echo …; ?>`. Nous l'utiliserons beaucoup dans les pages, pour garder un HTML lisible.

### 4.3. Fichier entièrement en PHP

Quand un fichier ne contient que du PHP, on ouvre la balise `<?php` sur la première ligne et **on ne la referme pas** à la fin. C'est la règle recommandée par les conventions d'écriture du PHP (PSR-12) : elle évite d'envoyer par erreur des espaces ou des lignes vides placés après un `?>` final.

```php
<?php
echo 'Ce fichier ne contient que du PHP.';
```

### 4.4. Les commentaires

```php
<?php
// Commentaire sur une ligne
# Autre écriture d'un commentaire sur une ligne

/*
   Commentaire
   sur plusieurs lignes
*/
```

Un commentaire PHP n'est **jamais** envoyé au navigateur. Un commentaire HTML `<!-- … -->`, lui, est envoyé et visible dans le code source de la page.

### 4.5. Une première fonction : `date()`

`date()` fait partie des milliers de **fonctions** fournies par PHP. Elle renvoie la date et l'heure du serveur, dans le format qu'on lui indique entre apostrophes. Chaque lettre du format est remplacée par une valeur :

| Lettre | Valeur | Exemple |
|---|---|---|
| `d` | Jour du mois sur 2 chiffres | `07` |
| `m` | Mois sur 2 chiffres | `11` |
| `Y` | Année sur 4 chiffres | `2026` |
| `H` | Heure sur 24 h, 2 chiffres | `14` |
| `i` | Minutes, 2 chiffres | `05` |

Les autres caractères sont recopiés tels quels : `date('d/m/Y à H:i')` donne par exemple `17/11/2026 à 14:05`.

La liste complète des lettres se trouve dans la documentation officielle : <https://www.php.net/manual/fr/datetime.format.php>. La documentation de PHP existe en français, et chaque fonction y a sa page. Prenez l'habitude de la consulter.

## 5. Ce que PHP va nous permettre de faire

Au cours de ces deux semaines, PHP va vous permettre de :

- **afficher les données de votre base** : listes, pages de détail, recherches ;
- **recevoir les données d'un formulaire** et les enregistrer dans la base ;
- **se souvenir de l'utilisateur connecté** d'une page à l'autre, grâce aux sessions ;
- **protéger des pages** selon le rôle de l'utilisateur (élève, enseignant, administrateur…) ;
- **faire respecter les règles de gestion** que la base seule ne peut pas imposer. Ce sont les règles « vérifiées par l'application » vues dans le cours de base de données, par exemple : un utilisateur ne peut modifier que ses propres données.

À la fin, vous construirez avec votre groupe le site qui correspond à la base de données que vous avez conçue.

---

© Vincent Chiofalo