# ShowEngine 0.8.1.3 – indulási hotfix

Kód: ../02 - Code/ShowEngine_by_Horpi_v0_8_1_3.lua. Ez a 0.8.1.2 indulási hibáját javítja; a Setup kialakítása és a még szürke funkciók állapota nem változott.

## Elvégzett ellenőrzés

- Lua 5.4 szintaxis; egyedi függvény- és szövegkulcsok, hiányzó literális fordítás nincs.
- A 0.8.1.2 hibáját a startup és teljes Home főciklus futtatásával reprodukáltuk: hiányzó draw_main_tabs.
- A javított startup → Home frame eléri a meglévő draw_main_tabs függvényt és ütemezi a következő frame-et.
- Tényleges Manager és Export főciklus is ugyanazt a függvényt hívja; a fülek normálisan oldalt váltanak, dalszerkesztés közben tiltva maradnak.
- Dear ImGui: teljes loop, Home/Manager/Export, angol/német/magyar, beágyazott ikonok, 1280×720. Kilenc felületkép; a főablak megjelent, vezérlő-túlcsordulást nem észleltünk.
- A 0.8.1.1 globális függvénydefinícióinak mindegyike jelen van a javított kódban. Csak a visszaállított főfül-rajzoló és verziómetaadat tér el a 0.8.1.2-től.
- A korábbi két kiadási Lua SHA256 értéke változatlan.

Ez **helyettesített REAPER API-val végzett indulási és GUI-regresszió**, nem natív REAPER futtatási bizonyíték.

## Natív próba

1. A szokásos módon a **0.8.1.3 Lua-t** töltsd be; a 0.8.1.2 hivatkozását cseréld az új fájlra.
2. Indításkor a Home-nak hibaablak nélkül meg kell jelennie.
3. Alul válts Managerre és Exportra, majd vissza Home-ra. Mindhárom oldal jelenjen meg.
4. Nyisd meg és zárd be a Setupot; a keskeny nézet és görgetős táblák maradjanak meg.

A további részletes Setup-tesztek az előző kiadás útmutatójában: ../../Release_0.8.1.2/03 - Test guide/TESZT_v0_8_1_2.md. Ezeket az új 0.8.1.3 kóddal végezd. A MA3/Fix JSFX/Auto Patch helyőrzők ettől a javítástól még nem lettek működő funkciók.
