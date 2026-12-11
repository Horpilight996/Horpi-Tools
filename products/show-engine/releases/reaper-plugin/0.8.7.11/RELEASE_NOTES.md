# ShowEngine 0.8.7.11 – profil Load és mentés működési javítása

Alap: a 0.8.7.10 ellenőrzött másolata. Egyetlen önálló Lua. A nyelvi munka továbbra is a végén marad.

## 1. SHOW sor

A Profiles táblában a SHOW mindig első sor és betölthető. Korábban csak az első tényleges mentett Show-setup megjelenése után került be a listába. A sor láthatósága most külön van a mentett Show-setup létezésétől: startup továbbra sem találhat ki mentett Show-adatot azért, mert a SHOW sor látszik.

## 2. Hiányzó MIDI-kimenet és szín-Save

A beállításadatok megőrzése külön van az elérhetetlen hardverkimenet alkalmazásától. Ismert, de jelenleg hiányzó/letiltott MIDI- vagy nem elérhető audio-kimenet esetén a beállítások mentődnek, az adott kimeneti routing nem módosul. A visszajelzés kifejezetten „Settings saved” kezdetű figyelmeztetés, nem sikertelen mentés.

Profil Load az elérhető profil-kimeneteket ténylegesen alkalmazza; a hiányzók szándékát megőrzi. A setup újranyitása nem cseréli vissza ezt a mentett szándékot a hardver pillanatnyi állapotára. Így egy későbbi puszta palettaváltás/Save nem próbálja újraalkalmazni és hibásként blokkolni a változatlan hiányzó MIDI-kimenetet. A régi MIDI OUT / MIDI OUT N neveket a kimenettervező kompatibilisen kezeli.

Hibás routingformátum és egyéb ténylegesen érvénytelen szerkesztés továbbra sem lesz hamis siker. Ha a hardver alkalmazása után a fájlmentés hibázik, a korábbi fájl/projektkonfiguráció mellett a trackállapot is visszaállításra kerül; visszaállítási hiba külön jelezhető.

## 3. Load azonnal alkalmaz

A Profiles Load a profilban tárolt összes Local-beállítást egyszerre alkalmazza és a közös mentési útvonalon megőrzi. Nem csupán tervezetet készít, nem kell utána setuponként Save. A régebbi profilból hiányzó helyi mezők saját defaultot kapnak, nem a másik előző profil értékét öröklik. Az elérhető kimeneti tervező is lefut.

Load után Cancel már nem tölti vissza az előző profilt; csak az azóta nem mentett szerkesztést vonja vissza. Load-hiba esetén a korábbi aktív profil marad érvényben. A Show-adatok (például zenekar/helyszín/dátum, Showhoz tartozó szerepnevek) és a külön System-beállítások nem változnak meg Local-profilként. A Base tárolási PDF ellenőrizve, a frissebb chatpontosítások elsőbbségével.

## 4. Nincs külön Update gomb

A külön Profiles Update gomb és az önálló profile_update művelet kikerült. A közös setup Save automatikusan a betöltött Localt frissíti; a táblasor puszta kijelölése nem mentési cél. Show használatakor a meglévő Show-mentés/autosave Local szabály megmaradt. Save profile külön új pillanatkép készítése, Load azonnali alkalmazás, Delete törlés a korábbi védelemmel.

## Ellenőrzés és határ

10 meglévő függvény módosult, 638 meglévő változatlan, 1 elavult művelet eltávolítva, 2 közös segéd hozzáadva; összesen 650 egyedi függvény. A nem érintett inicializálási állapot/API/tárolás az előzővel egyezik.

A célzott offline próba ezúttal a VALÓDI routingtervezőket és írókat használta, csak a natív eszköz-/track-/fájlrendszerhatárt modellezve: mentés előtti SHOW sor; több eltérő beállítás azonnali Loadja; elérhető és hiányzó MIDI eszköz; puszta szín-Save routingújrapróba nélkül; aktív profil és külön System megőrzése; adat- és track-visszaállás fájlhibánál; érvénytelen routing elutasítása; Show/autosave célpont; Update eltávolítása. Eredmény work/se08711/CHECKS.json. Valódi felhasználói fájlírás és natív REAPER-futtatás nem történt.

A slideralakok, egyéb GUI-polish, Create/Edit/Version kölcsönös ablakbezárása, Auto name, régi fájlok migrációja és teljes funkció-/hardver-/export-/tiszta gépes próba továbbra is hátra. Nem állítjuk, hogy a 650 függvény mindegyike teljes körűen tanúsított. Korábbi release és user Sources/Feedback érintetlen; feltöltés nem történt.
