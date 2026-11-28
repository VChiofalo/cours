# Installation et configuration de l'environnement PHP

## 1. WampServer

WampServer est déjà installé sur votre poste : vous l'avez utilisé pour MySQL et phpMyAdmin pendant le cours de base de données. Son nom résume son contenu :

- **W** : Windows, le système sur lequel il tourne ;
- **A** : **Apache**, le serveur web ;
- **M** : **MySQL**, le serveur de base de données (WampServer propose aussi MariaDB, que nous n'utilisons pas) ;
- **P** : **PHP**.

WampServer installe donc sur votre poste un vrai serveur web, accessible uniquement depuis votre machine. Votre poste joue à la fois le rôle du client (le navigateur) et celui du serveur.

Après avoir lancé WampServer, regardez la couleur de son icône dans la barre des tâches :

| Couleur | Signification |
|---|---|
| Verte | Tous les services sont démarrés : tout est prêt |
| Orange | Une partie seulement des services est démarrée |
| Rouge | Aucun service n'est démarré |

Une icône qui reste orange vient souvent d'un autre logiciel qui occupe déjà le port utilisé par Apache (le port 80). Clic gauche sur l'icône, puis **Apache > Service administration > Tester le port 80** : WampServer indique quel logiciel l'utilise.

## 2. Le dossier `www` et l'adresse `localhost`

### 2.1. La racine du serveur

Apache sert les fichiers d'un dossier précis, la **racine du serveur**. Avec WampServer, c'est :

```
C:\wamp64\www
```

Dans le navigateur, cette racine correspond à l'adresse **`http://localhost`**. `localhost` désigne votre propre machine.

Le reste du chemin est identique sur le disque et dans l'adresse :

![Correspondance entre le dossier www et l'adresse localhost](img/wamp-dossier-url.png "Correspondance entre le dossier www et l'adresse localhost"){ style="display: block; margin: 0 auto" }

### 2.2. Organiser vos fichiers

Créez un dossier pour le cours, avec un sous-dossier par partie :

```
C:\wamp64\www\php-cours\
├── 1-intro\
├── 2-bases\
├── 3-formulaires\
└── …
```

Évitez les espaces et les accents dans les noms de dossiers et de fichiers : ils apparaissent dans les adresses et compliquent leur écriture.

### 2.3. Toujours passer par `http://localhost`

Un fichier PHP ne s'ouvre **jamais** par un double-clic. Le navigateur afficherait une adresse en `file:///`, lirait le fichier directement sur le disque, et Apache n'interviendrait pas : le code PHP ne serait pas exécuté. Selon le navigateur, vous verriez le code brut, une page incomplète, ou une proposition de téléchargement.

Tapez toujours l'adresse dans la barre du navigateur, par exemple :

```
http://localhost/php-cours/1-intro/bonjour.php
```

### 2.4. Le fichier `index.php`

Quand l'adresse désigne un dossier sans nom de fichier, Apache cherche dans ce dossier un fichier **`index.php`** (ou `index.html`) et l'affiche. Ces deux adresses affichent donc la même page :

```
http://localhost/php-cours/1-intro/
http://localhost/php-cours/1-intro/index.php
```

C'est pour cette raison que la page d'accueil d'un site s'appelle presque toujours `index.php`.

## 3. Choisir et vérifier la version de PHP

### 3.1. Choisir la version

WampServer installe plusieurs versions de PHP. Clic gauche sur l'icône, puis **PHP > Version** : la version cochée est celle qu'utilise Apache. Choisissez la version 8 la plus récente proposée. WampServer redémarre alors Apache.

### 3.2. La page `phpinfo()`

La fonction `phpinfo()` affiche une page qui détaille toute la configuration de PHP. Créez le fichier `C:\wamp64\www\php-cours\1-intro\info.php` :

```php
<?php
phpinfo();
```

Ouvrez `http://localhost/php-cours/1-intro/info.php`. Les informations les plus utiles :

| Ligne | Contenu |
|---|---|
| En haut de la page | La version de PHP |
| `Loaded Configuration File` | Le chemin du fichier `php.ini` réellement utilisé |
| `display_errors` | L'affichage des erreurs dans la page |
| `error_reporting` | Les types d'erreurs signalés |
| `date.timezone` | Le fuseau horaire utilisé par `date()` |

Utilisez `Ctrl + F` pour retrouver une ligne dans cette longue page.

Sur un vrai serveur en ligne, ne laissez jamais un fichier qui appelle `phpinfo()` : il donne à n'importe quel visiteur le détail de votre configuration.

## 4. Configurer PHP pour le développement : `php.ini`

La configuration de PHP est rangée dans un fichier texte, **`php.ini`**. Pour l'ouvrir : clic gauche sur l'icône de WampServer, puis **PHP > php.ini**. WampServer ouvre le fichier utilisé par Apache, celui de la ligne `Loaded Configuration File`.

Dans ce fichier :

- chaque réglage s'écrit `nom = valeur` ;
- une ligne qui commence par un point-virgule `;` est un commentaire, ignoré par PHP ;
- le même nom peut apparaître dans des commentaires d'explication : cherchez la ligne **sans** `;` au début.

Vérifiez ou modifiez ces trois réglages :

```ini
display_errors = On
error_reporting = E_ALL
date.timezone = "Europe/Paris"
```

| Réglage | Rôle |
|---|---|
| `display_errors = On` | Affiche les erreurs directement dans la page |
| `error_reporting = E_ALL` | Signale toutes les erreurs, même les moins graves |
| `date.timezone = "Europe/Paris"` | Donne à `date()` l'heure française, et non l'heure UTC |

Enregistrez le fichier, puis faites un clic gauche sur l'icône et choisissez **Redémarrer les services**. PHP ne relit `php.ini` qu'au redémarrage d'Apache. Rechargez ensuite `info.php` pour vérifier que les valeurs ont changé.

`display_errors = On` est réservé au développement. Sur un serveur en ligne, on le met à `Off` : les messages d'erreur révèlent des chemins de fichiers et des morceaux de code qu'un visiteur n'a pas à voir.

**Pratiquons !!** Rdv au fichier `exercices.md`, niveau 1.

## 5. Lire un message d'erreur

Une erreur PHP n'est pas un échec : c'est PHP qui vous indique où regarder. Prenons ce fichier `erreur.php`, où il manque un point-virgule à la ligne 2 :

```php
<?php
echo 'Bonjour'
echo 'à tous';
```

PHP affiche :

```
Parse error: syntax error, unexpected token "echo", expecting "," or ";"
in C:\wamp64\www\php-cours\1-intro\erreur.php on line 3
```

Un message d'erreur se lit toujours de la même façon :

| Partie | Ici |
|---|---|
| Le type d'erreur | `Parse error` : une erreur de syntaxe |
| La description | PHP a trouvé `echo` alors qu'il attendait `,` ou `;` |
| Le fichier | `C:\wamp64\www\php-cours\1-intro\erreur.php` |
| La ligne | `line 3` |

PHP indique la ligne 3, alors que l'oubli est à la fin de la ligne 2 : il ne s'aperçoit du problème qu'en lisant l'instruction suivante. **Quand la ligne indiquée semble correcte, regardez la ligne au-dessus.**

Les types d'erreurs que vous rencontrerez le plus souvent :

| Type | Conséquence | Exemple de cause |
|---|---|---|
| `Parse error` | Rien n'est exécuté : PHP n'a pas pu lire le fichier | Point-virgule oublié, guillemet ou accolade non fermés |
| `Fatal error` | L'exécution s'arrête à cet endroit | Appel d'une fonction qui n'existe pas |
| `Warning` | Un avertissement s'affiche, l'exécution continue | Utilisation d'une variable qui n'existe pas |
| `Deprecated` | Tout fonctionne, mais l'écriture est déconseillée et disparaîtra | Fonction ancienne |

Une **page blanche** sans aucun message signifie le plus souvent que `display_errors` est à `Off` : vérifiez votre `php.ini`.

## 6. L'éditeur : VS Code

Ouvrez le dossier `C:\wamp64\www\php-cours` dans VS Code (**Fichier > Ouvrir le dossier**). Vous travaillez ainsi directement dans la racine du serveur : il suffit d'enregistrer un fichier puis de recharger la page dans le navigateur.

Installez l'extension **PHP Intelephense**. Elle ajoute la complétion automatique, l'aide sur les fonctions de PHP au survol, et souligne de nombreuses erreurs avant même d'exécuter le fichier. Sa documentation recommande de désactiver l'extension intégrée à VS Code **PHP Language Features**, qui fait doublon : dans l'onglet Extensions, cherchez `@builtin php`.

**Pratiquons !!** Rdv au fichier `exercices.md`, niveaux 2 et 3.

---

© Vincent Chiofalo
