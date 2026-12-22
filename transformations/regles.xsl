<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:exsl="http://exslt.org/common"
  exclude-result-prefixes="exsl">

  <!-- Les clés utilisent la valeur numérique de la ligne : 01 et 1 désignent la même case. -->
  <xsl:key name="tirs-par-case" match="tir" use="concat(@colonne, ':', number(@ligne))"/>
  <xsl:key name="cases-par-position" match="navire/case" use="concat(@colonne, ':', number(@ligne))"/>

  <xsl:variable name="alphabet" select="'ABCDEFGHIJ'"/>
  <xsl:variable name="types" select="document('../regles/flotte-attendue.xml')/regles/type"/>

  <xsl:template name="construire-rapport">
    <xsl:param name="grille" select="/grille"/>
    <xsl:variable name="erreurs">
      <erreurs>
        <xsl:call-template name="verifier-regles">
          <xsl:with-param name="grille" select="$grille"/>
        </xsl:call-template>
      </erreurs>
    </xsl:variable>
    <xsl:variable name="liste" select="exsl:node-set($erreurs)/erreurs/erreur"/>

    <rapport valide="{not($liste)}">
      <erreurs><xsl:copy-of select="$liste"/></erreurs>
      <xsl:if test="not($liste)">
        <navires>
          <xsl:for-each select="$grille/flotte/navire">
            <xsl:variable name="touches" select="count(case[key('tirs-par-case', concat(@colonne, ':', number(@ligne)))])"/>
            <navire id="{@id}" type="{@type}" longueur="{count(case)}" touches="{$touches}">
              <xsl:attribute name="etat">
                <xsl:choose>
                  <xsl:when test="$touches = count(case)">touché-coulé</xsl:when>
                  <xsl:when test="$touches &gt; 0">touché</xsl:when>
                  <xsl:otherwise>intact</xsl:otherwise>
                </xsl:choose>
              </xsl:attribute>
            </navire>
          </xsl:for-each>
        </navires>
        <xsl:variable name="tirs-touches" select="count($grille/tirs/tir[key('cases-par-position', concat(@colonne, ':', number(@ligne)))])"/>
        <tirs total="{count($grille/tirs/tir)}" touches="{$tirs-touches}" eau="{count($grille/tirs/tir) - $tirs-touches}"/>
        <partie terminee="{not($grille/flotte/navire/case[not(key('tirs-par-case', concat(@colonne, ':', number(@ligne))))])}"/>
      </xsl:if>
    </rapport>
  </xsl:template>

  <xsl:template name="verifier-regles">
    <xsl:param name="grille"/>

    <!-- Comparer la composition de la flotte au document de règles. -->
    <xsl:for-each select="$types">
      <xsl:variable name="type" select="@nom"/>
      <xsl:variable name="trouve" select="count($grille/flotte/navire[@type = $type])"/>
      <xsl:if test="$trouve != number(@quantite)">
        <erreur code="composition" type="{@nom}" attendu="{@quantite}" trouve="{$trouve}">
          <xsl:text>Composition : </xsl:text><xsl:value-of select="@nom"/>
          <xsl:text>, attendu </xsl:text><xsl:value-of select="@quantite"/>
          <xsl:text>, trouvé </xsl:text><xsl:value-of select="$trouve"/><xsl:text>.</xsl:text>
        </erreur>
      </xsl:if>
    </xsl:for-each>

    <xsl:for-each select="$grille/flotte/navire">
      <xsl:variable name="navire" select="."/>
      <xsl:variable name="type" select="@type"/>
      <xsl:variable name="cases" select="case"/>
      <xsl:variable name="longueur" select="number($types[@nom = $type]/@longueur)"/>
      <xsl:variable name="premiere-ligne" select="number($cases[1]/@ligne)"/>
      <xsl:variable name="meme-ligne" select="not($cases[number(@ligne) != $premiere-ligne])"/>
      <xsl:variable name="meme-colonne" select="not($cases[@colonne != $cases[1]/@colonne])"/>

      <xsl:if test="count($cases) != $longueur">
        <erreur code="longueur" navire="{@id}" attendu="{$longueur}" trouve="{count($cases)}">
          <xsl:text>Longueur incorrecte pour </xsl:text><xsl:value-of select="@id"/><xsl:text>.</xsl:text>
        </erreur>
      </xsl:if>

      <xsl:for-each select="$cases">
        <xsl:variable name="colonne" select="@colonne"/>
        <xsl:variable name="ligne" select="number(@ligne)"/>
        <xsl:if test="preceding-sibling::case[@colonne = $colonne and number(@ligne) = $ligne]">
          <erreur code="case-repetee" navire="{$navire/@id}" position="{concat(@colonne, @ligne)}">
            <xsl:text>Case répétée dans </xsl:text><xsl:value-of select="$navire/@id"/>
            <xsl:text> : </xsl:text><xsl:value-of select="concat(@colonne, @ligne)"/><xsl:text>.</xsl:text>
          </erreur>
        </xsl:if>
      </xsl:for-each>

      <xsl:if test="count($cases) &gt; 1 and not($meme-ligne or $meme-colonne)">
        <erreur code="alignement" navire="{@id}">
          <xsl:text>Cases non alignées horizontalement ou verticalement pour </xsl:text>
          <xsl:value-of select="@id"/><xsl:text>.</xsl:text>
        </erreur>
      </xsl:if>

      <xsl:if test="count($cases) &gt; 1 and ($meme-ligne or $meme-colonne)">
        <xsl:variable name="minimum">
          <xsl:for-each select="$cases">
            <xsl:sort select="@colonne"/>
            <xsl:sort select="@ligne" data-type="number"/>
            <xsl:if test="position() = 1">
              <xsl:choose>
                <xsl:when test="$meme-ligne"><xsl:value-of select="string-length(substring-before($alphabet, @colonne)) + 1"/></xsl:when>
                <xsl:otherwise><xsl:value-of select="@ligne"/></xsl:otherwise>
              </xsl:choose>
            </xsl:if>
          </xsl:for-each>
        </xsl:variable>
        <xsl:variable name="maximum">
          <xsl:for-each select="$cases">
            <xsl:sort select="@colonne" order="descending"/>
            <xsl:sort select="@ligne" data-type="number" order="descending"/>
            <xsl:if test="position() = 1">
              <xsl:choose>
                <xsl:when test="$meme-ligne"><xsl:value-of select="string-length(substring-before($alphabet, @colonne)) + 1"/></xsl:when>
                <xsl:otherwise><xsl:value-of select="@ligne"/></xsl:otherwise>
              </xsl:choose>
            </xsl:if>
          </xsl:for-each>
        </xsl:variable>
        <xsl:if test="number($maximum) - number($minimum) + 1 != count($cases)">
          <erreur code="contiguite" navire="{@id}">
            <xsl:text>Les cases de </xsl:text><xsl:value-of select="@id"/><xsl:text> ne sont pas consécutives.</xsl:text>
          </erreur>
        </xsl:if>
      </xsl:if>

      <!-- Chaque paire de navires est examinée une seule fois. -->
      <xsl:for-each select="$cases">
        <xsl:variable name="case" select="."/>
        <xsl:variable name="colonne" select="string-length(substring-before($alphabet, @colonne)) + 1"/>
        <xsl:variable name="ligne" select="number(@ligne)"/>
        <xsl:for-each select="$navire/following-sibling::navire/case">
          <xsl:variable name="dx" select="string-length(substring-before($alphabet, @colonne)) + 1 - $colonne"/>
          <xsl:variable name="dy" select="number(@ligne) - $ligne"/>
          <xsl:choose>
            <xsl:when test="$dx = 0 and $dy = 0">
              <erreur code="chevauchement" navire1="{$navire/@id}" navire2="{../@id}" position="{concat(@colonne, @ligne)}">
                <xsl:text>Chevauchement entre </xsl:text><xsl:value-of select="$navire/@id"/>
                <xsl:text> et </xsl:text><xsl:value-of select="../@id"/>
                <xsl:text> en </xsl:text><xsl:value-of select="concat(@colonne, @ligne)"/><xsl:text>.</xsl:text>
              </erreur>
            </xsl:when>
            <xsl:when test="$dx &gt;= -1 and $dx &lt;= 1 and $dy &gt;= -1 and $dy &lt;= 1">
              <erreur code="contact" navire1="{$navire/@id}" navire2="{../@id}"
                position1="{concat($case/@colonne, $case/@ligne)}" position2="{concat(@colonne, @ligne)}">
                <xsl:text>Contact : </xsl:text><xsl:value-of select="$navire/@id"/>
                <xsl:text> (</xsl:text><xsl:value-of select="concat($case/@colonne, $case/@ligne)"/>
                <xsl:text>) et </xsl:text><xsl:value-of select="../@id"/>
                <xsl:text> (</xsl:text><xsl:value-of select="concat(@colonne, @ligne)"/><xsl:text>).</xsl:text>
              </erreur>
            </xsl:when>
          </xsl:choose>
        </xsl:for-each>
      </xsl:for-each>
    </xsl:for-each>
  </xsl:template>
</xsl:stylesheet>
