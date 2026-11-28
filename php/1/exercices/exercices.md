# Partie I : Exercices

Tous les fichiers de cette partie se placent dans le dossier `C:\wamp64\www\php-cours\1-intro\` et s'ouvrent dans le navigateur à partir de l'adresse `http://localhost/php-cours/1-intro/`.

---

## Niveau 1 : Mettre en place l'environnement

### Exercice 1.1 : Premier script

1. Démarrez WampServer et attendez que son icône soit verte.
2. Créez le dossier `C:\wamp64\www\php-cours\1-intro\` et ouvrez `C:\wamp64\www\php-cours` dans VS Code.
3. Créez le fichier `bonjour.php`. Avec deux instructions `echo`, affichez :
   - un titre `<h1>` contenant `Bonjour !` ;
   - un paragraphe contenant `Je m'appelle …, et ceci est ma première page PHP.` avec votre prénom.
4. Affichez la page dans le navigateur, à l'adresse `http://localhost/php-cours/1-intro/bonjour.php`.

### Exercice 1.2 : Ce que reçoit le navigateur

1. Dans l'explorateur de fichiers de Windows, ouvrez `bonjour.php` par un double-clic. Comparez avec l'affichage de l'exercice 1.1.
2. Revenez à l'onglet `http://localhost/php-cours/1-intro/bonjour.php` et affichez le code source de la page (`Ctrl + U`). Comparez-le avec le contenu de votre fichier `bonjour.php`.
3. Dans `bonjour.php`, ajoutez au-dessus des `echo` un commentaire PHP qui contient `Ce texte ne doit pas être visible`, et en dessous un commentaire HTML `<!-- Ce texte est visible dans le code source -->` (en dehors des balises PHP). Rechargez la page et affichez de nouveau son code source.

### Exercice 1.3 : Configurer PHP

1. Dans WampServer, sélectionnez la version 8 de PHP la plus récente (**PHP > Version**).
2. Créez le fichier `info.php` qui appelle `phpinfo()`, et ouvrez-le dans le navigateur.
3. Créez un fichier texte `notes.txt` dans `1-intro` et recopiez-y :
   - la version de PHP ;
   - le chemin du fichier `php.ini` utilisé ;
   - les valeurs de `display_errors`, `error_reporting` et `date.timezone`.
4. Ouvrez `php.ini` depuis le menu de WampServer et réglez `display_errors`, `error_reporting` et `date.timezone` comme indiqué dans le cours.
5. Redémarrez les services, rechargez `info.php` et ajoutez dans `notes.txt` les nouvelles valeurs.
6. Supprimez `info.php`.

---

## Niveau 2 : PHP dans une page HTML

### Exercice 2.1 : Chasse aux erreurs

Créez le fichier `erreurs.php` et copiez-y exactement ce code :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Chasse aux erreurs</title>
</head>
<body>
    <h1>Chasse aux erreurs</h1>
    <p><?php echo 'Première phrase.'; echo 'Deuxième phrase.' echo 'Troisième phrase.'; ?></p>
    <p>Nous sommes le <?= date('d/m/Y) ?>.</p>
    <p><?php afficher('Bonjour'); ?></p>
    <p>Fin de la page.</p>
</body>
</html>
```

Ouvrez la page dans le navigateur. Elle contient trois erreurs. Corrigez-les **une par une**, en rechargeant la page après chaque correction et en vous aidant uniquement des messages de PHP (type, ligne). Pour la fonction `afficher()`, qui n'existe pas en PHP, remplacez l'instruction par un `echo`.

À la fin, la page doit afficher les trois phrases, la date du jour, `Bonjour` et `Fin de la page.`

### Exercice 2.2 : La date et l'heure

Créez le fichier `index.php` : une page HTML complète (`<!DOCTYPE html>`, `<head>` avec un `<title>`, `<body>`) qui affiche :

- un titre `<h1>` : `Partie I : Introduction à PHP` ;
- un paragraphe : `Page générée le 17/11/2026 à 14:05.`, avec la date et l'heure réelles obtenues par `date()`.

Utilisez la forme courte `<?= ?>`. Ouvrez la page avec l'adresse du **dossier** `http://localhost/php-cours/1-intro/`, et vérifiez que l'heure affichée est celle de votre horloge.

### Exercice 2.3 : Du HTML écrit par PHP

Créez le fichier `liste.php`, une page HTML complète. Dans le `<body>`, un seul bloc `<?php … ?>` produit, uniquement avec des instructions `echo` :

- un titre `<h2>Les langages du web</h2>` ;
- une liste `<ul>` de trois éléments : `HTML`, `CSS`, `PHP`, chacun dans un `<li>`.

Affichez le code source de la page dans le navigateur et observez la façon dont ce HTML est écrit.

---

## Niveau 3 : Aller plus loin

### Exercice 3.1 : Carte de visite

Créez une page `profil.php` et une feuille de style `style.css` reliée à la page. La page présente :

- votre prénom et votre nom dans un `<h1>` ;
- votre formation dans un paragraphe ;
- trois compétences dans une liste ;
- un pied de page `<footer>` qui contient `© 2026 · Page générée le 17/11/2026 à 14:05`, où l'année, la date et l'heure sont calculées par `date()`.

La mise en forme est libre : réutilisez ce que vous avez appris en HTML et CSS.

### Exercice 3.2 : La documentation de `date()`

En vous aidant de la documentation officielle (<https://www.php.net/manual/fr/datetime.format.php>), créez une page `calendrier.php` qui affiche, dans une liste :

1. le jour de la semaine en toutes lettres (en anglais) ;
2. le numéro du jour dans la semaine, de 1 pour lundi à 7 pour dimanche ;
3. le numéro de la semaine dans l'année ;
4. le nombre de jours du mois en cours ;
5. `1` si l'année en cours est bissextile, `0` sinon ;
6. la date au format `2026-11-17T14:05:00+01:00`.

Chaque élément de la liste commence par un libellé, par exemple : `Numéro de la semaine : 47`.
