# ShowEngine 0.8.7.13 – profilazonosítás név + info szerint

Alap: a 0.8.7.12 ellenőrzött másolata. A felhasználó pontosította: horpi / üres, horpi / default és horpi / teszt három külön profil. A korábbi név szerinti azonosítás ezért hibás volt; ez a hiba a .7.12 GUI Save profile hívásával reprodukálva.

- Save profile a név + info párost azonosítja. Eltérő páros külön fájl, azonos páros ugyanazt a fájlt írja felül.
- Új fájlok például LOCAL - horpi.se-setup, LOCAL - horpi [default].se-setup és LOCAL - horpi [teszt].se-setup. A meglévő fájlokat olvassa, nem nevezi át és nem törli.
- Közös setup Save a betöltött Local fájlját frissíti, megtartva annak név/info azonosságát. Show használatakor továbbra is az autosave Local a cél. A listában kijelölés nem mentési célváltás.
- Ha tiltott karakterek eltávolítása után két eltérő profilnak azonos fájlnév jutna, a mentés hibát jelez, nem írja felül a másik profilt. Nincs számozott másolat vagy tartós backup.
- A REAPER/ShowEngine mappaszerkezet megmarad. Ezen a gépen a régi Data/ShowEngine alatt maradt, azonos System-fájl ellenőrzés után eltávolítva.

Ellenőrzés: a korábbi hiba reprodukciója, a tényleges Profiles GUI Save profile callback új hívási útja, név+info különválasztása/azonos páros felülírása, betöltött profil célzott frissítése másik profil érintése nélkül, Show→autosave, fájlnévütközés elutasítása. Minden natív/fájl-IO utánzott, REAPER nem indult. A teljes korábbi Load/routing és startup hibák natív működését ez nem igazolja. 3 meglévő függvény, egy nyelvi üzenet és verzió változott; többi GUI elrendezés érintetlen.

A Show Tools Hub külön projektjében javult a közös session-megújítás, a bizonytalan sorok láthatósága, a távoli-only kiadások kijelölt egyeztetése és a hat státuszpötty helye. A háttérkód-frissítést a Hub végzi; az agent nem indított távoli Update/deploy/törlést.
