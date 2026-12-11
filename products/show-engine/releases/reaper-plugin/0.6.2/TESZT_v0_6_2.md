# ShowEngine 0.6.2 – tesztútmutató

Készült: 2026-10-02. Alap: a tényleges 0.6.1 Lua, SHA-256: `78d45758a177dfa3e302ff728165aef118ef595c3de1d40282e68606ec0a9d79`. A 0.5.12 összehasonlítási referencia volt, nem visszaállítási alap. A 0.6.1 Managerét a felhasználó nem fogadta el késznek.

## Mit tartalmaz ez a kiadás?

- Manager felső előnézet: kijelölt Name, Info, Venue, Date és Load. Az Info két sornyi, szükség esetén görgethető területet kapott; hosszabb régi adat nincs levágva a tárolásban.
- Középen négyszlopos mentettsetlist-rács, név/helyszín/dátum kereséssel. Az ékezetek, kis/nagybetűk, szóközök és NBSP nem akadályozzák a keresést. A magyar ékezetek teljes készlete támogatott. A tárolt nevek változatlanok. Év és év-hónap is kereshető.
- Alul az aktuális összeállítás Name, Info, Venue és Date mezői, Update és Save New. Az Update fölött a célként használt betöltött lista neve olvasható, és a betöltött listagomb zöld keretet kap.
- Info: 120 Unicode-karakteres új/módosított megjegyzés, látható számláló. A meglévő hosszabb megjegyzés változatlanul újramenthető; nem csonkolódik.
- Dátum: három kompakt év/hónap/nap mező. Tárolási formátum: `2026`, `2026-09`, `2026-09-24`. A hónap/nap elhagyható, a teljesen üres dátum is megengedett. Valódi naptári ellenőrzés, szökőévvel. Hibás érték nem menthető.
- Delete: első kattintás törlési mód, listák kijelölése piros háttérrel, második Delete végrehajtás. Esc megszakítás. A mentett setlistrekordok törlődnek; a dalok, régiók és média megmaradnak.
- A Manager import/export műveletei és a nem kért `.sesetlist` fájlátvitel eltávolítva. A meglévő Export nézet CSV-exportjai és logo-kezelése megmaradtak; a teljes Export fejlesztés későbbi kör.
- Health: Summary / Tracks / Control / Updates, mind a négy nézetgomb alul. Summary alapértelmezett megnyitáskor. A nézetek közös állapotlistát és közös hibaösszegzést használnak; sorok és érintett nézetgombok ugyanabból az állapotból kapják jelzésüket.
- Health Summary: komponensverziók, frissítési állapot, eszközök, sáv/control állapot, dal- és setlistszám, kijelölt és betöltött setlist, projekt/sáv/item setup állapot.
- A Tracks/Control előkészített ellenőrzési sorai semlegesek. A még nem megvalósított diagnosztika nem ad zöld „rendben” eredményt. Updates alatt négy komponens, külön semleges frissítési állapot és inaktív frissítésgomb.

## Ami továbbra is előkészítés

A teljes audio/MIDI-eszközvizsgálat, sávnév/szerepkör/routing/timebase, JSFX-felismerés, üres/hibás MIDI-konfiguráció és channel+note ütközés vizsgálata a későbbi diagnosztikai kör feladata. Ezek konkrét tervezett sorokként látszanak. Internetes verziólekérdezés és tényleges frissítés nincs megvalósítva. A kiírt telepített verzió önmagában nem frissítésellenőrzés.

## REAPER-ben végzendő ellenőrzés

Először egy külön mentett teszt-RPP másolatán futtasd a teljes `02 - Code/ShowEngine_by_Horpi_v0_6_2.lua` fájlt. A korábbi release Lua megmaradt. REAPER actionként az új fájlt töltsd be; ellenőrizd az About verziószámát: 0.6.2.

### 1. Kijelölt és betöltött lista

