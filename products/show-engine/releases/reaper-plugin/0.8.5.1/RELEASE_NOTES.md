# 0.8.5.1 – 2026-10-12

Alap: 0.8.5.0. A felhasználó natív próbája alapján a SHOW-mentés és a report
hibafelismerése jó; ezek alapműködését megtartjuk.

- Két beállításcsoport: SHOW és LOCAL. LOCAL Save a fix gépi fájlba ment;
  ugyanaz a fájl másolható és Importtal betölthető. Külön Export gomb nincs.
- Save és Import az Aboutban; a Show setupból kikerült minden új tárolási,
  report- és választógomb. SHOW továbbra az RPP-be kerül, Ctrl+S mentéssel.
- Induláskor létező mentett LOCAL esetén LOCAL ↔ SHOW összehasonlítás,
  enélkül SHOW ↔ DEFAULT SETTINGS. Régi GUI-értékek és mentetlen gépi
  munkabeállítások nem számítanak mentett LOCAL Setupnak. Egyezésnél nincs kérdés.
- A választás és a report ugyanabban az indulási ablakban jelenik meg.
  A fő SE csak a ShowEngine indítása gomb után nyílik. Report Setup-gombjai
  ugyanebben az ablakban szerkesztenek; bezárás után újraellenőrzés.
- Az indulási ablak X-e kilép, nem hagyja ki a választást és a reportot.
- Import csak LOCAL értékeket tölt draftba, a SHOW adatait nem cseréli le;
  Apply/Save véglegesít, Cancel eldobja az importot.
- Az új régió/start-marker háttérkövetés megszűnt. Meglévő SE-showban
  az új startup-default rutin nem mozgat/hoz létre markert. Nem-SE projekt
  külön átalakítása továbbra létrehozza a régióeleji start markereket.

21 megtartott működési regresszió, 16 tárolási/indulási próba és valódi
LOCAL fájlmentés/import visszaolvasás; 21 háromnyelvű desktop és 7 kisebb
képernyős/font16 Dear ImGui nézet sikeres. Natív REAPER-próba még szükséges.
Minden korábbi release-fájl változatlan. OSC/GitHub/új MIDI-item nem e kör scope-ja.
