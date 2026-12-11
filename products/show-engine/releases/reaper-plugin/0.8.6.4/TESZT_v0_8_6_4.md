# 0.8.6.4 – célzott próba, nem újabb teljes végigtesztelés

Elsőként az új Lua fájlt indítsd a korábban elakadt projektben, a régi SE leállítása után.
1. Válassz LOCAL/SHOW forrást, nyisd meg a hibához tartozó Setupot. A Save és Cancel
   maradjon látható, hibaüzenet mellett is. Cancel visszavigyen; Save sikeresen mentve
   visszatérjen a jelentéshez vagy, ha már nincs hiba, a fő GUI-ba.
2. Hibamentes induláskor ne legyen külön minden-OK képernyő. A javítatlan eltéréseknél
   maradjanak a meglévő konkrét jelentéssorok és Setup-elérések.
3. Profilok: külön LOCAL/SHOW sor, hosszú név/infó olvasható több sorban, kompakt Load.
   Forrás betöltése → Save aktivál; Cancel nem. A név+infó+Profil mentése új fájlt készít.
4. Fejléc: Clean szellem; Live látható/aktívan piros; hibák mellett az SE-logó eltűnik,
   a cím olvashatóbb. Logóra kattintás nem nyit képablakot. OSC-jel a MA3 setupot nyitja,
   ahol a konkrét hibaszöveg van. Draft módosítása önmagában ne indítson működési hibát.
5. Setlist: a szűrő lent van; a fenti Info nem mutat tooltipet. A Copy actual az aktuális
   betöltött setlistből új mentést készít; az eredeti megmarad. Az export továbbra is az
   Export nézetben van. A normál mentés/törlés a meglévő működést használja.
6. Tracknév elírásánál a függő mezők együtt legyenek tiltva. MA3 Off → Save → On után
   a korábbi parancsok, változók és trackbeállítások maradjanak meg.
7. MA3: két, egy sorban lévő zárológomb; a két táblázat oszlopai egy vonalban.
   Control oldal aljára görgetve Add MIDI Item hossz + Set key elérhető.

A projekt tartós SHOW-adataihoz továbbra is REAPER Ctrl+S kell. Profil nem teljes showbackup.
Natív REAPER/MA3 működést az automatizált tesztek nem igazolják. A Tools updaterhez a
kezelő újraindítása után a normál Frissítés használható; feltöltés itt nem indult.
