# ShowEngine 0.8.6.13

Fejlesztői tesztkiadás, a 0.8.6.12 folytatása. A teljes félbemaradt SE-kört és a másik gépes teszt alapján hozzáadott javításokat tartalmazza.

## Beállítások és indulás

- Külön Track roles, Marker roles és Control roles menüpont; a Track/Marker táblák rögzített oszlopai, csoportcímei és lépcsős görgetése megmaradnak.
- Control: három áttekinthető oszlopcsoport, közös alsó patch-rács, rögzített Fix all, zenei hangértékkel megadott MIDI-item-hossz.
- A csatorna és a note egymástól függetlenül átengedhető „-” értékkel; a korábbi 0/0 bypass megmaradt.
- Az induláskori Setup ugyanúgy végrehajtja a sorba állított Fix all és Apply műveleteket, mint a normál Setup. Külön Back vezet vissza az indulási jelentéshez; a Cancel továbbra is a nem mentett módosításokat vonja vissza.
- A mentett profilok az indulási nézetből is kiválaszthatók. A választás a Profilok oldalra vezet az ellenőrizhető betöltési piszkozattal; a Save alkalmazza.
- A Time időalap beállítása automatikus a projektre, sávokra és itemekre, megállított lejátszás mellett. A művelet ellenőrzi az itemek helyét és hosszát; sikertelen alkalmazáskor visszaállítja a korábbi értékeket. Ez még használja a jelenleg megtartott SWS-t.
- Profilbetöltés, kijelölés, mentés/frissítés és törlés javításai; dátumbevitel valódi hónapokkal és részleges dátumokkal.
- Közös zenekar- és helyszínlisták a Show setupban és a Setlist managerben. A Create copy külön példányt ment, nem cseréli le a betöltött setlistet.

## Dalok, import és kijelzés

- Egységesebb dal-/verzióűrlapok: név, verziónév, verziójegyzet, hatos metrikarács és dalonkénti HD split.
- Régióhossz: egyéni hh:mm:ss, importált hossz, illetve 5/10/15/30/45/60 perces előbeállítások.
- A stemlista a Preferences Stem szülősávja alatti tényleges sávokat követi; átnevezésnél a sávazonosítók őrzik a hozzárendelést.
- A MIDI-import a fájl saját tempóváltásai alapján tartja meg az események másodpercben számolt helyét, a projekt tempótérképének átírása nélkül.
- Importált MIDI timecode és audio LTC kezdés/FPS felismerése. Az elemzés nem írja át a forrást. Felismerhetetlen fájlnál kézi kezdés/FPS marad.
- Három választható előző/aktuális/következő kijelzés; teljes dalsorok a rácsban, automatikus követés dalváltáskor.
- Az FPS a TC-órán belül van, a mute jelzésével közös helyen. Nem kapott új fejlécgombot vagy új sort.
- Live teljes képernyőhöz teljes monitor-terület, normál visszaálláshoz munkaterület; külön méretmásolat és több átmeneti képkockán át rögzített, korlátozott visszaállítás.

## Remote control és időzítés

- A korábbi GrandMA3 oldal neve Remote control; a jóváhagyott háromoszlopos OSC, ARTnet Timecode és Device settings elrendezéssel.
- Független OSC küldés/fogadás; hálózati adapterek és alapértelmezett MIDI-kimenet.
- ARTnet Timecode küldés; a támogatott ARTnet FPS-ekhez legközelebbi értékre fordítás.
- Control delay: automatikus kimeneti késleltetés alapján, illetve kézzel felülírható ms értékkel. Üres mező visszaáll az automatikus értékre. Csak megállított lejátszás mellett alkalmazza; nem halmozódik.

## Export és rendszer

- Export elrendezés: lépcsős választók, rögzített spacer-sorok, palettaelőnézet, exporttípus- és formátumválasztók.
- PDF/XLSX/DOCX igazítás, sor-/oldalszámolás és oldaltörések; a sikeres export utáni visszaállítás megőrzi a közös Data értékeket és a típusonként utoljára választott formátumot.
- Health: az ellenőrzések közös adataiból készülő összesítés és részletes táblák. System és Health közös frissítési panelt használ; az indulási jelentés frissítési sora is ezt mutatja.
- SE-verzióellenőrzés a privát GitHub-adatbázisból, most minden kiadásra. A helyi release-mappák már nem szolgálnak online verzióforrásként.
- A fejlesztői ellenőrzés a gép meglévő GitHub CLI-belépését használja. Kulcs vagy jelszó nincs a Lua fájlban. Hiányzó hozzáférésnél ezt jelzi, nem állítja, hogy a verzió naprakész. A későbbi nyilvános ellenőrzés külön kör.
- Az SE-letöltés ellenőrzőösszeg-ellenőrzés és Lua-fordítás után aktiválható; külön fájlt hoz létre, a futó eredetit nem írja felül.
- Javított ReaImGui-csomagkeresés és ötrészes régi SE-verziószámok rendezése; külön ReaPack jelenlétjelzés. ReaPack nélkül a már telepített ReaImGui tovább használható, de a csomagfrissítéshez ReaPack kell.
- Egységes SE-adatmappa és javított mappafelismerés vegyes/záró útvonal-elválasztóknál.

## Határok és ellenőrzés

- ART Receive/chase, ChamSys, Record és MIDI tools: a megbeszélt inaktív/üres előkészítés. Nem kész külső integrációk.
- Az új Customization-elrendezés, teljes SWS-mentesítés, végső nyelvi kör és új GUI későbbi feladat.
- Az automatikus delay kimeneti latency-kompenzáció; nem garantálja egy teljes külső rendszer és minden plugin késésének bemérését.
- Kódellenőrzés, működési próbák, valódi Dear ImGui-renderelések, generált exportfájlok és olvasási GitHub-/letöltési próba lefutott. Valódi REAPER-ablakban és külső MIDI/OSC/ARTnet hardverrel ez a kiadás még nincs igazolva. A következő lépés a mellékelt tesztsorrend.
