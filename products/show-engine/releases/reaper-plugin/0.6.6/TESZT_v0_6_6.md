# ShowEngine 0.6.6 – Manager + működő Health-alap

2026-10-02. Alap: 0.6.5. Teljes Lua: `02 - Code/ShowEngine_by_Horpi_v0_6_6.lua`. Előző release-ek változatlanok, az ikonok a Lua-ba ágyazva maradnak.

## Manager

- Rácsban minden mentett listagomb három sor: név, helyszín, dátum. Adatokból képzett címnél az első sor a zenekarnév; meglévő kézi cím megmarad. Tooltip csak ugyanez a három adat és Info.
- Rács/lista váltó: lista módban egy oszlop, teljes szélességű gombok. A választás futásidejű nézetállapot. Legfeljebb 11 sor látszik, kisebb képernyőhöz alkalmazkodva, utána görgetés.
- A négy műveletgomb az eredeti közös `btn()` és BTN_H (42) méretét használja. Elválasztás az eredeti `section_divider()` függvénnyel. Három szövegsoros csempénél a magasság legalább BTN_H és szükség esetén a betűmérethez igazodik.
- Kereső és szerkesztő ugyanazt a hárommezős dátumkomponenst használja: év / hónap / nap. Bármelyik elhagyható; mentéskor legalább egy szükséges. Év; év+hónap; teljes dátum; hónap+nap; csak hónap; csak nap; év+nap is támogatott. Naptár továbbra is teljes dátumot választ; részleges dátum a mezőkben adható meg.
- Keresés csak a kitöltött dátumösszetevőket hasonlítja össze: hónap+nap év nélkül is megtalálja a teljes dátumokat. Valódi naptári határok: február 30 és április 31 nem menthető. Február 29 év nélkül megengedett; adott nem szökőévvel nem.
- Tárolás egyértelmű szövegként: YYYY; YYYY-MM; YYYY-MM-DD; --MM-DD; --MM; ---DD; YYYY--DD. A bevitelnél nem kell ezeket a kötőjeleket gépelni. A régi teljes dátumok és setlistek megmaradnak.
- A 0.6.5 mentés/betöltés és belső .sesetlist átvitel működése megmarad. Az RPP-t külön Ctrl+S menti lemezre.

## Health – ténylegesen elkészült

Summary a Tracks, MIDI Control és új Régióhatárok állapotát is összegzi, plusz vizsgált sávszerepek/control alsávok száma. Az egyedi komponensverziók az Updates nézetben maradnak.

Tracks: engedélyezett szerepek elvárt sávneve, ténylegesen talált név/egyértelműség, beállított routing és pontos hiba táblázatban. Üres elvárt név, hiányzó név, több egyező sáv és pontos néveltérés felismerése. A routing oszlop konfigurációs adat, nem igazolt tényleges kimeneti kapcsolat.

MIDI Control: MIDI control gyökér alatti levélsávok neve, mapper output channel/note és hiba. Mapper hiánya, hibás/régi/letiltott/offline mapper, hiányzó paraméter, hibás tartomány és azonos channel+note ütközés vizsgálata. Gyökérhiány és üres alsávkészlet jelzése. Folder-konténerek nem kapnak téves hiányzó mapper hibát.

Régióhatárok: dalrégión kívüli projektmarkerek és audio/MIDI-itemek, valamint régión átnyúló itemek figyelmeztetése sávval/azonosítóval és időponttal. A határon álló marker és pontosan a régióba illeszkedő item megengedett, 1 mikrosecond toleranciával. Nincs automatikus mozgatás/törlés. Szándékosan külső tartalom is jelezhető; kivétellista későbbi feladat. Régió nélkül az ellenőrzés nem minősít rendben állapotot.

Tracks/Control/Régióhatárok részleteiben kizárólag hibás/figyelmeztető sorok jelennek meg. A Setup nem lett szűrve. Hiba nélkül az elvégzett ellenőrzések eredménye olvasható, a még hiányzó ellenőrzések külön semleges státuszt kapnak. A Summary és a nézetgombok ugyanazokat az eredményeket használják.

