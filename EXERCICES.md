# Exercices progressifs

Travaillez dans un dossier `travail/` pour conserver vos propres essais. Les fichiers de référence du dépôt permettent ensuite de comparer vos résultats.

## Exercice 1 — Décrire une grille en XML

Créez un document `travail/ma-grille.xml` avec un élément racine `grille`, contenant les éléments `flotte` et `tirs`.

Chaque `navire` possède un identifiant `id`, un attribut `type` et une liste de `case`. Chaque case possède les attributs `colonne` et `ligne`. Un `tir` utilise les mêmes coordonnées.

Représentez la flotte suivante :

1. Un croiseur en A1, B1, C1 et D1.
2. Un contre-torpilleur en G3, G4 et G5.
3. Un sous-marin en B7 et C7.

Ajoutez des tirs en A1, G3, B7, C7 et J10.

Questions :

- Quelle différence y a-t-il entre un élément et un attribut ?
- Une case contenant un navire doit-elle être enregistrée une deuxième fois lorsqu'elle est touchée ?
- Pourquoi peut-on calculer l'effet d'un tir à partir des coordonnées ?

Résultat à retrouver : un croiseur touché, un contre-torpilleur touché, un sous-marin coulé et un tir à l'eau.

Référence : [exemples/grille-valide.xml](exemples/grille-valide.xml).

## Exercice 2 — Définir le schéma XSD

Créez `travail/ma-grille.xsd` pour vérifier la structure de votre document.

Le schéma doit imposer les contraintes suivantes :

- `grille` contient exactement un élément `flotte`, puis un élément `tirs`.
- Une flotte peut être vide ou contenir plusieurs navires.
- Un navire possède un identifiant obligatoire et unique.
- Le type appartient à la liste `porte-avions`, `croiseur`, `contre-torpilleur`, `sous-marin`.
- Une colonne est une lettre de A à J ; une ligne est un entier de 1 à 10.
- Chaque tir possède ses deux coordonnées et deux tirs ne peuvent pas viser la même case.
- Des cases répétées dans un navire restent représentables : elles seront signalées par le diagnostic du jeu.

Commande de vérification :

```sh
xmllint --nonet --noout --schema travail/ma-grille.xsd travail/ma-grille.xml
```

Questions :

- Pourquoi `grille-vide.xml` doit-il passer la validation XSD ?
- À quoi servent `minOccurs`, `maxOccurs` et `use="required"` ?
- Quelle différence y a-t-il entre `xs:ID` et `xs:string` ?
- Comment une clé portant sur `colonne` et `ligne` interdit-elle un tir répété ?

Référence : [schema/grille.xsd](schema/grille.xsd).

## Exercice 3 — Produire un diagnostic avec XSLT

Écrivez une transformation qui génère un rapport XML.

Commencez par compter les navires de chaque type. La flotte pédagogique attend un croiseur, un contre-torpilleur et un sous-marin. Elle n'attend aucun porte-avions.

Ajoutez ensuite les contrôles suivants :

1. La longueur de chaque navire correspond à son type.
2. Un navire ne contient pas deux fois la même case.
3. Ses cases sont alignées sur une ligne ou une colonne et sont consécutives.
4. Deux navires ne partagent pas une case.
5. Deux navires ne se touchent ni par un bord ni par un coin.

Pour comparer deux cases, associez A à 1, B à 2, etc. Deux cases distinctes se touchent si l'écart de leurs colonnes et l'écart de leurs lignes sont tous deux compris entre -1 et 1.

Si la grille est valide, indiquez pour chaque navire : `intact`, `touché` ou `touché-coulé`. Comptez les tirs à l'eau et indiquez si la partie est terminée.

Questions :

- Pourquoi le document `contact.xml` est-il valide pour le XSD, mais invalide pour le jeu ?
- Comment distinguer un chevauchement d'un contact par un coin ?
- Pourquoi faut-il comparer uniquement des navires différents ?
- Quel problème poserait un tir compté deux fois ?

Références : [transformations/diagnostic.xsl](transformations/diagnostic.xsl), [transformations/regles.xsl](transformations/regles.xsl) et [regles/flotte-attendue.xml](regles/flotte-attendue.xml).

La correction utilise des clés `xsl:key` pour retrouver rapidement les tirs et les cases occupées. Elle utilise aussi `exsl:node-set` pour réutiliser un rapport XML construit dans une variable XSLT 1.0.

## Exercice 4 — Dessiner la grille en SVG

Produisez une image SVG à partir du même document XML.

Le dessin doit comporter :

- Les 100 cases de la grille, les lettres des colonnes et les numéros des lignes.
- Une couleur pour les cases occupées par des navires.
- Une croix rouge pour un tir qui touche un navire.
- Un point bleu pour un tir à l'eau.
- Un titre, une légende et un résumé du diagnostic.

La correction utilise des appels récursifs de modèles XSLT pour parcourir les dix lignes et les dix colonnes, y compris les cases absentes du document XML.

Questions :

- Pourquoi faut-il dessiner aussi les cases qui n'apparaissent pas dans le XML ?
- Comment convertir une colonne et une ligne en coordonnées graphiques `x` et `y` ?
- Pourquoi un fichier SVG peut-il être vérifié par un outil XML ?

Référence : [transformations/grille-svg.xsl](transformations/grille-svg.xsl).

## Exercice 5 — Étendre la flotte et les exemples

Remplacez la flotte pédagogique par :

- Un porte-avions de 6 cases.
- Deux croiseurs de 4 cases chacun.
- Trois contre-torpilleurs de 3 cases chacun.
- Quatre sous-marins de 2 cases chacun.

Modifiez les quantités dans `regles/flotte-attendue.xml`, puis créez de nouveaux exemples adaptés. Les exemples et les résultats attendus fournis pour la petite flotte devront être mis à jour.

Adaptez aussi la disposition du résumé SVG pour afficher les dix navires sans chevauchement de texte : la correction de l'exercice 4 est dimensionnée pour la flotte pédagogique de trois navires.

Ajoutez au moins un cas valide, un navire manquant, un navire en trop, un contact diagonal, un chevauchement et une partie terminée.

Question finale : quels contrôles avez-vous confiés au XSD, lesquels avez-vous confiés au XSLT, et pourquoi ?
