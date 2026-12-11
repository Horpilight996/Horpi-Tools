# ShowEngine 0.8.7.28 — Version finomítás és startup-áttekintés

Alap: 0.8.7.27 ellenőrzött másolata. Fejlesztői tesztkiadás, natív REAPER-próbára.

- A Version All/None visszakapta a .26 körfogantyús, telt kapszula-alapú megjelenését, enyhén kisebb, 24 px magas méretben. A .27 folyamatos húzása és elengedéskori rögzítése megmarad. Más sliderfajták változatlanok.
- Marker/MIDI között 72 px térköz. A marker-rács elfogadott formázása és a hatos adatgrid változatlan. A MIDI-név oszlop rövidebb; a Ch és Note legalább 42 px és a feliratukhoz igazított szélességű, a görgetősáv helyét is levonva.
- Startup: a meglévő összehasonlítási séma setupcsoportjai jelennek meg a nyers mezősorok helyett: egyéni némítások, audio/MIDI kimenetek, hotkeyek, playback, folders, Remote IP-k, megjelenés, mentett exportbeállítások. Csak a ténylegesen jelen lévő csoportok látszanak. Local oszlopban a beállítások száma, Show oszlopban egyezés vagy eltérésszám; zöld/sárga jelzés.
- A csoport sorára mutatva látszanak a mezőnkénti Local/Show értékek. A profilválasztás és mentési/összehasonlítási szabály változatlan; a GUI a meglévő összehasonlítás eredményét összesíti.
- Startup setupgombokból öt fér egy sorba. A cím és a gomb fölött is olvasható a hiba részlete. Az infó kiírása nagy szóközblokkok helyett rövid elválasztókat használ.
- A startup ImGui ablak/gyermekablak lezárása nem látható állapotban is kiegyensúlyozott.

Az elfogadott óra, Songs-görgető, HD Split és Auto save profilfolyamat változatlan. A startup működési döntései, számlálója és adatbesorolása változatlanok. Ez az áttekintési rész javítása, nem a teljes startup/updater véglegesítése. Egyablakos szabály továbbra sem aktív.

Ellenőrzés: egy célzott elkülönített ImGui-próba Version geometriával, MIDI-sávszínnel, egysoros Ch/Note fejléccel, legalább 70 px mért réssel, marker/All-None kattintásokkal; startup több belső mezőből készülő csoportsoraival és eltérésjelzésével. A változatlan üzleti/adatkezelési és elfogadott felületi források egyezését ellenőriztük. REAPER nem indult; natív próba Horpi feladata.