## Ami még nincs ellenőrizve

Eszközök elérhetősége, teljes hardver/MIDI routing, project/track/item timebase/stretch, MIDI-item tartalma és internetes komponensfrissítés. A működő részellenőrzések nem helyettesítik a teljes show-diagnosztikát. Health ablak összecsukásakor az ImGui Begin/End lezárás javítva.

## REAPER-próba

Külön mentett teszt-RPP-n futtasd a 0.6.6 Lua-t; egy SE-példány legyen aktív.

1. Manager: három sor látszódjon, tooltip csak név/hely/dátum/Info. Rács/lista váltás, görgetés. Négy műveletgomb az alap GUI méretében, elválasztó fölötte és alatta.
2. Próbáld az év/hónap/nap mezőket minden kombinációban; Save New és Update után Ctrl+S, RPP újranyitás. Különösen év nélküli hónap+nap, év+nap, csak hónap és csak nap.
3. Dátumkeresőben csak hónap+nap: teljes, azonos hónap/napú dátumra is találjon. Hibás nap/hónap piros jelzés, mentett rekord ne változzon. Kereső dátuma ne változtassa az alsó dátumot.
4. Save/Update/Load állapotok, Info, SE Export/Import 0.6.5 guide szerint továbbra is működjenek. Régi kézi listacímek maradjanak meg.
5. Health Tracks: egy engedélyezett sáv átnevezése/eltávolítása és duplikálása külön tesztben. Hiba jelenjen meg a táblázatban, Summary és Tracks gomb ugyanazt jelezze. Letiltott sávszerep ne kapjon hiányzó hibát.
6. MIDI control tesztsávon mapper eltávolítás, letiltás, érvénytelen érték és két azonos channel+note. Csak a hibás alsávok jelenjenek meg. Rendbe hozás után tűnjenek el. Működő show-ban ne módosíts értékeket teszteléshez.
7. Régióhatárok: tesztmarker a régió után, teszt audio/MIDI-item régión kívül vagy túlnyúlva. Figyelmeztetés és Summary-jelzés, semmi automatikus módosítás. Pontos régiószélre helyezett marker ne kapjon hibát.
8. Health összecsukás/kinyitás/bezárás; öt alsó nézetgomb, mindhárom nyelv. A fülek csak a saját hibáik miatt kapjanak hibaszínt.
9. Songs / Edit Setlist / Clean működését ellenőrizd; ezek rajzoló/működési függvényei nem lettek átírva.

## Elvégzett ellenőrzések

Lua szintaxis, egyedi függvény-/fordításkulcsok és T-hivatkozások. Hét Manager/Health működési csoport, huszonegy korábbi regressziós, nyolc 0.6.5 és hét új 0.6.6 célzott próba sikeres szimulációban. Dátumkombinációk tárolása/újratöltése, közös gombméret, sávnevek, tényleges mapper-kiolvasó mockolt REAPER FX-paraméterekkel, ütközés, régióhatár és hiba-only render, összecsukott Health ablak lezárása tesztelve.

Manager rács/lista/részleges dátum/naptár/import és öt Health nézet három nyelven Dear ImGui-adapterrel renderelve; magyar felületek megtekintve. Az adapter nem rajzolja az asset PNG-ket. Natív REAPER/hardver, valódi RPP újranyitás és másik gép nem tesztelve.

Kódáttekintés: közös btn/section_divider változatlan; Main, Edit Setlist, Clean és import-megfeleltetés megtartva. Régi, nem használt Manager-dátumeditor és állapot eltávolítva; három elavult saját fordításkulcs kivezetve. Nincs vak, teljes projektet érintő törlés/refaktor.

SHA-256: `d692eeb44c9d25b7d2f8da4e8ad88ee0c114b4309c387d9ef0cbed13158abda5`.
