<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
 xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink">
 <xsl:output method="xml" encoding="UTF-8"/>
 <xsl:decimal-format name="pl" decimal-separator="," grouping-separator=" "/>
 <!-- Sumowanie kolejnych produktów: netto albo VAT. -->
 <xsl:template name="suma">
  <xsl:param name="p"/><xsl:param name="podatek" select="false()"/>
  <xsl:param name="wynik" select="0"/>
  <xsl:choose>
   <xsl:when test="not($p)"><xsl:value-of select="$wynik"/></xsl:when>
   <xsl:otherwise>
    <xsl:variable name="netto" select="round($p[1]/ilosc * $p[1]/cena * 100) div 100"/>
    <xsl:call-template name="suma">
     <xsl:with-param name="p" select="$p[position() > 1]"/>
     <xsl:with-param name="podatek" select="$podatek"/>
     <xsl:with-param name="wynik" select="$wynik + $netto * not($podatek) + round($netto * $p[1]/vat) div 100 * $podatek"/>
    </xsl:call-template>
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 <xsl:template match="/faktura">
  <xsl:variable name="p" select="produkty/produkt"/>
  <xsl:variable name="n" select="count($p)"/>
  <xsl:variable name="dol" select="399 + 38 * $n"/>
  <xsl:variable name="netto"><xsl:call-template name="suma"><xsl:with-param name="p" select="$p"/></xsl:call-template></xsl:variable>
  <xsl:variable name="vat"><xsl:call-template name="suma"><xsl:with-param name="p" select="$p"/><xsl:with-param name="podatek" select="true()"/></xsl:call-template></xsl:variable>
  <svg width="100%" viewBox="0 0 1447 {$dol + 435}" font-family="Arial" font-size="18" fill="#222">
   <defs><image id="formularz" xlink:href="faktura.jpg" width="1447" height="1024" preserveAspectRatio="none"/></defs>
   <!-- Góra zdjęcia i dane. -->
   <svg width="1447" height="399" viewBox="0 0 1447 399" overflow="hidden"><use xlink:href="#formularz"/></svg>
   <text x="560" y="174"><xsl:value-of select="numer"/></text>
   <text x="960" y="94"><xsl:value-of select="miejscowosc"/></text>
   <text x="215" y="49"><xsl:value-of select="sprzedawca"/></text>
   <text x="350" y="253"><xsl:value-of select="nabywca"/></text>
   <!-- Jeden wiersz zdjęcia dla każdego produktu. -->
   <xsl:for-each select="$p">
    <xsl:variable name="net" select="round(ilosc * cena * 100) div 100"/>
    <xsl:variable name="tax" select="round($net * vat) div 100"/>
    <g transform="translate(0,{399 + (position()-1)*38})">
     <svg width="1447" height="38" viewBox="0 399 1447 38" overflow="hidden"><use xlink:href="#formularz"/></svg>
     <text x="117" y="25" text-anchor="middle"><xsl:value-of select="position()"/></text>
     <text x="142" y="25"><xsl:value-of select="nazwa"/></text>
     <text x="590" y="25">szt.</text>
     <text x="680" y="25"><xsl:value-of select="ilosc"/></text>
     <text x="810" y="25" text-anchor="end"><xsl:value-of select="floor(round((cena) * 100) div 100)"/></text>
     <text x="845" y="25" text-anchor="middle"><xsl:value-of select="format-number(round((cena) * 100) mod 100, '00')"/></text>
     <text x="953" y="25" text-anchor="end"><xsl:value-of select="floor(round(($net) * 100) div 100)"/></text>
     <text x="988" y="25" text-anchor="middle"><xsl:value-of select="format-number(round(($net) * 100) mod 100, '00')"/></text>
     <text x="1160" y="25" text-anchor="end"><xsl:value-of select="floor(round(($tax) * 100) div 100)"/></text>
     <text x="1195" y="25" text-anchor="middle"><xsl:value-of select="format-number(round(($tax) * 100) mod 100, '00')"/></text>
     <text x="1318" y="25" text-anchor="end"><xsl:value-of select="floor(round(($net + $tax) * 100) div 100)"/></text>
     <text x="1353" y="25" text-anchor="middle"><xsl:value-of select="format-number(round(($net + $tax) * 100) mod 100, '00')"/></text>
     <text x="1048" y="25" text-anchor="middle"><xsl:value-of select="vat"/>%</text>
    </g>
   </xsl:for-each>
   <!-- Dół zdjęcia przesuwa się wraz z tabelą. -->
   <g transform="translate(0,{$dol})">
    <svg width="1447" height="435" viewBox="0 589 1447 435" overflow="hidden"><use xlink:href="#formularz"/></svg>
    <text x="190" y="50">przelew</text>
    <text x="320" y="189" text-anchor="end"><xsl:value-of select="floor(round((number($netto)+number($vat)) * 100) div 100)"/></text>
    <text x="405" y="189" text-anchor="middle"><xsl:value-of select="format-number(round((number($netto)+number($vat)) * 100) mod 100, '00')"/></text>
    <text x="950" y="266" text-anchor="end"><xsl:value-of select="floor(round((number($netto)) * 100) div 100)"/></text>
    <text x="988" y="266" text-anchor="middle"><xsl:value-of select="format-number(round((number($netto)) * 100) mod 100, '00')"/></text>
    <text x="1160" y="266" text-anchor="end"><xsl:value-of select="floor(round((number($vat)) * 100) div 100)"/></text>
    <text x="1195" y="266" text-anchor="middle"><xsl:value-of select="format-number(round((number($vat)) * 100) mod 100, '00')"/></text>
    <text x="1318" y="266" text-anchor="end"><xsl:value-of select="floor(round((number($netto)+number($vat)) * 100) div 100)"/></text>
    <text x="1353" y="266" text-anchor="middle"><xsl:value-of select="format-number(round((number($netto)+number($vat)) * 100) mod 100, '00')"/></text>
   </g>
  </svg>
 </xsl:template>
</xsl:stylesheet>