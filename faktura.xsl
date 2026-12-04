<?xml version="1.0" encoding="UTF-8"?>
<!--
  Tło = oryginalne zdjęcie faktura.webp (460x650 px), pokazane w skali 2x (920x1300).
  Zdjęcie jest cięte na 3 części, każda to ten sam plik przesunięty background-position:
    1) GÓRA   - y 0..198    (nagłówek, sprzedawca, nabywca, nagłówek tabeli)
    2) WIERSZ - y 216..232  (jeden wiersz tabeli; powtarzany dla każdej pozycji)
    3) DÓŁ    - y 531..650  (RAZEM, słownie, podpis)
  Dzięki temu tabela rozszerza się dynamicznie, a tło nadal jest zdjęciem formularza.
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
  <xsl:output method="html" encoding="UTF-8" indent="yes"/>
  <xsl:decimal-format name="pl" decimal-separator="," grouping-separator=" "/>

  <!-- ile wierszy ma mieć formularz minimum (na zdjęciu mieści się ok. 20) -->
  <xsl:variable name="minWierszy" select="20"/>

  <!-- rekurencyjna suma ilosc*cena (XSLT 1.0 nie ma sum() z wyrażenia) -->
  <xsl:template name="suma">
    <xsl:param name="nodes"/>
    <xsl:param name="acc" select="0"/>
    <xsl:choose>
      <xsl:when test="$nodes">
        <xsl:call-template name="suma">
          <xsl:with-param name="nodes" select="$nodes[position() &gt; 1]"/>
          <xsl:with-param name="acc" select="$acc + $nodes[1]/ilosc * $nodes[1]/cena"/>
        </xsl:call-template>
      </xsl:when>
      <xsl:otherwise><xsl:value-of select="$acc"/></xsl:otherwise>
    </xsl:choose>
  </xsl:template>

  <!-- kwota rozbita na dwa pola: zł i gr -->
  <xsl:template name="kwota">
    <xsl:param name="v"/>
    <xsl:param name="klasaZl"/>
    <xsl:param name="klasaGr"/>
    <xsl:variable name="f" select="format-number($v, '0.00')"/>
    <div class="p {$klasaZl} r"><xsl:value-of select="substring-before($f, '.')"/></div>
    <div class="p {$klasaGr}"><xsl:value-of select="substring-after($f, '.')"/></div>
  </xsl:template>

  <!-- puste wiersze dopełniające formularz -->
  <xsl:template name="puste">
    <xsl:param name="n"/>
    <xsl:if test="$n &gt; 0">
      <div class="wiersz"></div>
      <xsl:call-template name="puste">
        <xsl:with-param name="n" select="$n - 1"/>
      </xsl:call-template>
    </xsl:if>
  </xsl:template>

  <xsl:template match="/faktura">
    <xsl:variable name="netto">
      <xsl:call-template name="suma">
        <xsl:with-param name="nodes" select="pozycje/pozycja"/>
      </xsl:call-template>
    </xsl:variable>
    <xsl:variable name="vat" select="$netto * stawkaVat div 100"/>
    <xsl:variable name="brutto" select="$netto + $vat"/>

    <html>
      <head>
        <meta charset="UTF-8"/>
        <title>Rachunek nr <xsl:value-of select="numer"/></title>
        <style>
          body { margin:0; padding:20px 0; background:#ccc; font-family:Arial,sans-serif; color:#111; }
          .kartka { width:920px; margin:0 auto; background:#fff; box-shadow:0 2px 10px rgba(0,0,0,.4); }

          /* trzy kawałki tego samego zdjęcia */
          .gora   { position:relative; height:396px;
                    background:url(faktura.webp) 0 0 / 920px 1300px no-repeat; }
          .wiersz { position:relative; height:33px;
                    background:url(faktura.webp) 0 -432px / 920px 1300px; }
          .dol    { position:relative; height:238px;
                    background:url(faktura.webp) 0 -1062px / 920px 1300px no-repeat; }

          /* pola nałożone na zdjęcie */
          .p { position:absolute; font-size:15px; overflow:hidden; box-sizing:border-box; }
          .r { text-align:right; padding-right:5px; }
          .c { text-align:center; }

          /* górne pola (współrzędne = piksele zdjęcia x 2) */
          .s-nazwa  { left:134px; top:64px;  width:230px; height:56px; font-size:14px; }
          .s-adres  { left:128px; top:134px; width:236px; height:56px; font-size:14px; }
          .s-nip    { left:140px; top:196px; width:224px; height:20px; font-size:14px; }
          .miasto   { left:386px; top:64px;  width:226px; height:22px; }
          .data     { left:666px; top:64px;  width:126px; height:22px; }
          .rok      { left:826px; top:64px;  width:36px;  height:22px; }
          .numer    { left:722px; top:94px;  width:150px; height:36px; font-size:24px; font-weight:bold; line-height:36px; }
          .bank     { left:386px; top:160px; width:200px; height:22px; }
          .zaplata  { left:592px; top:160px; width:110px; height:22px; }
          .termin   { left:712px; top:160px; width:162px; height:22px; }
          .konto    { left:446px; top:206px; width:428px; height:22px; }
          .n-nazwa  { left:94px;  top:260px; width:766px; height:28px; font-size:16px; }
          .n-adres  { left:94px;  top:314px; width:500px; height:24px; font-size:16px; }
          .n-nip    { left:606px; top:314px; width:260px; height:24px; font-size:16px; }
          .skresl   { position:absolute; height:2px; background:#7a1b4b; top:48px; }

          /* kolumny tabeli (zdjęcie x 2) */
          .p.lp   { left:60px;  width:34px;  text-align:center; }
          .p.nazwa{ left:100px; width:372px; padding-left:2px; }
          .p.jm   { left:476px; width:40px;  text-align:center; font-size:12px; }
          .p.il   { left:518px; width:98px;  text-align:center; }
          .p.czl  { left:618px; width:74px; }
          .p.cgr  { left:698px; width:30px; }
          .p.wzl  { left:730px; width:110px; }
          .p.wgr  { left:846px; width:30px; }
          .wiersz .p { top:0; height:31px; line-height:31px; }

          /* dół */
          .razem-zl { left:690px; top:6px; width:150px; height:42px; line-height:42px; font-size:22px; font-weight:bold; }
          .razem-gr { left:846px; top:6px; width:30px;  height:42px; line-height:42px; font-size:16px; font-weight:bold; }
          .podsum   { left:548px; top:66px; width:326px; height:84px; font-size:15px; line-height:26px; }
          .podsum span { display:inline-block; width:140px; }
          .podsum b { font-size:16px; }
        </style>
      </head>
      <body>
        <div class="kartka">

          <!-- ===== GÓRA: zdjęcie + dane ===== -->
          <div class="gora">
            <div class="p s-nazwa"><xsl:value-of select="sprzedawca/nazwa"/></div>
            <div class="p s-adres"><xsl:value-of select="sprzedawca/adres"/></div>
            <div class="p s-nip"><xsl:value-of select="sprzedawca/nip"/></div>

            <div class="p miasto c"><xsl:value-of select="miejscowosc"/></div>
            <div class="p data c"><xsl:value-of select="data"/></div>
            <div class="p rok c"><xsl:value-of select="substring(rok, 3, 2)"/></div>
            <div class="p numer"><xsl:value-of select="numer"/></div>

            <div class="p bank"><xsl:value-of select="sprzedawca/bank"/></div>
            <div class="p zaplata c"><xsl:value-of select="sprzedawca/sposobZaplaty"/></div>
            <div class="p termin c"><xsl:value-of select="sprzedawca/terminZaplaty"/></div>
            <div class="p konto"><xsl:value-of select="sprzedawca/konto"/></div>

            <div class="p n-nazwa"><xsl:value-of select="nabywca/nazwa"/></div>
            <div class="p n-adres"><xsl:value-of select="nabywca/adres"/></div>
            <div class="p n-nip"><xsl:value-of select="nabywca/nip"/></div>

            <!-- skreślenie niepotrzebnego: ORYGINAŁ / KOPIA -->
            <xsl:choose>
              <xsl:when test="typ = 'KOPIA'">
                <div class="skresl" style="left:738px;width:82px;"></div>
              </xsl:when>
              <xsl:otherwise>
                <div class="skresl" style="left:824px;width:52px;"></div>
              </xsl:otherwise>
            </xsl:choose>
          </div>

          <!-- ===== WIERSZE TABELI: jedna pozycja = jeden kawałek zdjęcia ===== -->
          <xsl:for-each select="pozycje/pozycja">
            <div class="wiersz">
              <div class="p lp"><xsl:value-of select="position()"/></div>
              <div class="p nazwa"><xsl:value-of select="nazwa"/></div>
              <div class="p jm"><xsl:value-of select="jm"/></div>
              <div class="p il"><xsl:value-of select="ilosc"/></div>
              <xsl:call-template name="kwota">
                <xsl:with-param name="v" select="cena"/>
                <xsl:with-param name="klasaZl" select="'czl'"/>
                <xsl:with-param name="klasaGr" select="'cgr'"/>
              </xsl:call-template>
              <xsl:call-template name="kwota">
                <xsl:with-param name="v" select="ilosc * cena"/>
                <xsl:with-param name="klasaZl" select="'wzl'"/>
                <xsl:with-param name="klasaGr" select="'wgr'"/>
              </xsl:call-template>
            </div>
          </xsl:for-each>

          <!-- puste wiersze, gdy pozycji jest mało -->
          <xsl:call-template name="puste">
            <xsl:with-param name="n" select="$minWierszy - count(pozycje/pozycja)"/>
          </xsl:call-template>

          <!-- ===== DÓŁ: RAZEM, suma i podatek ===== -->
          <div class="dol">
            <xsl:call-template name="kwota">
              <xsl:with-param name="v" select="$brutto"/>
              <xsl:with-param name="klasaZl" select="'razem-zl'"/>
              <xsl:with-param name="klasaGr" select="'razem-gr'"/>
            </xsl:call-template>

            <div class="p podsum">
              <span>Razem netto:</span><b><xsl:value-of select="format-number($netto, '0.00')"/> zł</b><br/>
              <span>Podatek VAT <xsl:value-of select="stawkaVat"/>%:</span><b><xsl:value-of select="format-number($vat, '0.00')"/> zł</b><br/>
              <span>Razem brutto:</span><b><xsl:value-of select="format-number($brutto, '0.00')"/> zł</b>
            </div>
          </div>

        </div>
      </body>
    </html>
  </xsl:template>
</xsl:stylesheet>