1. Álló transzport mellett állíts össze egy A listát két eltérő dalverzióval és egy passzív dallal. Töltsd ki az alsó mezőket, Save New.
2. Változtass sorrendet, verziót, passzív állapotot és metaadatokat; Save New-val ments B listát.
3. Töltsd be A-t. Kattints B gombjára Load nélkül. Fent B előnézete, lent A adatai maradjanak. A régiók és média fizikai helye ne változzon.
4. Írd át az alsó Info és név mezőt, Update. A célfelirat A-t mutasson; A frissüljön, B ne.
5. B kijelölése + Load után az alsó mezők és a dalrend/verzió/aktív állapot is B-re váltson.
6. Mentsd az RPP-t, zárd be és nyisd meg újra, indítsd az új Lua-t. A mentett listák és a betöltött állapot/metaadatok maradjanak meg.

### 2. Info és dátum

1. Magyar ékezetes 120 karakteres Info menthető legyen, a számláló karaktereket, ne UTF-8 bájtokat számoljon. A 121. karakteres módosítást ne fogadja el.
2. Régi 120-nál hosszabb megjegyzéses lista betöltése, átnevezése és Update ne vágja le a szöveget.
3. Üres hónap/nappal csak év, üres nappal év-hónap menthető. Példák: 2026; 2026/9; 2026/9/24 → a mentett előnézetben 2026, 2026-09, 2026-09-24.
4. 2024-02-29 menthető, 2026-02-29, 2026-04-31, 13-as hónap és nap hónap nélkül nem. A hibás mentés ne írja felül az előző listát.

### 3. Keresés és törlés

1. Budapest Park helyszínre `budapestpark`, `Budapest Park`, `BudapestPark` találjon. Győr helyszínre `gyor` találjon. A tárolt helyszínnév ne változzon.
2. `2026` és `2026-09` a megfelelő dátumpontossággal szűrjön.
3. Delete, jelölj ki két mentett listát: piros háttér. Esc: semmi nem törlődik.
4. Ismét Delete, kijelölés, Delete: csak a kiválasztott mentett listák törlődnek. A kijelölés keresési szűrés mellett is megmarad; a második Delete minden kijelölt rekordot töröl.
5. Betöltött lista törlésekor az aktuális összeállítás maradjon meg, de az Update célja szűnjön meg. Save New továbbra is használható.

### 4. Health és regresszió

1. Health megnyitáskor Summary. Mind a négy gomb az ablak alján legyen.
2. Tracks és Control konkrét előkészített ellenőrzési sorokat mutasson, semleges színnel. Ezek még nem tényleges diagnosztikai eredmények.
3. Updates: REAPER, SWS, ReaImGui, ShowEngine; frissítés elérhetősége nem ellenőrzött; gombok inaktívak.
4. Nézd meg a nézeteket angol, német és magyar nyelven. Az X bezárja a Health ablakot, újbóli megnyitás Summary-ra áll.
5. Próbáld a korábban működő Songs, Edit Setlist, Clean, Create/Edit/Version, Live, marker és CSV-export funkciókat. Lejátszás/Live közben a Manager mentés/betöltés/törlés legyen tiltott.

## Elvégzett ellenőrzések és korlátok

- Lua 5.4 szintaktikai betöltés: sikeres.
- Fordításkulcsok és névvel definiált függvények duplikációellenőrzése, szó szerinti T-hivatkozások: sikeres.
- Szimulált REAPER környezetben hét új működési tesztcsoport: mentés/betöltés/kijelölés/Update/újrabetöltés; valódi dátumhatárok; keresés; Unicode/legacy Info; kétlépéses törlés; hiányzó verzió biztonságos visszautasítása; Health közös hibaaggregáció.
- Huszonegy korábbi regressziós tesztcsoport: sikeres (Live, Clean, beállításmentés, dalverziók, importvédelem, ütemmutató és GUI-életciklus).
- A teljes Lua tényleges rajzolófüggvényeinek Dear ImGui próbarenderelése három nyelven: Manager, Health mind a négy nézete, Songs, Create/Edit/Version, Export és két Setup nézet. Ez REAPER API-adapterrel készült, nem natív REAPER-ben.
- Main, Edit Setlist, Clean és dal-törlési/rendezési függvények szövege összehasonlítva a 0.6.1-gyel, változatlan.
- A korábbi release-ek és felhasználói visszajelzések nem módosultak.

**Natív REAPER audio/MIDI futtatás, valós RPP bezárás–újranyitás és GrandMA3 import nem történt.** A fenti kézi tesztek a felhasználói elfogadás előtt szükségesek. A szimuláció nem igazolja a teljes hardveres show működését.
