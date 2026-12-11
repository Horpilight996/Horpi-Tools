# ShowEngine 0.6.7 - tesztútmutató

A 0.6.6 teljes átnézésének javító kiadása. Ez **nem 0.7.0** és nem a teljes show végleges elfogadása. A 0.7.0 csak a hibalista lezárása és minden pont sikeres natív visszaellenőrzése után jöhet.

## Betöltés

A teljes Lua a kiadás 02 - Code mappájában. A 0.6.6 érintetlen backup maradt. Egyetlen ShowEngine-példány fusson. Első próba előtt a show RPP-t és médiamappáját mentsd; a plugin műveletei után a tartós show-mentés továbbra is Ctrl+S.

## 1. Óra, Live és navigálás

- Play + érvényes TC: az óra TC-n marad, a kézi system váltás nem írja felül.
- Stop: systemre válthatsz; új TC-s helyre kattintáskor CLOCK_AUTO mellett ismét TC legyen. TC nélküli helyet és egymásnak ellentmondó TC-generátorokat is próbáld.
- Live NAV Hold: tartsd nyomva a Nextet több másodpercig. Pontosan egy lépés; hover elvesztése/visszahozása és a navigálás miatti GUI-újraépülés ne léptessen még egyszer. Felengedés után új Hold ismét egy lépés. Prev, Stop/Keep Live navigációs beállítás és Double/Off mód is megőrzendő.
- Prev/Next: utolsó aktív dal -> első, első -> utolsó. Passzív dalokat kihagyja, a választott dalverziót használja. Egyetlen és nulla aktív dallal is biztonságos.

## 2. Create / Edit / Version / Markers

- Create stereo split: legalább kétcsatornás HD fájl, engedélyezett HD és SMPTE szerep szükséges. LEFT_HD_RIGHT_TC = HD mono left, TC mono right; fordított módban fordítva. Mindkét item ugyanazt a fájlt használja. REAPER Item propertiesben ellenőrizd a take channel mode-ot és a régióhatárokat. KEEP_STEREO változatlan.
- Splitnél a TC importgomb zárolt, cián jelzi a HD-fájlhivatkozást. Nem második fájlválasztás. A címkézett jelzés ezt ki is írja. Hiányzó TC-sáv, kikapcsolt TC és mono HD fájl esetén ne legyen részleges létrehozás. Teljes általános importtervezés nem került ebbe a kiadásba.
- Edit song: TC/Click I/O off piros, on zöld, kiválasztott importtal vezérelt I/O szürke. Kikapcsoláskor az importgomb ne legyen sárga. Valódi hiányzó/hibás fájl továbbra is hiba, nem hallgatjuk el.
- Create Version: a teljes normál űrlap látható, a marker/control listák külön görögnek. Kis kijelzőn a biztonságos külső görgetés megmarad. A kiválasztott másolandó forrásitem régióból túlnyúlásakor Create előbb konkrét listával kérdez. Mégse = nincs új régió/item/metaadat. Folytatás = a teljes kilógó item kimarad a másolatból, az eredeti érintetlen. A teljesen régión kívüli, forráshoz nem rendelhető itemeket nem tekintjük automatikusan e dal tulajdonának.
- Edit Setlist: a szerkesztőgombok helyét a dalrács adja át, ne növeljék meg az ablakot; aktív/passzív elrejtés mellett is. Reorder/Version/Active/Delete/Save/Cancel működése megőrzendő.
- Marker: régión kívül Add inaktív; ALL alatt is. Kiválasztott típusból nincs marker -> Prev/Next inaktív; meglévő markerrel ismét aktív, a régiókezdetre tett típusos markert is figyelembe veszi.

## 3. Setlist Manager

- Felső box sarkában Kijelölt, illetve Kijelölt / Betöltött; alsó szerkesztőn Betöltött jelzés. A kijelölés továbbra is csak előnézet. Load betölt, Update kizárólag a ténylegesen betöltött rekordot frissíti. Save New új rekord.
- Naptár mellett kis rács/sor ikon; nincs GUI-széles LIST gomb. Rács: három sor név / hely / dátum. Lista: valódi háromoszlopos táblázat, minden rekord külön sor. Betöltött sor jelölve; Info a tooltipben. Kijelölés ne töltsön automatikusan.
- A rács/lista belső görgetésű, legfeljebb a közös tizenegy soros keretig és a kijelzőhöz korlátozva. A Save/Import/Export/Delete a közös alapgombot és elválasztót használja. A Manager alja a műveletek, az alsó adatok és főtabok után véget ér; ne lógjon le a képernyőről. A státuszüzenet számára két sor hely van fenntartva. Extrém hosszú hibaüzenet további helyet kérhet.
- Keresés: külön név, hely és dátum, együtt AND szerint. Névben a tárolt név mellett a megjelenített név és zenekar is kereshető. Ékezet/kis-nagybetű/szóköz nem számít. Az × gomb minden keresőt töröl; egy korábbi dátumszűrő ne okozzon félreérthető üres eredményt. Próbáld a saját négy listáddal, külön minden mezőt, majd együtt. A korábbi saját show-ban a „minden keresés üres” konkrét okát RPP nélkül nem tudtuk reprodukálni; a megjelenítés és keresési alias eltérését javítottuk.
- Dátumablak: három külön legördülő YYYY / MM / DD; mindenhol az első elem kihagyás. Apply után bármely nem üres kombináció menthető: csak év, év+hó, teljes, hó+nap, csak hó, csak nap, év+nap. Szűrőben mindhárom kihagyása = nincs dátumszűrés. Editben mindhárom kihagyása Save-nél továbbra is piros hiányjelzés. Naptári érvényesség ellenőrizve, pl. 2026-02-29 és február 30 nem menthető.
- Import for ShowEngine / Export for ShowEngine: a meglévő belső .sesetlist átvitel, média és Setup nélkül. Az import előnézete külön popupban van, nem nyújtja meg a fő GUI-t. Pontos, egyértelmű dal/verzió megfeleltetés; hiány esetén tiltás. A teljes új importötlet még megbeszélendő, nem implementáltuk előre.
- Opcionális külön setlistnév: még nincs új kötelező vagy opcionális szerkesztőmező. A régi egyedi nevek megmaradnak; az új automatikus band/venue/date név is megmarad. Ez a notesban felvetett, külön egyeztetendő termékdöntés.

