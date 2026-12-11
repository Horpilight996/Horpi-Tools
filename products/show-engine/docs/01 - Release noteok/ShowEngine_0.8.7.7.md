# ShowEngine 0.8.7.7 – R3 kódrendezés

Alap: a 0.8.7.6 ellenőrzött másolata. Egyetlen önálló Lua, külső forrásmodul nélkül.

## Tényleges változás

- A médiaimport és generátor-/itemműveletek saját főműveleti részbe kerültek a vegyes REAPER-segédek közül. A média-/MIDI-dekódolás és rendszerfájl-választás külön integrációs gazdát kapott.
- Külön rész kezeli a Remote-vezérlést, a Remote-exportot, a protokollkódolókat, a háttér-worker forrásszövegeit és a Remote alapadatait. A korai betöltéshez szükséges késleltetett definíció és minden adatfeltöltés eredeti sorrendje megmaradt.
- Az exportmodell/művelet külön van a CSV/HTML/XLSX/DOCX/PDF/ZIP fájlformátum-segédektől. A setlist-szerializáció a tárolási részbe került.
- Az exportválasztók, Control mező, egyéni névlista, Health-ablak nyitása, Live egérkezelése és ablak-/rácssegédek a GUI vagy közös komponens részhez tartoznak. A főműveleti fájlokban nincs ImGui-rajzolás/bemenet-kezelés. A Health verziólekérdezése továbbra is állapotlekérdezés.
- Három, hívó és közvetett referencia nélküli régi GUI-segéd eltávolítva: draw_palette_preview, setup_io_width, export_combo. A működő palettaválasztó és aktuális vezérlők megmaradtak.

112 megjelölt blokk került a megfelelő gazdához. A megmaradt 634 függvény törzse és az inicializáló adatok változatlanok a verziószám kivételével. Nem találtunk olyan további ismételt üzleti szabályt, amelyet ebben a körben bizonyítottan biztonságos lett volna összevonni; pusztán hasonló nevű függvényeket nem vontunk össze.

## Ellenőrzés és határ

Offline: fordítás; forrásblokkok tartalmi egyezése; függvényutasítások és közös változócellák; két indulási minta állapota, API-hívásai és tárolási eredménye; beágyazott képek és segédkódok egyezése. A fejlesztői eredmény: work/se0877/CHECKS.json. Natív REAPER-próbát nem végeztünk.

A kinézet és a működési szabályok ebben a kiadásban szándékosan az előzővel egyeznek. A Local Update, név/unsaved-jelzés, több profilhely, olvasható fájlnév és .previous-életciklus hibái a polish-listán maradnak. A startup Show-forrás/szüneteltetés kérdése sem lezárt. Nem változtak felhasználói profilok, projektek, régi release-ek, Actions vagy REAPER-beállítások. Feltöltés nem történt.

Következő rendezési kör: R4, a közös GUI-sablonok és külön nézetek további szétválasztása; csak a felhasználói próba után.
