# ShowEngine 0.8.7.15 – kijelölt Local-profil frissítése

Alap a .7.14 hash-ellenőrzött másolata. A hibát az okozta, hogy a Profile save név+info alapján keresett/hozott létre fájlt, de egyáltalán nem használta a kijelölt sort. Átírt infóval ezért a kijelölt profil helyett új készült. A régi viselkedés a tényleges setup_profiles GUI callbackből reprodukálva.

A mentési szerződés:
- Nincs kijelölt Local: Save profile, név+info szerinti snapshot. Eltérő páros külön profil, azonos páros ugyanarra ment.
- Kijelölt Local: ugyanaz a gomb Update felirattal a kijelölt profilt frissíti. Név/info módosításakor a fájl olvasható új nevet kap, a régi fájl megszűnik; egy profil egy fájl marad. Egy másik már létező profil azonosságára átírás elutasítva.
- Kijelölt autosave: ugyanaz a LOCAL.se-setup frissül, a neve LOCAL - Auto save marad.
- Közös setup Save továbbra is a BETÖLTÖTT Localt frissíti, függetlenül a Profiles táblázat másik kijelölt sorától. Show esetén az autosave Local a cél. A kijelölt profil frissítése nem tölti be önkényesen a másik profilt.
- Betöltött profil név/info szerkesztése után a futásidejű célútvonal is frissül, a következő közös Save nem hozza vissza a régi fájlt. Sikertelen régi-fájltörlésnél az új fájl eltávolítva, a korábbi profil megmarad. Nincs tartós backup vagy számozott változat.

A javítás két meglévő függvényben van: functions/profiles.lua profile_save a mentési gazda, pages/setup/profiles.lua setup_profiles a közös gomb feliratát választja. A meglévő profile_new_path, setup_write_file és setup_store_local használatban maradt; nincs új függvény, új gombtípus, új szövegpéldány vagy párhuzamos frissítő. A .7.14 telepítőletöltési védelem változatlan. 2 függvény és verzióblokk módosult, 855 meglévő blokk változatlan.

Célzott offline próba: a .14-ben kijelölt/átírt profilból negyedik fájl lesz; a .15-ben három marad. Tényleges GUI callbackkel tesztelt kijelölés, Update felirat, név+info szerkesztés, betöltött célútvonal, másik profil érintetlensége, kijelölés/betöltöttség különbsége a közös Save-nál, kijelölés nélküli új snapshot, autosave, ütközés és fájltörlési hiba. Minden natív IO utánzott; a REAPER-t az agent nem indította. A korábbi teljes Load/routing/startup és Hub SERVICE szerverhiba ettől nincs natívan lezárva.
