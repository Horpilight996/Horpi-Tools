# ShowEngine 0.8.7.19 – digitális szegmensek rajzolási hibája

Alap: 0.8.7.18 ellenőrzött másolata.

A felhasználói képen a digitális számok szétestek. Az előző implementáció egy-egy szegmenst négy külön élsimított háromszögből töltött ki, ráadásul fordított pontsorrenddel. Ez belső élsimítási vonalakat és hibás peremet eredményezhetett. A korábbi PIL-minta ezt a natív ImGui-élsimítási hibát nem modellezte.

A meglévő ui_clock_digital minden szegmenst egyetlen óramutató járásával egyező konvex kontúrként tölt ki a natív PathLineTo / PathFillConvex API-val. Nincs belső háromszögél. Az API használatát a helyben telepített ReaImGui saját demója alapján ellenőriztük.

A felhasználó további pontosítása szerint a normál számjegy néhány pixellel alacsonyabb maradt. A digitális látható magasság központi aránya .74 helyett .64, kb. 1.7–2 alapképpont csökkentés; a normál órát, a keretméretet és a többi fejlécet ez nem változtatja. A tényleges optikai egyezés natív próbára vár.

Kizárólag egy meglévő függvény, egy magasságarány és verzió módosult; a többi Lua-kód byte-azonos a .18-cal. Nincs új helper, kép, font, felhasználói adatírás, REAPER-indítás vagy feltöltés.

Célzott offline ellenőrzés: régi fordított pontsorrend kimutatva; minden új szegmens konvex, megfelelő irányú, egy kitöltésből áll és lezárt, TC/System és Standard/Live két digitális stílusában. A végső natív rasztereredményt Horpi ellenőrzi; ezt a kiadás nem tekinti már igazoltnak.
