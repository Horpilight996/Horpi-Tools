# ShowEngine 0.8.7.23 – Create/Edit közös rács és kis görgetőfogantyú

Alap: 0.8.7.22 hash-ellenőrzött másolata. A .22 felhasználói visszajelzése „majdnem ok”; újraindulási hiba nem jelentkezett, a megmaradt megjegyzés a Songs görgető mérete/hover-hit területe. Ezt a Create/Edit GUI-körrel együtt javítjuk.

## Kifejezett aktuális szabály

Az „egyszerre csak egy Create/Edit/Version ablak lehet” szabályt NEM aktiváltuk. Csak mindhárom felület felhasználói elfogadása után jöhet. Az ablaknyitási és dalmódosítási függvények byte-azonosak az alappal. Create és Edit összehasonlítható egymás mellett. A Version továbbra is a meglévő Edit-ablakállapotot használja; a három teljesen különálló ablakhoz szükséges szétválasztás nem történt meg ebben a körben. Nem került be új automatikus bezárás.

## Create / Edit

- A meglévő song_form_grid egyetlen gazda adja a fejléc és a hat egyenlő metrika/import oszlop geometriáját. A fejléc név/verziónév/verziómegjegyzés mezői a valós táblaoszlopokhoz igazodnak, nem másik külön szélességképlethez. A három oszlopnyi beviteli mező valós natív széleit is ellenőriztük.
- A verziójelölés a normál, 26 px magas beviteli mező belsejében marad; nem kap magasabb elődobozt. HD Split a jobb oldali kétsávos területen középre kerül, keskeny meglévő vezérlővel.
- A HD Split jelenlegi íve és elhelyezése megmarad; kizárólag a közös félíves típus sínje/fogantyúja/jelölői 12%-kal vastagabbak. A másik íves típus (System kör) nem változik. A választott állás fölött meglévő rövid lokalizált jelentés jelenik meg tooltipként (Left HD / Right TC, fordítva, illetve Keep stereo). Nincs új magyarázó panel.
- Az alsó négy művelet a tényleges tartalomszélességből kap egyforma méretet és meglévő 22 px magas gombsablont. Az Edit előző/következő sora is a tényleges szélességhez igazodik. Fix szélesség, natív automatikus tartalommagasság, kézi resize tiltva.
- Az Edit meglévő felülírás-figyelmeztetése a közös, kompakt egyikonos note sablont használja, és csak valóban kiválasztott importfájl esetén látszik. A figyelmeztetés szövege és importművelete nem változott.
- A native Begin/End akkor is páros marad, ha egy ablak tartalma éppen nem látható. A metrika/import táblák központi CellPadding adata explicit bekötve.

A közös fejlécet a Create Version is átveszi. A nagy Version-táblák elrendezése/logikája változatlan: a korábbi label/media szélességeket ugyanaz a gridgazda változatlan értékkel adja vissza. Markermásolás, MIDI-másolás és all/none átalakítás a következő Version-kör része.

## Songs görgető

A korábbi arányosan hosszú fogantyú és teljes magasságú InvisibleButton helyett a látható fogantyú fixen 32 alapképpont magas és 6 px széles (Live-ban a meglévő 1.5 skála). A 10 px széles megfogható terület is csak ennek a rövid fogantyúnak a magasságára terjed ki; nem világosodik a teljes sáv, és a sáv többi része nem fogja el a dalgombot. Az aktív húzás a fogantyún kívül is folytatható. A kis méret és a hit-query ugyanabból a meglévő ui_overlay_scrollbar gazdából jön, nincs külön második geometriai implementáció. A .22 natív Dummy extent-fix megmarad.

## Ellenőrzés

Izolált valódi Dear ImGui-motorral, ablak/platformbackend/GPU és REAPER nélkül a tényleges Create/Edit Lua rendererek három közös keretben lefutottak. Hat metrika/import oszlop szélessége mindkét formában azonos, a fejléc mezőszélei ténylegesen illeszkednek, láblécgombok valós szélessége egyezik, beviteli magasság26, prefix belül. A kis fogantyú hit-query csak a rövid fogantyút adja, a teljes stripet nem. Az összes functions alatti üzleti/nyitási függvény változatlan; a Version nagy táblájában kizárólag a közös grid visszatérési adatainak megfeleltetése változott.

Ez nem REAPER-natív tanúsítás; a valódi megjelenés, profilbeállítások és egérkezelés Horpinál ellenőrizendők. REAPER nem indult, felhasználói fájl/profil/projekt nem módosult, Hub/feltöltés nem történt. Candidate és kiadott Lua azonos, az előző release változatlan.

A fejléc órája, Live ikon, főablakmagasság és Songs szakaszok nem változtak. Nyelvi nagy kör továbbra is a végén. „Csak egy ablak” aktiválás kizárólag mindhárom felület későbbi elfogadása után.