## 4. Health

- Fejléc: mindig kék gombalap; zöld pipa / sárga háromszög / piros ! csak az ikonon változik. A két régi, már nem használt státuszhelper kikerült.
- Ugyanaz a méret minden tabon, kijelölt tab cián, hibák a kereten. Sorrend Summary / Tracks / MIDI Control / Region Bounds / Updates.
- Summary: új kért sorrend és rövidített címkék; SONGS értéke All / active / passive. Régióhatárok továbbra is szerepel. Piros **Error**, sárga **Warning**; szürke pending/not checked nem hiba. Updates nézet működése megmaradt, nem állít ellenőrzött online frissítést.
- Tracks: enabled szerepek pontos/hiányzó/duplikált/mismatched neve. A kimeneti útvonalak valós track adatokat, main/parent továbbítást, engedélyezett sends és hardverkimenetek adatait használják. MASTER 1/2 = elérhető master út; OUT n/m = megfelelő stereo hardware csatornapár; MIDI OUT és MIDI OUT 2 = REAPER hardver MIDI device index 0/1. None = nincs megadott kimeneti követelmény. Ha a saját show más módon értelmezi e Setup-értékeket, azt egyeztetni kell. E vizsgálat nem teljes csatornaátalakítás-/jelszint-/fizikai eszközelérhetőség-ellenőrzés.
- FORCE_TIMEBASE mellett tényleges track Beat timebase, item Beat timebase és auto-stretch figyelmeztetés. A projektből örökölt időalap teljes feloldása továbbra is pending; a Health semmit nem állít át.
- MIDI mapper: a közös JSFX valódi desc neve és fx_ident fájlazonosítója felismerve. Output Note/Channel paraméterek, tartomány, bypass, offline, többszörös FX külön hiba. Same (0) legális, bemenetfüggő warning; nem hamis invalid és nem fixcsatornás ütközés. Azonos fix channel/note párok jelzése marad. Próbáld a saját 128 sávoddal: a régi mindenhol „missing mapper” nem maradhat.
- Region Bounds: minden hibasor kattintható; kurzor/nézet a helyére ugrik, létező item/track kijelölhető. Nem indul lejátszás, nincs item mozgatás/törlés. Elavult pointereket ellenőrzi.
- Új későn induló item warning: enabled SONG/HD/SMPTE/MIDI TC/Click szerepben, ha a régióval átfedő első item 1 ms-nál később kezdődik. Szándékos késés is warning lehet. Nincs minden dalra kötelező item feltételezve; a hiányzó sáv külön Tracks-hiba.
- Health részletes nézetek csak hibás/figyelmeztetéses sorokat mutatnak. Setup nem változott ilyen szűrésre.

## Megőrzött működés / mentés

Go/Stop, About, Clean és pinikon, mute groupok, Custom Save/1/2, dalverzió-választás, mentett setlistek adatkezelése és dokumentumexport nem kapott önkényes új funkciót. Save/Update után Ctrl+S, REAPER bezárás és ugyanazon RPP újranyitás: ellenőrizd a listákat, metaadatokat, sorrendet/passzívakat/verziókat. Másik show-t ne írjon át a kiválasztás vagy import előnézet.

## Elvégzett ellenőrzések és korlátok

Lua 5.4 szintaxis; egyedi függvény/fordításkulcsok; célzott óra/Hold/nav/mapper/split/date/table/route/bounds/version tesztek; teljes Create split és mono preflight; marker/timebase integráció; a korábbi 0.6.6 és setlistátviteli regressziók. A tényleges Lua nézetek Dear ImGui próbája English/Deutsch/Magyar nyelven. Ezek szimulációk; nincs natív REAPER-futtatás, valódi hardver vagy RPP-reopen bizonyíték. A vizuális adapter a beágyazott PNG ikonokat nem rajzolja, ezek a korábbi kiválasztott assetek maradtak.

Teljes Setup/eszközellenőrzés, online updater, új Export GUI, teljes importterv és névmező még nincs készre állítva. E kiadás és a teljes hibalista csak a felhasználói natív próbák után lehet pipa.

Technikai API-referencia: https://www.reaper.fm/sdk/reascript/reascripthelp.html (I_CHANMODE mono left=3/right=4; I_MIDIHWOUT eszköz/csatorna bitmező).

SHA256: `9159f899cd77898c7f870152baf5b5a2f5a1915ef156c0ed03fd1bf7cca373d2`
