ENTREE ?= exemples/grille-valide.xml

.PHONY: aide valider rapport svg test apercu

aide:
	@printf '%s\n' 'make valider : vérifier le XML avec le XSD' 'make rapport : afficher le diagnostic XML' 'make svg : produire resultats/grille.svg' 'make test : vérifier tous les exemples' 'ENTREE=exemples/contact.xml : choisir un autre document'

valider:
	xmllint --nonet --noout --schema schema/grille.xsd "$(ENTREE)"

rapport: valider
	xsltproc --nonet transformations/diagnostic.xsl "$(ENTREE)"

svg: valider
	mkdir -p resultats
	xsltproc --nonet --output resultats/grille.svg transformations/grille-svg.xsl "$(ENTREE)"
	@printf '%s\n' 'Image produite : resultats/grille.svg'

test:
	sh tests/verifier.sh

apercu:
	xmllint --nonet --noout --schema schema/grille.xsd exemples/grille-valide.xml
	mkdir -p docs
	xsltproc --nonet --output docs/apercu.svg transformations/grille-svg.xsl exemples/grille-valide.xml
