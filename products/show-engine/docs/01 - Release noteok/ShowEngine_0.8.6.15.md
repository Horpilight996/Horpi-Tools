# ShowEngine 0.8.6.15

Kizárólag a .14 feedback első javítási köre: Setup és startup.

- A Show setup végén az ImGui helyfoglalása javítva; a Setup gyermekablakai levágott/rejtett állapotban is párban záródnak.
- Az indulási jelentés megvárja a frissítésellenőrzés befejezését. Ellenőrzés közben nem indítható el az SE; a kész eredmények újraellenőrzés után jelennek meg. Ismeretlen eredményhez nincs látszólag használható Update gomb.
- A 15 másodperces számlálót az SE-ben végzett tényleges művelet állítja vissza, az egér puszta mozgatása nem. Profilválasztás és függő beállításválasztás mellett nem indul automatikusan.
- A sikeres export után visszaálló spacer, rendezési és marker-szűrő mezők munkameneti értékek. Új profil/Show setup mentés nem írja ezeket; régi profilból sem töltődnek vissza. Exportmezők nem jelennek meg startup profilütközésként. A tartós beállítások és a Show adatai megmaradnak.

Ellenőrzés: Lua 5.4 fordítás; számláló és startup kirajzolási út; frissítésellenőrzési állapotok; Setup helyfoglalás és gyermekablak-párosítás; profilok mentése/betöltése és Show-adatok megőrzése. Natív REAPER-próbát a felhasználó végez.

A további feedback (ikonok, FPS-felismerés, nézetváltók, sliderek designja/húzása, BPM-ellenőrzés, Create/Edit/Version és exportelrendezés) nincs ebben a kiadásban. SWS megmaradt. Hub és online adatbázis nem változott.
