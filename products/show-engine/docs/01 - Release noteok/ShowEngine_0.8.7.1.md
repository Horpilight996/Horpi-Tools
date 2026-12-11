# ShowEngine 0.8.7.1 – R1: egyfájlos szerkezet és betöltés

Alap: a 0.8.6.23 ellenőrzött másolata. Fejlesztői tesztkiadás; natív REAPER-próbát a felhasználó végez.

## Tényleges változás

- Az egyetlen, önállóan futó Lua 11 számozott fejezetet kapott: fejléc, info, változók, fő műveletek, segédek/integrációk, beállítások/tárolás, megjelenítés/nyelv/képek, GUI, adatkatalógusok, aktuális release note, inicializálás/futtatás.
- A 625 meglévő függvény közvetlen definícióként szerepel. Megszűnt az SE_DEFINITIONS köztes tároló és a végén lévő, nevenkénti visszarendelés.
- Az induló adatok 13 névvel jelölt inicializálási részben, az eredeti adatbetöltési sorrendben töltődnek be. A képek adatai a megjelenítési fejezetben vannak.
- A Remote-migráció definíciója továbbra is a Remote-adatok betöltésekor válik elérhetővé, mert a korai configbetöltés a létezését is vizsgálja.
- Fájlméret: 1 274 101 → 1 234 441 bájt. A képek változatlanok; a csökkenés a szerkezeti köztes réteg eltávolításából ered.

## A kör határa

Ez szerkezeti rendezés, nem startup-/slider-/GUI-javítás. A feliratok, méretek, színek, mentési szabályok és meglévő funkciók nem kaptak új működést. A korábban jelzett hibák továbbra is nyitottak. A vegyes felelősségű modulok belső szétválasztása és az ismételt szabályok összevonása az R2–R4 feladata; ez még nem a teljes kódrendezés vége. SWS-kiszedés, autosave és új marker-hotkey nincs ebben a kiadásban.

## Ellenőrzés

- A másolat az edit előtt bájtra egyezett a kiadott .23-mal. A fejlesztői függvényforrások változatlanok; csak a verzióazonosság és a fölösleges regisztrációs deklaráció változott.
- Lua 5.4 fordítás, 11 fejezet és a köztes tároló hiányának ellenőrzése.
- Mind a 625 meglévő függvény utasításainak, konstansainak és elfogott közös változóinak összevetése a .23-mal. A Remote-migráció külső kötési helye változott; a tényleges közös változócellák azonossága külön ellenőrzött.
- Két offline inicializálási eset: alapértékek és mentett beállítások mintája. Az inicializált állapot, API-hívások és tárolási eredmény egyezik. A reprodukálható API-sorrendhez mindkét offline futás azonos táblabejárási sorrendet használ.
- Offline eredmény; nem natív ablak-, eszköz- vagy teljes funkcióteszt. REAPER-t nem indítottunk, személyes projektet/beállítást nem módosítottunk, feltöltés nem történt.

A korábbi 0.8.6.24 felhasználó által kért átnevezése 0.8.7.1-re. A felhasználó első próbája rendben volt; az átnevezés csak a kiadásazonosítót módosítja. A régi verzió külön duplikált release-ként nem marad meg.
