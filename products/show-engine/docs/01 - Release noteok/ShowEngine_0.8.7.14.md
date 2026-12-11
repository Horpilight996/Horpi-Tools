# ShowEngine 0.8.7.14 – közös telepítőletöltés biztonságos lezárása

Alap a .7.13 hash-ellenőrzött másolata; a név+info profiljavítás megmarad. A közös health_process_update eddig a REAPER/SWS telepítő letöltése után azonnal Start-Process hívással elindította azt, miközben a REAPER futott. Ez minden hívó nézetben, így startupból, Health checkből és Systemből is ugyanaz a hiba volt.

A meglévő közös függvény most csak letölt. A külső telepítő automatikus indítása megszűnt; a letöltési eredmény helye és a projektmentés/minden REAPER-ablak bezárása utáni kézi telepítés teendője a meglévő eredményüzenetben jelenik meg. Nincs új frissítő, külön startup-ág vagy ablakonkénti javítás. A fájlok az egyeztetett REAPER/ShowEngine/System/Updates/Components alá kerülnek. A letöltési host- és EXE-tartalomellenőrzés megmarad.

Ellenőrzés: a régi azonnali indítás reprodukálva a közös függvényből előállított szkriptben. Az új REAPER és SWS letöltési ágban nincs telepítő-/alkalmazásindítás vagy folyamatleállítás, a befejezés csak üzenetet ad. A teljes Lua fordítható, a generált PowerShell szkriptek végrehajtás nélküli szintaxisellenőrzése sikeres. 1 meglévő függvény és verzióblokk, plusz 1 nyelvi üzenet változott; nincs új függvény, 856 meglévő blokk változatlan. Natív REAPER, letöltés és telepítő nem futott a próbában.

A ReaPack által kezelt kiegészítőfrissítés és az SE saját Lua-aktiválása külön meglévő mechanizmus; ez a kör a futó host mellé automatikusan elindított külső REAPER/SWS telepítők hibáját javítja. A korábbi teljes Load/MIDI/startup és a Show Tools SERVICE szerverhiba nincs ettől lezárva. Jelszócsere, távoli feltöltés, deploy nem történt.
