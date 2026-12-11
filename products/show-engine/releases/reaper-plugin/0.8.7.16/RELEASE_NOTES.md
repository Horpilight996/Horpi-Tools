# ShowEngine 0.8.7.16 – fejléc / óra

Alap: az elfogadott 0.8.7.15 ellenőrzött másolata. Csak a fejléc órája és az ehhez tartozó megjelenítési választó változott.

- TC és rendszeróra: közös, állandó betűméret, az idő saját területén középre igazítva; Live-ban arányosan nagyobb. A pillanatnyi számsor nem változtatja a méretet.
- Mute és FPS ugyanabban a jobb oldali helyen; egyszerre csak az egyik látszik. Az idő nem lóghat bele ebbe a helybe. Tört FPS érték megmarad.
- Customization / Clock type: normál, digitális, illetve ezek háttér nélküli változatai. Közös stíluskatalógus és meglévő profilmentés kezeli a választást.
- A háttér nélküli órán az idő és a jelzés viseli az állapotszínt; megállt TC folyamatos piros. Dobozos órán a háttér hordozza az állapotszínt.
- A többi fejlécikon rajzolása, sorrendje, mérete és kattintási funkciója változatlan.

A digitális számok natív rajzolt szegmensek, nincs új kép vagy betűkészlet. Közös óraelrendezés és rajzolás; nincs külön Standard/Live implementáció. 849 meglévő blokk változatlan. A fejlesztői részekből egyetlen önálló Lua készül.

Ellenőrzés: célzott offline rajzolási/geometriai próba, stílus mentése/validálása, Lua-fordítás és alapkód-összevetés sikeres. A vizuális mintán a betűmetrika közelítés; natív REAPER-működést Horpi ellenőrzi. REAPER nem indult, felhasználói projekt/profil nem módosult. Hub/feltöltés nem történt.

A Songs és további ablak-polish, Local autosave életciklusa, teljes Load/routing/startup ellenőrzése és külső telepítő frissítésének végleges folyamata külön feladat. Ezeket ez a kiadás nem zárja le.
