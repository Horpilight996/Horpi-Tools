# ShowEngine 0.5.11 – tesztútmutató

A 0.5.10 közvetlen folytatása. Előző kód érintetlen; a Clean függvény szövege változatlan. Első teszt mentett projektmásolatban, a régi példány bezárása után.

## 1. Live működés

- Live módban Stopból lehessen Go-val elindítani és lejátszás közben Stop-pal megállítani. A Go/Stop szándékosan nem tiltható a hozzáférési táblázatból.
- Stopban a dalválasztás és navigáció legyen használható egy kattintással.
- Live + lejátszás alatt lépjenek életbe az adott gombcsoport beállításai: off/on/dupla/hosszú. A lépés utáni Stop/Keep beállítás maradt.
- A Clean saját működését nem módosítottam. A lejátszás közbeni korábban választott hozzáférési szabályai érvényben maradnak.

## 2. Közös daladatok és megőrzés

- Egy többverziós dal egyik változatát nyisd meg Editben. A sima Note legyen közös, a Version note külön.
- Módosítsd a sima Note-ot, alkalmazd, nyiss meg másik verziót: ugyanaz jelenjen meg.
- A dalnév átírása az összes hozzá tartozó régió nevét frissíti, megtartva a saját sorszámokat és időpozíciókat.
- A verzió sorszáma, neve, megjegyzése továbbra is külön adat. Create Version után az új változat is a közös Note-ot használja.
- Első mentéskor a régi verziónkénti Note értékek megmaradnak LEGACY_NOTE mentésben. A gyökér dalétól eltérő, nem üres verzió-Note bekerül az adott verzió Version note-jának végére. Ez egyszer történik meg, további mentés nem ismétli.
- Az alap közös Note a gyökérdal korábbi Note-ja. Más változat régi eltérő megjegyzésének átemelése az első közös mentéskor történik.
- Projektmentés/újranyitás után is ellenőrizd a közös és saját adatokat.

## 3. Setlist / projekt szétválasztása

- A zenekarnév a projekthez tartozik. Más setlist betöltése ne írja felül.
- Manager mezők: név, venue, date. A külön info/verzió mezők kikerültek, a régi mentések ezeket belül megőrzik kompatibilitás miatt.
- A fejlécből és Setupból kikerült a show-verzió mező. Az alkalmazás verziója továbbra is 0.5.11.
- Régi setlist betöltése, új mentés és Update működjön; sorrend, aktív/passzív dalok és dalverzió-választás maradjon helyes.

## 4. Version GUI és fejléc

- A Copy all gombok külön kék műveletgombok. A sorfeliratok megmaradtak.
- A markerlistán színjelzés, a Control-listán CH / note kijelzés, csak olvasható. Ha a jelenlegi mapper-felismerés nem tudja kiolvasni, vonás látszik; ez nem hiányzó FX hibajelzés.
- A verzióablak tartalma görgethető, az alsó Create Version / Cancel gombok kívül maradnak, így mindig elérhetők. A belső marker- és Control-listák külön is görgethetők.
- A fejlécben a logó a ShowEngine felirat elé került. Fő GUI szélessége nem változott.

## 5. Tényleges CSV exportok

- Export nézetben válassz mentett setlistet. EXPORT SETLIST CSV és EXPORT MARKERS CSV valódi fájlt ír.
- Helyük: a mentett RPP mellett `ShowEngine Exports`. Időbélyeges fájlnevek, meglévő fájlt nem írnak felül; a kész útvonal megjelenik.
- Az export a kiválasztott MENTETT setlist aktív dalait és mentett dalverzióit használja. Nem kell Load, nem rendezi át a projektet. A mentetlen aktuális sorrend nem helyettesíti ezt.
- Setlist CSV: zenekar, setlist, helyszín, dátum, sorrend, dalnév, verziószám/-név, közös Note, verziómegjegyzés és hossz másodpercben.
- Marker CSV: dal/verzió, markertípus, név, dalhoz relatív idő és projektidő másodpercben. Régió vége nem tartozik bele; a dalhoz tartozó kezdő azonosító-marker kimarad. Markertípus export I/O beállítását figyelembe veszi; ismeretlen típus üres típusmezővel szerepel.
- Próbálj ékezetet, idézőjelet, vesszőt és több soros Note-ot. UTF-8 BOM-os, vesszővel tagolt CSV; táblázatkezelőben szükség esetén a vessző elválasztót válaszd. Képletekre hasonlító szöveg elé biztonsági aposztróf kerül.
- A CSV nem képes logót tartalmazni. A logóimport megmaradt, a HTML/PDF/képes exporthoz előkészítve. MA3 export, végleges teljes exporttáblázat és formátumválasztás ebben a kiadásban még nincs.

## 6. Health Check – kifejezetten előkészítés

- A korábbi félkész track/JSFX/TC riasztások kikerültek. Nincs generátor-ellenőrzés és Rescan gomb, nincs hamis zöld teljes rendszer-OK.
- Semleges kérdőjel a fejlécben; a nézet egyértelműen előkészítésként jelölt.
- Valódi dal/setlistszám és elérhető telepített komponensverzió megmarad. Track/Control ellenőrzés még nem aktív, online frissítésvizsgálat nincs.
- A végleges Health Check külön, a saját jegyzet alapján készítendő el; ezt a verziót ne használd a show hibamentességének igazolására.

## Ellenőrzés

Lua szintaxis, 28 szekció, duplikált függvény/szövegkulcs ellenőrzés, korábbi működési tesztek, közös Note megőrzés, Live engedélyezés, setlist zenekarnév-megőrzés és CSV sorok ellenőrizve szimulált REAPER API-val. Felületek három nyelven helyi ImGui renderrel ellenőrizve. Natív REAPER/hang/MIDI teszt továbbra is szükséges.

Képek: `02 - USER Screenshots`; jegyzet: `03 - USER Notes`.
