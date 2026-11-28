# Partie I : Corrections des exercices

---

## Niveau 1

### Exercice 1.1 : Premier script

`bonjour.php` :

```php
<?php
echo '<h1>Bonjour !</h1>';
echo "<p>Je m'appelle Lucas, et ceci est ma première page PHP.</p>";
```

Points à surveiller :

- le fichier est entièrement en PHP : pas de `?>` final ;
- l'apostrophe de « m'appelle » termine une chaîne écrite entre apostrophes. Deux solutions : écrire la chaîne entre guillemets doubles, comme ci-dessus, ou échapper l'apostrophe : `'<p>Je m\'appelle Lucas…</p>'`. Les chaînes sont détaillées en II.A ; si un élève bloque ici, c'est l'occasion de lui montrer l'une des deux écritures.
- la page n'a pas de structure HTML complète (`<!DOCTYPE>`, `<head>`…) : le navigateur l'affiche quand même. La structure complète est demandée à partir de l'exercice 2.2.

### Exercice 1.2 : Ce que reçoit le navigateur

Observations attendues :

1. Par double-clic, l'adresse commence par `file:///`. Le navigateur affiche selon les cas le code brut, une page vide ou partielle (le navigateur interprète les balises HTML contenues dans les chaînes, mais pas le PHP), ou propose de télécharger le fichier. En passant par `localhost`, le titre et le paragraphe s'affichent correctement.
2. Le code source ne contient que `<h1>Bonjour !</h1><p>Je m'appelle Lucas, et ceci est ma première page PHP.</p>`, sur une seule ligne : aucune trace de `<?php` ni de `echo`.
3. Le commentaire HTML apparaît dans le code source, le commentaire PHP n'apparaît nulle part.

Exemple de fichier après l'étape 3 :

```php
<?php
// Ce texte ne doit pas être visible
echo '<h1>Bonjour !</h1>';
echo "<p>Je m'appelle Lucas, et ceci est ma première page PHP.</p>";
?>
<!-- Ce texte est visible dans le code source -->
```

Ici le fichier contient du HTML après le PHP : il faut donc fermer la balise `?>` avant le commentaire HTML.

### Exercice 1.3 : Configurer PHP

`info.php` :

```php
<?php
phpinfo();
```

Contenu attendu de `notes.txt` (les valeurs dépendent de la version de WampServer installée) :

```
Version de PHP : 8.x.x
php.ini utilisé : C:\wamp64\bin\apache\apache2.x.x\bin\php.ini  (ou C:\wamp64\bin\php\php8.x.x\phpForApache.ini selon la version de WampServer)
Avant : display_errors = …, error_reporting = …, date.timezone = …
Après : display_errors = On, error_reporting = E_ALL (affiché 32767), date.timezone = Europe/Paris
```

Points à surveiller :

- `phpinfo()` affiche `error_reporting` sous forme de nombre : `E_ALL` vaut `32767` en PHP 8 ;
- un élève qui modifie le `php.ini` de la mauvaise version de PHP, ou celui utilisé par la ligne de commande, ne verra aucun changement : le chemin à modifier est celui de `Loaded Configuration File`, que le menu **PHP > php.ini** de WampServer ouvre directement ;
- l'oubli du redémarrage des services est la cause la plus fréquente d'un réglage « qui ne marche pas ».

---

## Niveau 2

### Exercice 2.1 : Chasse aux erreurs

**Première erreur** (ligne 9) : point-virgule oublié après `echo 'Deuxième phrase.'`.

```
Parse error: syntax error, unexpected token "echo", expecting "," or ";" in … on line 9
```

Comme c'est une `Parse error`, rien n'est affiché, pas même le titre : PHP n'a pas pu lire le fichier.

**Deuxième erreur** (ligne 10) : apostrophe fermante oubliée dans `date('d/m/Y)`. Le message est trompeur :

```
Parse error: syntax error, unexpected identifier "Bonjour", expecting ")" in … on line 11
```

PHP indique la ligne 11 : la chaîne ouverte à la ligne 10 continue jusqu'à la première apostrophe suivante, celle de `'Bonjour'`. Pour PHP, `Bonjour` se retrouve alors hors de toute chaîne. C'est le bon moment de rappeler la règle du cours : quand la ligne indiquée semble correcte, regarder au-dessus. La coloration syntaxique de VS Code rend aussi l'erreur visible : tout le texte qui suit l'apostrophe ouvrante prend la couleur des chaînes.

**Troisième erreur** (ligne 11) : la fonction `afficher()` n'existe pas.

```
Fatal error: Uncaught Error: Call to undefined function afficher() in …:11
```

Cette fois, le début de la page s'affiche (titre, phrases, date), puis l'exécution s'arrête : `Fin de la page.` n'apparaît pas. C'est la différence entre `Parse error` (rien n'est exécuté) et `Fatal error` (l'exécution s'arrête à l'endroit de l'erreur).

