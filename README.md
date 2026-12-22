# Bataille navale : petits exercices XML, XSD, XSLT et SVG

Un parcours d'entraînement en français pour comprendre comment décrire une grille de bataille navale, vérifier sa structure et produire une représentation graphique.

Les exercices sont dans [EXERCICES.md](EXERCICES.md). Les fichiers du dépôt constituent une correction de référence : essayez de résoudre chaque exercice avant de les consulter.

![Une grille valide avec des tirs](docs/apercu.svg)

## Objectifs

- Décrire une grille avec XML.
- Écrire un schéma XSD et vérifier un document XML.
- Distinguer une erreur de structure d'une erreur dans les règles du jeu.
- Utiliser XSLT pour produire un diagnostic et un dessin SVG.

## Règles de cette version d'entraînement

La grille comporte 10 lignes, numérotées de 1 à 10, et 10 colonnes, de A à J. La petite flotte attendue contient :

| Type | Quantité | Longueur par navire |
| --- | ---: | ---: |
| Croiseur | 1 | 4 cases |
| Contre-torpilleur | 1 | 3 cases |
| Sous-marin | 1 | 2 cases |

Un navire occupe des cases distinctes, alignées horizontalement ou verticalement et sans interruption. Deux navires différents ne peuvent ni se chevaucher ni se toucher, même par un coin.

Un tir désigne une case. S'il atteint une case occupée, il touche le navire ; si toutes les cases de ce navire ont été atteintes, le navire est touché-coulé. La partie est terminée lorsque tous les navires sont coulés.

La composition de la flotte se trouve dans [regles/flotte-attendue.xml](regles/flotte-attendue.xml). L'exercice 5 propose de passer à une flotte plus importante.

## Deux niveaux de validation

```text
Document XML
    |
    +-- XSD : structure, types, coordonnées, identifiants, tirs distincts
    |
    +-- XSLT : composition de la flotte, forme des navires, contacts
                    |
                    +-- rapport XML
                    +-- dessin SVG
```

Le schéma accepte une flotte vide, incomplète ou contenant des navires en contact : ces documents sont nécessaires pour tester les diagnostics du jeu. Un document valide par rapport au XSD peut donc décrire une grille invalide pour le jeu.

Cette séparation est un choix pédagogique du dépôt. Le schéma peut exprimer d'autres contraintes ; la répartition des contrôles dépend du modèle choisi.

## Prérequis

Il faut `xmllint`, `xsltproc` et `make`.

Sur macOS, vérifiez d'abord les outils disponibles :

```sh
xmllint --version
xsltproc --version
make --version
```

Sur Debian ou Ubuntu, les paquets correspondants sont :

```sh
sudo apt install libxml2-utils xsltproc make
```

Les transformations utilisent XSLT 1.0 et la fonction EXSLT `exsl:node-set`, prise en charge par `xsltproc`. La logique du jeu est écrite en XSLT ; le Makefile et le script de vérification servent à lancer les outils.

## Premiers essais

Depuis la racine du dépôt :

```sh
# Vérifier la structure XML par rapport au XSD.
make valider

# Afficher le diagnostic du jeu sous forme de XML.
make rapport

# Produire resultats/grille.svg, à ouvrir dans un navigateur.
make svg

# Vérifier tous les exemples et les résultats attendus.
make test
```

Pour étudier un autre exemple :

```sh
make rapport ENTREE=exemples/contact.xml
make svg ENTREE=exemples/partie-terminee.xml
```

Les commandes XML équivalentes sont :

```sh
xmllint --nonet --noout --schema schema/grille.xsd exemples/grille-valide.xml
xsltproc --nonet transformations/diagnostic.xsl exemples/grille-valide.xml
mkdir -p resultats
xsltproc --nonet --output resultats/grille.svg transformations/grille-svg.xsl exemples/grille-valide.xml
```

Validez toujours le document avec le XSD avant d'interpréter le diagnostic XSLT. Les cibles `rapport` et `svg` le font automatiquement ; une grille invalide pour le jeu produit un diagnostic, alors qu'une erreur XSD arrête ces commandes.

## Exemples

| Fichier | Valide pour le XSD ? | Résultat pour le jeu |
| --- | --- | --- |
| `grille-vide.xml` | Oui | Flotte incomplète |
| `flotte-incomplete.xml` | Oui | Sous-marin manquant |
| `grille-initiale.xml` | Oui | Tous les navires intacts, aucun tir |
| `grille-valide.xml` | Oui | Deux navires touchés, un sous-marin coulé, un tir à l'eau |
| `contact.xml` | Oui | Contact entre deux navires |
| `contact-diagonal.xml` | Oui | Contact uniquement par un coin |
| `chevauchement.xml` | Oui | Cases occupées par deux navires |
| `navire-malforme.xml` | Oui | Navire en diagonale |
| `partie-terminee.xml` | Oui | Tous les navires coulés, un tir à l'eau |
| `hors-schema.xml` | Non | Type de navire absent et coordonnées incorrectes |
| `tir-repete.xml` | Non | Deux tirs sur la même case |
| `case-repetee.xml` | Oui | Une même case apparaît deux fois dans un navire |
| `navire-discontinu.xml` | Oui | Une interruption dans un navire |
| `longueur-incorrecte.xml` | Oui | Longueur incorrecte pour le type annoncé |
| `identifiant-repete.xml` | Non | Identifiant de navire utilisé deux fois |

Le diagnostic n'annonce les états des navires, le nombre de tirs à l'eau et la fin de partie que si la grille respecte les règles du jeu.

## Organisation

```text
EXERCICES.md              Énoncés progressifs et questions de compréhension
schema/grille.xsd         Structure des documents XML
regles/flotte-attendue.xml Composition de la flotte pédagogique
exemples/                Cas corrects et cas incorrects
transformations/         Diagnostic, règles communes et dessin SVG
tests/verifier.sh        Vérifications automatiques des exemples
docs/apercu.svg          Aperçu produit à partir de grille-valide.xml
Makefile                 Commandes de travail
```

Ce dépôt est un support personnel d'entraînement, avec une flotte réduite et des règles explicites. Il ne constitue pas un corrigé officiel d'un enseignement.
