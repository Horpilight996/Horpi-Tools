# ShowEngine 0.6.1 – Setlist Manager

Ez a felhasználó kérésére FELÜLÍRT 0.6.1, a teljesebb Manager-körrel. Ugyanaz a kódfájlnév és ugyanaz az egy tesztútmutató. A korábbi 0.5.x fájlok megmaradtak.

## A nézet az eredeti terv alapján

- Felül: Load és a kijelölt setlist neve; venue/date egy sorban, alatta aktív/passzív darabszám.
- Középen: kereső és négyoszlopos, görgethető mentett-setlist lista.
- Alul: a betöltött setlist megnevezése, Update / Save New, valamint szerkeszthető név és egy sorban venue/date.
- Az elhagyott Info és setlistverzió mező nincs visszatéve. A fő Tracklist és annak Edit Setlist szerkesztője nem változott ebben a körben.

## Kijelölés, betöltés, mentés

1. A csempe kijelölése CSAK a felső előnézetet és a Load/Export célját változtatja. Nem tölti be és nem írja át az alsó mezőket.
2. Load betölti a kijelölt setlist sorrendjét, aktív/passzív állapotait, kiválasztott dalverzióit, venue/date értékeit. Az alsó mezők ettől kezdve ezt a betöltött setlistet szerkesztik. Régiókat, itemeket nem mozgat.
3. Update MINDIG a betöltött setlistet írja felül az aktuális összeállítással és az alsó mezők értékeivel. Másik csempe puszta kijelölése nem változtatja meg a célját.
4. Save New az aktuális összeállításról új mentést készít az alsó mezők alapján. Az új mentés lesz a betöltött/aktuális setlist is; ehhez nem rendezi át a projektet, hiszen éppen annak pillanatképét mentette el.
5. A zöld keret a betöltött, a kiemelt kitöltés a kijelölt setlistet mutatja. A tooltip tartalmazza a teljes nevet, venue/date értéket és a kijelölés jelentését.
6. A nem mentett módosítások jelzése a sorrend, aktivitás, dalverziók, venue/date és az alsó mezők eltérését figyeli. A projekt állapotszáma alapján gyorsítótáraz, így nem végez teljes összehasonlítást minden képkockában.
7. A mentésben nem szereplő, később készített dalok egy régi setlist Loadjakor passzívan kerülnek a végére. Hiányzó dal/verzió esetén betöltés és mentés előtt ellenőriz, nem alkalmaz részleges listát.

## Keresés

- Név, venue és date egy közös mezőből kereshető.
- Több keresőszó együtt szűr, például `park 2026`.
- A magyar ékezetes nagy/kisbetűk kezelve. Zárójelek és más mintajelek normál szövegnek számítanak.
- A keresés nem töröl, nem tölt be és nem változtatja meg a setlistet. A mezőt törölve minden csempe újra látszik.

## Setlistfájl és import – valódi visszatöltés

- A Manager **Export selected / Kijelölt exportja** gombja az Export nézetet nyitja a kijelölt setlisttel.
- Ott **Save reimportable setlist file / Visszatölthető setlist mentése** készít egy `.sesetlist` fájlt. A CSV nem visszatölthető setlistfájl.
- Helye a mentett RPP mellett: `ShowEngine Setlists`. Egyedi fájlnevet kap, korábbi fájlt nem ír felül.
- Az első fájlexport után mentsd el a REAPER-projektet is: a visszatöltéshez szükséges projektazonosító az RPP-ben tárolódik.
- A Manager **Import Setlist** gombjával választható a fájl. Importkor új csempe jön létre, névütközéskor `(2)`, `(3)` stb. végződéssel. Meglévő mentést nem ír felül.
- Import után a csempe ki van jelölve, de a jelenlegi összeállítás nem változik; a Load aktiválja.
- A fájl csak setlistadatokat tartalmaz: név, venue/date, dalsorrend, aktivitás, dalverziók. Nem tartalmaz hangot, MIDI-itemeket vagy régiómásolatokat.
- Ebbe a projektbe vagy az azonosítót megőrző másolatába tölthető vissza. Másik projekt, hiányzó verzió, sérült/idegen fájl esetén nem módosítja a mentett listát. A fájl adatként olvasódik, nem futtat Lua-kódot.
- A teljes nyomtatási/MA3 exportkör továbbra is 0.7; a jelenlegi CSV-k megmaradtak.

## Első teszt: teljes kör két mentéssel

1. Projektmásolatban állíts össze A sorrendet, néhány passzív dallal és eltérő dalverzióval. Managerben név/venue/date, majd Save New.
2. Állíts össze B sorrendet, más aktív dalokkal/verziókkal. Save New más néven.
3. A csempéjét jelöld ki: a fő összeállítás maradjon B. Az alsó mezők maradjanak B adatai.
4. Nyomj Update-et: B frissüljön, A változatlan maradjon.
5. Jelöld ki A-t és Load: most álljon vissza A teljes összeállítása. Ellenőrizd a dalverziókat is.
6. Keress névre, helyszínre és évre. A szűrés ne töltsön be másik összeállítást.
7. A kijelölt mentést Export selected → visszatölthető fájl mentése. Mentsd az RPP-t is.
8. Manager → Import Setlist: új csempe jelenjen meg, a régi maradjon meg, és az aktuális összeállítás ne változzon Load előtt.
9. Zárd be és nyisd újra a mentett projektet: a mentések és a betöltött állapot maradjanak meg.
10. Lejátszás, Live mód vagy nyitott dalszerkesztő közben a mentés/betöltés/import maradjon tiltva.

## Megmaradt 0.5-lezáró javítások

- Ütemmutató hover-súgó eltávolítva. Hibás bevitel helyben jelzése megmaradt.
- Minden importhiba piros; az állapotkulcsok ettől külön maradtak.
- A Clean változatlan.

## Kódrendezés és ellenőrzés

A korábbi 0.6.1 előkészítés rendrakása megmaradt: bizonyíthatóan nem hívott placeholder/helper és régi változók eltávolítása; dinamikus kulcsok megőrzése; FX-olvasó a REAPER helper részben, teljes oldalrajzolók a GUI PAGES részben. A Manager új adatkezelése a Setlist Manager core szekcióban, feliratai a TEXTS-ben, színei a STYLE-ban vannak. A CSV és setlistfájl egy közös, felülírást elkerülő fájlíró segédet használ.

Átment: korábbi működési regressziók; Update betöltött célja; kijelölés mellékhatásmentessége; ékezetes/többszavas keresés; setlistfájl adat- és tényleges fájl-roundtrip; névütközés; idegen/sérült fájl elutasítása; hiányzó verzió és playback tiltás; betöltés/reload; CSV; ütemmutató. Három nyelven helyi ImGui render készült, a módosított Manager elrendezése képen ellenőrizve.

Ezek szimulált REAPER API-val futó helyi tesztek. Natív REAPER-ben továbbra is tesztelendő; a teljes 0.7 Export, 0.8 Setup/Health/MA3 és 0.9 design nem része ennek a körnek.

Képek: `02 - USER Screenshots`; jegyzet: `03 - USER Notes`.
