# ShowEngine 0.8.7.6 – a startup számlálója szünetben is látható

Alap: a 0.8.7.5 ellenőrzött másolata. Szűk visszajelzési javítás, nem R3.

A korábbi kód csak aktív számoláskor tette a másodperceket a Start ShowEngine feliratba. Bármely szünetfeltételnél teljesen eltűnt a szám, így nem lehetett látni, hogy megállt, várakozik vagy hibás.

- Az indítócsúszka megjelenése után a hátralévő másodperc szünetben is kiíródik.
- A csúszka súgója a pontos szünetfeltételt mutatja: frissítésellenőrzés, profilválasztás, időalap, setupablak, Health, aktív szerkesztés, fókusz vagy az ablak fölötti egér.
- A szüneteltetési szabályok, az automatikus mentés, a Local/Show forrásválasztás és az összehasonlítás nem változtak. A frissítésellenőrzés kezdeti nézetében továbbra is az ellenőrzési visszajelzés látszik; az indítócsúszka után válik láthatóvá a számláló.
- A súgószövegek a közös nyelvi készletben vannak, három nyelven. Más GUI-rács vagy méret nem módosult.

Offline próba: Lua 5.4 fordítás; három megváltozott és 634 változatlan korábbi függvény utasításainak összevetése; a számláló szünet/folytatás és okjelzés ellenőrzése; a meglévő csúszkarajzoló feliratának/súgójának ellenőrzése memóriabeli API-val. Natív REAPER-fókuszteszt nem történt. Ez a kiadás láthatóvá teszi a szünetet; nem állítja bizonyíték nélkül, hogy a felhasználónál tapasztalt összes várakozási ok megszűnt.

A beérkezett élő diagnosztika szerint egy valódi Local és egy .previous biztonsági másolat van. A kiválasztott, kiolvasott közös értékek a Localban és a projekt LOCAL_COPY részében egyeznek; a régi CONFIG rész ettől eltér. Az átírás időpontját a diagnosztika nem bizonyítja, így nem jelöltük ezt a forráskérdést megoldottnak, és nem cseréltük találomra a források prioritását.
