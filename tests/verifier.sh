#!/bin/sh
# Vérifier les exemples, les diagnostics et les dessins produits.
set -eu
cd "$(dirname "$0")/.."

for outil in xmllint xsltproc; do
    if ! command -v "$outil" >/dev/null 2>&1; then
        printf 'Outil manquant : %s\n' "$outil" >&2
        exit 1
    fi
done

mkdir -p resultats/tests

verifier_xpath() {
    fichier=$1
    expression=$2
    attendu=$3
    obtenu=$(xmllint --nonet --xpath "$expression" "$fichier")
    if [ "$obtenu" != "$attendu" ]; then
        printf 'ÉCHEC dans %s\nExpression : %s\nAttendu : %s\nObtenu : %s\n' "$fichier" "$expression" "$attendu" "$obtenu" >&2
        exit 1
    fi
}

for fichier in exemples/*.xml; do
    nom=$(basename "$fichier" .xml)
    case "$nom" in
        hors-schema|tir-repete|identifiant-repete)
            if xmllint --nonet --noout --schema schema/grille.xsd "$fichier" >resultats/tests/validation.log 2>&1; then
                printf 'ÉCHEC : le XSD aurait dû refuser %s\n' "$fichier" >&2
                exit 1
            fi
            printf 'OK : erreur XSD attendue pour %s\n' "$nom"
            ;;
        *)
            if ! xmllint --nonet --noout --schema schema/grille.xsd "$fichier" >resultats/tests/validation.log 2>&1; then
                cat resultats/tests/validation.log >&2
                exit 1
            fi
            xsltproc --nonet --output "resultats/tests/$nom.rapport.xml" transformations/diagnostic.xsl "$fichier"
            xsltproc --nonet --output "resultats/tests/$nom.svg" transformations/grille-svg.xsl "$fichier"
            xmllint --nonet --noout "resultats/tests/$nom.rapport.xml" "resultats/tests/$nom.svg"
            verifier_xpath "resultats/tests/$nom.svg" "count(//*[local-name()='g' and @data-position])" 100
            printf 'OK : XSD, rapport et SVG pour %s\n' "$nom"
            ;;
    esac
done

for nom in grille-initiale grille-valide partie-terminee; do
    verifier_xpath "resultats/tests/$nom.rapport.xml" 'string(/rapport/@valide)' true
    verifier_xpath "resultats/tests/$nom.rapport.xml" 'count(/rapport/erreurs/erreur)' 0
done

for nom in grille-vide flotte-incomplete contact contact-diagonal chevauchement navire-malforme case-repetee navire-discontinu longueur-incorrecte; do
    verifier_xpath "resultats/tests/$nom.rapport.xml" 'string(/rapport/@valide)' false
    verifier_xpath "resultats/tests/$nom.rapport.xml" 'count(/rapport/navires | /rapport/tirs | /rapport/partie)' 0
done

verifier_xpath resultats/tests/grille-vide.rapport.xml 'count(/rapport/erreurs/erreur[@code="composition"])' 3
verifier_xpath resultats/tests/flotte-incomplete.rapport.xml 'boolean(/rapport/erreurs/erreur[@code="composition" and @type="sous-marin" and @trouve="0"])' true
verifier_xpath resultats/tests/grille-initiale.rapport.xml 'count(/rapport/navires/navire[@etat="intact"])' 3
verifier_xpath resultats/tests/grille-initiale.rapport.xml 'string(/rapport/tirs/@total)' 0
verifier_xpath resultats/tests/grille-initiale.rapport.xml 'string(/rapport/partie/@terminee)' false
verifier_xpath resultats/tests/grille-valide.rapport.xml 'string(/rapport/navires/navire[@id="c1"]/@etat)' touché
verifier_xpath resultats/tests/grille-valide.rapport.xml 'string(/rapport/navires/navire[@id="t1"]/@etat)' touché
verifier_xpath resultats/tests/grille-valide.rapport.xml 'string(/rapport/navires/navire[@id="s1"]/@etat)' touché-coulé
verifier_xpath resultats/tests/grille-valide.rapport.xml 'string(/rapport/tirs/@touches)' 4
verifier_xpath resultats/tests/grille-valide.rapport.xml 'string(/rapport/tirs/@eau)' 1
verifier_xpath resultats/tests/grille-valide.rapport.xml 'string(/rapport/partie/@terminee)' false
verifier_xpath resultats/tests/contact.rapport.xml 'boolean(/rapport/erreurs/erreur[@code="contact" and @navire1="c1" and @navire2="t1" and @position1="D1" and @position2="D2"])' true
verifier_xpath resultats/tests/contact-diagonal.rapport.xml 'count(/rapport/erreurs/erreur[@code="contact"])' 1
verifier_xpath resultats/tests/contact-diagonal.rapport.xml 'boolean(/rapport/erreurs/erreur[@code="contact" and @position1="D1" and @position2="E2"])' true
verifier_xpath resultats/tests/chevauchement.rapport.xml 'boolean(/rapport/erreurs/erreur[@code="chevauchement" and @position="C1"])' true
verifier_xpath resultats/tests/navire-malforme.rapport.xml 'boolean(/rapport/erreurs/erreur[@code="alignement" and @navire="t1"])' true
verifier_xpath resultats/tests/case-repetee.rapport.xml 'boolean(/rapport/erreurs/erreur[@code="case-repetee" and @navire="c1"])' true
verifier_xpath resultats/tests/navire-discontinu.rapport.xml 'boolean(/rapport/erreurs/erreur[@code="contiguite" and @navire="c1"])' true
verifier_xpath resultats/tests/longueur-incorrecte.rapport.xml 'boolean(/rapport/erreurs/erreur[@code="longueur" and @navire="c1" and @trouve="3"])' true
verifier_xpath resultats/tests/partie-terminee.rapport.xml 'count(/rapport/navires/navire[@etat="touché-coulé"])' 3
verifier_xpath resultats/tests/partie-terminee.rapport.xml 'string(/rapport/tirs/@touches)' 9
verifier_xpath resultats/tests/partie-terminee.rapport.xml 'string(/rapport/tirs/@eau)' 1
verifier_xpath resultats/tests/partie-terminee.rapport.xml 'string(/rapport/partie/@terminee)' true

# Le dessin de la grille valide contient quatre impacts et un tir à l'eau.
verifier_xpath resultats/tests/grille-valide.svg "count(//*[local-name()='g' and @data-position]/*[local-name()='path'])" 4
verifier_xpath resultats/tests/grille-valide.svg "count(//*[local-name()='g' and @data-position]/*[local-name()='circle'])" 1

printf '%s\n' 'Toutes les vérifications ont réussi.'
