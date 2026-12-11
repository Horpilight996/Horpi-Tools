# Rövid célzott próba – 0.8.6.5

Nem szükséges ismét az egész szoftvert végignézni. A 02 - Code mappából az új
ShowEngine_by_Horpi_v0_8_6_5.lua fájlt indítsd; a régi fájlt nem írtuk át.

1. Health: nézd meg, marad-e nyugalomban a jelzés álló REAPER mellett. Ha újra
   megjelenik, nyisd meg: a megnyitáskori oknak olvashatónak kell maradnia akkor is,
   ha az élő állapot közben helyreáll. Ebből lesz megállapítható, maradt-e másik ok.
2. Hibás indulásnál Setup → mentés után a jelentés maradjon nyitva; másik hiba
   Setupja is elérhető legyen. „Vissza a jelentéshez” mentés nélkül visszavisz.
3. Mute-táblában egy cella kapcsolása ne változtassa a többi kijelzett értéket
   (a SONG/LIVE szándékos kölcsönös kizárása kivétel). Átírt tracknév csak mentve éljen.
4. Add MIDI Item: Preferences → Control elején. SE-indítás: About alján.
   A „Set key” a REAPER saját hotkey-ablakát nyitja. A MIDI item a kijelölt Control
   trackre kerül a meglévő feltételekkel; ehhez a futó SE szükséges.
5. Profilnál a sor elején jelölj, majd a Save profile melletti Load töltsön draftba.
   A fő Save aktiválja, Cancel elveti. Az eredeti Live képet és az OSC feliratot
   elég egy pillantással összevetni; nincs új ikonváltozat kitalálva.

A natív próbád eredményéig ezek kód- és tesztkörnyezeti javítások, nem igazolt
teljes REAPER/MA3 működés. A Tools updater külön feladat.