Fichier corrigé :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Chasse aux erreurs</title>
</head>
<body>
    <h1>Chasse aux erreurs</h1>
    <p><?php echo 'Première phrase.'; echo 'Deuxième phrase.'; echo 'Troisième phrase.'; ?></p>
    <p>Nous sommes le <?= date('d/m/Y') ?>.</p>
    <p><?php echo 'Bonjour'; ?></p>
    <p>Fin de la page.</p>
</body>
</html>
```

Les trois phrases s'affichent collées (`Première phrase.Deuxième phrase.Troisième phrase.`) : `echo` n'ajoute aucun espace. Ce n'est pas une erreur à corriger, mais les élèves le remarquent souvent.

### Exercice 2.2 : La date et l'heure

`index.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Partie I</title>
</head>
<body>
    <h1>Partie I : Introduction à PHP</h1>
    <p>Page générée le <?= date('d/m/Y') ?> à <?= date('H:i') ?>.</p>
</body>
</html>
```

Une seule écriture est aussi possible : `<?= date('d/m/Y à H:i') ?>`. Elle fonctionne parce que ni `à` ni l'espace ne sont des lettres de format.

Si l'heure affichée a une ou deux heures de décalage, `date.timezone` n'est pas réglé sur `Europe/Paris` : retour à l'exercice 1.3.

### Exercice 2.3 : Du HTML écrit par PHP

`liste.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Les langages du web</title>
</head>
<body>
    <?php
    echo '<h2>Les langages du web</h2>';
    echo '<ul>';
    echo '<li>HTML</li>';
    echo '<li>CSS</li>';
    echo '<li>PHP</li>';
    echo '</ul>';
    ?>
</body>
</html>
```

Dans le code source de la page, tout le HTML produit par les `echo` est écrit sur une seule ligne : `echo` n'ajoute pas de retour à la ligne. Le navigateur l'affiche correctement, seule la lisibilité du code source en souffre. Les retours à la ligne `"\n"` seront vus avec les chaînes.

---

## Niveau 3

### Exercice 3.1 : Carte de visite

`profil.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Profil de Lucas Martin</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <main class="carte">
        <h1>Lucas Martin</h1>
        <p>Bachelor 1ère année, informatique générale</p>
        <h2>Compétences</h2>
        <ul>
            <li>HTML et CSS</li>
            <li>JavaScript</li>
            <li>SQL avec MySQL</li>
        </ul>
    </main>
    <footer>
        © <?= date('Y') ?> · Page générée le <?= date('d/m/Y') ?> à <?= date('H:i') ?>
    </footer>
</body>
</html>
```

`style.css` (exemple) :

```css
body {
    font-family: system-ui, sans-serif;
    background: #eceff1;
    margin: 0;
    min-height: 100vh;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
}

.carte {
    background: #fff;
    padding: 2rem 3rem;
    border-radius: 12px;
    box-shadow: 0 4px 16px rgba(0, 0, 0, 0.1);
}

h1 {
    margin-top: 0;
    color: #4527a0;
}

footer {
    margin-top: 1.5rem;
    font-size: 0.85rem;
    color: #607d8b;
}
```

Le chemin `href="style.css"` est relatif : il fonctionne parce que `style.css` est dans le même dossier que `profil.php`. Un élève qui ne voit pas son style a souvent mal nommé le fichier, ou l'a placé dans un autre dossier.

### Exercice 3.2 : La documentation de `date()`

`calendrier.php` :

```php
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Calendrier</title>
</head>
<body>
    <h1>Aujourd'hui</h1>
    <ul>
        <li>Jour de la semaine : <?= date('l') ?></li>
        <li>Numéro du jour dans la semaine : <?= date('N') ?></li>
        <li>Numéro de la semaine : <?= date('W') ?></li>
        <li>Nombre de jours du mois : <?= date('t') ?></li>
        <li>Année bissextile : <?= date('L') ?></li>
        <li>Date au format ISO 8601 : <?= date('c') ?></li>
    </ul>
</body>
</html>
```

Résultat le mardi 17 novembre 2026 :

```
Jour de la semaine : Tuesday
Numéro du jour dans la semaine : 2
Numéro de la semaine : 47
Nombre de jours du mois : 30
Année bissextile : 0
Date au format ISO 8601 : 2026-11-17T14:05:00+01:00
```

Points à surveiller :

- `w` (minuscule) donne aussi le jour de la semaine, mais de 0 pour dimanche à 6 pour samedi : la consigne demande `N` ;
- `D` donne l'abréviation (`Tue`), `l` (L minuscule) le nom complet ;
- le jour en français n'est pas possible avec `date()` seule : la question reviendra avec les tableaux en partie II (un tableau des noms de jours, indexé par `date('N')`).
