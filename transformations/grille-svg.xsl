<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:exsl="http://exslt.org/common"
  xmlns="http://www.w3.org/2000/svg"
  exclude-result-prefixes="exsl">

  <xsl:include href="regles.xsl"/>
  <xsl:output method="xml" encoding="UTF-8" indent="yes"/>
  <xsl:strip-space elements="*"/>

  <xsl:template match="/">
    <xsl:variable name="contenu-rapport"><xsl:call-template name="construire-rapport"/></xsl:variable>
    <xsl:variable name="rapport" select="exsl:node-set($contenu-rapport)/rapport"/>

    <svg width="800" height="590" viewBox="0 0 800 590" role="img" aria-labelledby="titre description">
      <title id="titre"><xsl:value-of select="grille/@titre"/></title>
      <desc id="description">Grille de bataille navale de dix lignes et dix colonnes, avec les navires, les tirs et le diagnostic.</desc>
      <rect width="800" height="590" rx="16" fill="#f7fafc"/>
      <g font-family="Arial, sans-serif" fill="#18334f">
        <text x="28" y="35" font-size="21" font-weight="bold"><xsl:value-of select="grille/@titre"/></text>
        <xsl:call-template name="dessiner-lignes"/>

        <text x="515" y="85" font-size="18" font-weight="bold">
          <xsl:choose>
            <xsl:when test="$rapport/@valide = 'true'">Grille valide</xsl:when>
            <xsl:otherwise>Grille invalide</xsl:otherwise>
          </xsl:choose>
        </text>
        <xsl:choose>
          <xsl:when test="$rapport/@valide = 'true'">
            <xsl:for-each select="$rapport/navires/navire">
              <text x="515" y="{130 + (position() - 1) * 55}" font-size="13" font-weight="bold"><xsl:value-of select="@type"/></text>
              <text x="515" y="{150 + (position() - 1) * 55}" font-size="13">
                <xsl:value-of select="@id"/><xsl:text> : </xsl:text><xsl:value-of select="@etat"/>
                <xsl:text> (</xsl:text><xsl:value-of select="@touches"/><xsl:text>/</xsl:text><xsl:value-of select="@longueur"/><xsl:text>)</xsl:text>
              </text>
            </xsl:for-each>
            <text x="515" y="335" font-size="14">Tirs à l'eau : <xsl:value-of select="$rapport/tirs/@eau"/></text>
            <text x="515" y="365" font-size="14" font-weight="bold">
              <xsl:choose>
                <xsl:when test="$rapport/partie/@terminee = 'true'">Partie terminée</xsl:when>
                <xsl:otherwise>Partie en cours</xsl:otherwise>
              </xsl:choose>
            </text>
          </xsl:when>
          <xsl:otherwise>
            <text x="515" y="115" font-size="13"><xsl:value-of select="count($rapport/erreurs/erreur)"/> problème(s) détecté(s).</text>
            <xsl:for-each select="$rapport/erreurs/erreur[position() &lt;= 6]">
              <text x="515" y="{150 + (position() - 1) * 43}" font-size="12" font-weight="bold"><xsl:value-of select="@code"/></text>
              <text x="515" y="{167 + (position() - 1) * 43}" font-size="11">
                <xsl:value-of select="@type | @navire | @navire1"/>
                <xsl:if test="@navire2"><xsl:text> / </xsl:text><xsl:value-of select="@navire2"/></xsl:if>
                <xsl:if test="@position"><xsl:text> : </xsl:text><xsl:value-of select="@position"/></xsl:if>
                <xsl:if test="@position1"><xsl:text> : </xsl:text><xsl:value-of select="@position1"/><xsl:text> / </xsl:text><xsl:value-of select="@position2"/></xsl:if>
              </text>
            </xsl:for-each>
            <text x="515" y="435" font-size="11">Détails : consulter le rapport XML.</text>
          </xsl:otherwise>
        </xsl:choose>

        <rect x="55" y="525" width="17" height="17" fill="#9fb5d0"/>
        <text x="80" y="539" font-size="13">Navire</text>
        <path d="M 175 527 L 188 540 M 188 527 L 175 540" stroke="#c23b3b" stroke-width="3"/>
        <text x="198" y="539" font-size="13">Touché</text>
        <circle cx="300" cy="534" r="5" fill="#2184b6"/>
        <text x="314" y="539" font-size="13">À l'eau</text>
        <text x="55" y="570" font-size="11">Exercices XML · XSD · XSLT · SVG</text>
      </g>
    </svg>
  </xsl:template>

  <xsl:template name="dessiner-lignes">
    <xsl:param name="ligne" select="1"/>
    <xsl:if test="$ligne &lt;= 10">
      <text x="38" y="{75 + ($ligne - 1) * 42 + 27}" text-anchor="middle" font-size="14"><xsl:value-of select="$ligne"/></text>
      <xsl:call-template name="dessiner-colonnes"><xsl:with-param name="ligne" select="$ligne"/></xsl:call-template>
      <xsl:call-template name="dessiner-lignes"><xsl:with-param name="ligne" select="$ligne + 1"/></xsl:call-template>
    </xsl:if>
  </xsl:template>

  <xsl:template name="dessiner-colonnes">
    <xsl:param name="ligne"/>
    <xsl:param name="colonne" select="1"/>
    <xsl:if test="$colonne &lt;= 10">
      <xsl:variable name="lettre" select="substring($alphabet, $colonne, 1)"/>
      <xsl:variable name="occupation" select="key('cases-par-position', concat($lettre, ':', $ligne))"/>
      <xsl:variable name="tir" select="key('tirs-par-case', concat($lettre, ':', $ligne))"/>
      <xsl:variable name="x" select="55 + ($colonne - 1) * 42"/>
      <xsl:variable name="y" select="75 + ($ligne - 1) * 42"/>
      <xsl:if test="$ligne = 1"><text x="{$x + 21}" y="63" text-anchor="middle" font-size="14"><xsl:value-of select="$lettre"/></text></xsl:if>
      <g data-position="{concat($lettre, $ligne)}">
        <title><xsl:value-of select="concat($lettre, $ligne)"/><xsl:if test="$occupation"><xsl:text> : </xsl:text><xsl:value-of select="$occupation[1]/../@id"/></xsl:if></title>
        <rect x="{$x}" y="{$y}" width="42" height="42" stroke="#a8b8c5" stroke-width="1">
          <xsl:attribute name="fill">
            <xsl:choose>
              <xsl:when test="count($occupation) &gt; 1">#f1a4a4</xsl:when>
              <xsl:when test="$occupation">#9fb5d0</xsl:when>
              <xsl:otherwise>#ffffff</xsl:otherwise>
            </xsl:choose>
          </xsl:attribute>
        </rect>
        <xsl:if test="$occupation"><text x="{$x + 4}" y="{$y + 11}" font-size="9"><xsl:value-of select="$occupation[1]/../@id"/></text></xsl:if>
        <xsl:if test="$tir">
          <xsl:choose>
            <xsl:when test="$occupation"><path d="M {$x + 13} {$y + 13} L {$x + 30} {$y + 30} M {$x + 30} {$y + 13} L {$x + 13} {$y + 30}" stroke="#c23b3b" stroke-width="3"/></xsl:when>
            <xsl:otherwise><circle cx="{$x + 21}" cy="{$y + 21}" r="5" fill="#2184b6"/></xsl:otherwise>
          </xsl:choose>
        </xsl:if>
      </g>
      <xsl:call-template name="dessiner-colonnes">
        <xsl:with-param name="ligne" select="$ligne"/>
        <xsl:with-param name="colonne" select="$colonne + 1"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>
</xsl:stylesheet>
