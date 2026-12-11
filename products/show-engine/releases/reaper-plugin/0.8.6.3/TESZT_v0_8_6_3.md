# 0.8.6.3 – rövid natív próba

1. A korábbi SE-t állítsd le; csak az új Lua fusson. Egy mentett próba-RPP-vel kezdd.
2. Indításkor, ha forrásválasztás van: válassz LOCAL/SHOW-t. Ugyanabban az ablakban,
   ugyanolyan méretben maradjon a jelentés és az eltérések. A választás inaktív.
3. Setupban változtass egy beállítást, Apply, majd Save. Ne fagyjon; hiba esetén
   olvasható üzenet maradjon. Újranyitással ellenőrizd a beállítás megmaradását.
4. Profilok: név + info, mentés. Azonnal jelenjen meg a sorban. A korábbi Horpi
   tesztprofil nem került fájlba a blokkolt mentés miatt: ezt újra kell menteni.
   Változtass egy LOCAL és egy SHOW beállítást, Load, Apply/Save: mindkettő álljon
   vissza. A Load draftot tölt; a profil nem a show tartalmának másolata.
5. Health: régiós eltérések Accept all → zöld sorok és aktív hiba nélkül nincs ikon.
   Revoke all visszahozza. Más aktív Health-hiba esetén az ikon természetesen marad.
   Ctrl+S az elfogadásokat is az RPP-ben menti. REAPER háttérbe küldése álló
   lejátszásnál ne okozzon sárga/zöld villogást automatikus audio-bezárás esetén.
6. GrandMA3: destination üresen 127.0.0.1; in/out port eltérő. MA3 On + mindkét
   OSC Off → piros ikon. Érvényes draftnál ne maradjon régi OSC-hiba. A táblák
   alján mindkét teljes lock/unlock gomb látszódjon. MA3 Off elrejti a track/control
   MA3-mezőket, a megőrzött adatok visszakapcsolás után megmaradnak.
7. About: SE Folder a Help alatt megnyitja Data/ShowEngine-t. Engine-nevek aktuálisak.
8. Show setup → Add MIDI Item: válassz hosszt és gyorsbillentyűt. Save után jelölj
   ki MIDI control alatti tracket, állíts kurzort aktív dalrégióba, nyomd a billentyűt.
   Üres MIDI item keletkezzen a rácson. Próbáld lejátszás közben is. Más tracken vagy
   dalon kívül ne készüljön. A hossz rácsegység, nem másodperc; próbáld mind a hatot.

Az automatizált tesztek nem helyettesítik ezt a natív próbát. Elsőként Apply/Save
és profil-visszatöltés ellenőrzése fontos, utána OSC és Add Item. A teljes saját
MA3 plugin és valódi peer-visszajelzés még nincs ebben a csomagban.
