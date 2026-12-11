# ShowEngine 0.8.6.21 – közös vezérlők és Roles

2026-10-30 · Fejlesztői tesztkiadás · Alap: 0.8.6.20

- A bináris és többállású egyenes csúszkák közös méreteket használnak; a felirat hossza nem vált másik vezérlőtípusra. A húzás és az állások jelölése egységes.
- A HD split ív és az export körív közös ívrajzolót használ; kompaktabb sín és fogantyú, a körnél megmarad a 12/2/4/6 óra szerinti kiosztás. A rámpa csak 4 pixelt emelkedik. A méretezés eredeti számbillentyűs/Ctrl-kattintásos bevitele megmaradt.
- Track roles: csoportcímek az oszlopaik fölött, elválasztókkal és a táblához igazodó vágással.
- Marker roles: No/Name méretezés, a többlethely a névhez kerül; az utolsó sor Global add marker. Active/Export/Color/Hotkey az első oldalon marad.
- Control roles: mindhárom oldalon azonos méretű adatmezők; a Fix all a Status alatt. Az alsó beállítások és Add MIDI item a felső No/Name határvonalához igazodnak.

A lépcsős görgetés kódja, a .20 ablakkezelési javításai és a mentett beállítások változatlanok. 10 meglévő függvény módosult, 1 közös segédfüggvény került be; 609 változatlan.

Offline ellenőrzés: Lua fordítás és változtatási kör; 9 ablakkezelési regressziós próbasor; 38 vezérlő/húzás/határ/állapot próba; 54 nézet/nyelv/szélesség kombináció CPU Dear ImGui környezetben. Natív REAPER-teszt nem történt.

A startup/profilkezelés, a Create/Edit/Version teljes elrendezése és a többi oldal GUI-javítása későbbi kör. Az itt használt közös vezérlők kinézete változik, az oldalak teljes elrendezése még nincs átdolgozva.
