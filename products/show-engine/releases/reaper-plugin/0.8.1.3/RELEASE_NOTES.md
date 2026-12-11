# ShowEngine 0.8.1.3 – indulási hiba javítása

2026-10-05. A felhasználó error.png képe: `attempt to call a nil value (global 'draw_main_tabs')`, 0.8.1.2, 10659. sor. A Setup-forrásblokk cseréjének záróhatára a következő Header jelölő volt; a köztes Main tabs függvény így kimaradt az összeállított kódból.

A 0.8.1.1 meglévő **draw_main_tabs** függvénye változtatás nélkül visszaállítva. A két kiadás globális függvényeinek összevetése szerint ez volt az egyetlen eltűnt definíció. Új UI vagy működésmód nincs; a 0.8.1.2 összes Setup-javítása megmaradt. Csak a helyreállítás és kiadási verziómetaadat változott.

A korábbi oldalankénti tesztek a teljes Home-indulást nem fedték le, ezért a hiba átment. Új regressziós teszt reprodukálja a hibás 0.8.1.2 pontos hibáját, majd a javított kód startup + teljes főciklusának Home/Manager/Export útvonalát végigfuttatja. Dear ImGui renderben is a tényleges loop futott mindhárom oldalon, három nyelven; nem külön kiragadott Setup-rajzoló.

A 0.8.1.2 és 0.8.1.1 kódja változatlanul megmaradt, ellenőrzőösszegük ellenőrizve. A 0.8.1.2 kiadás indulási hibás; a további teszthez **0.8.1.3** használandó. Natív REAPERben a felhasználói próba még szükséges; a tesztkörnyezet az alkalmazás főciklusát futtatta, de a REAPER API-ját helyettesítette.
