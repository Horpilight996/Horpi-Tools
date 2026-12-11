# 0.8.6.2 – célzott natív próba

1. Indítsd az új Lua fájlt a megszokott RPP-ben. Ha LOCAL/SHOW eltérést jelez,
   a táblázatban látszania kell a beállítás nevének és mindkét értékének. Ezek alapján
   eldönthető, hogy valódi eltérés maradt-e. A jelentés ugyanebben az ablakban van.
2. Recheck és Apply defaults gomb nincs. A jelentés automatikusan frissül, önmagában
   nem javít vagy alakít át projektet. Forrást választva megnyithatod a kapcsolódó
   Setupot, majd ugyanabba a jelentésbe térsz vissza.
3. Setup → GrandMA3: üres mezőben hint 127.0.0.1 / 8001 / 8000. A két tábla alatt
   az Alapparancsok / Alapváltozók felülírása a megszokott Zárolva/Feloldva gomb.
4. Kapcsold ki a GrandMA3-t, majd nézd meg a track- és control-szabályokat: az MA3
   oszlopok tűnjenek el. Visszakapcsolva az értékek maradjanak meg.
5. Bekapcsolt GrandMA3 mellett mindkét OSC-irányt kapcsold ki: már a Setup draftban
   piros OSC jelzés legyen a fejlécben. Hibás cím/port szintén jelezzen. Szabályos,
   de rossz gépre mutató cím felismerése még MA3-visszaigazolást igényel.
6. Health → régiós eltérések: Elfogadás után zöld sor, csökkenő aktív hibaszám.
   Visszavonás visszaállítja. Ctrl+S után az elfogadás az RPP-ben tárolódik;
   az érintett item pozíció-/hossz-/tartalomváltozása után ismét jelezzen.
7. About: beépített SE komponensek zöldek. Health/Help a rácson, SE mappa gomb
   megnyitja a REAPER resource Data/ShowEngine könyvtárát.
8. Profilok: adj nevet és infót, Profil mentése. A listában automatikus dátummal
   jelenjen meg. Betöltés után a LOCAL mezők draftba kerülnek, Alkalmaz/Mentés aktivál.
   A show nevét, dalait, showbeállításait nem tölti felül. Az import ellenőrzött
   .se-setup fájlt másol a Profiles könyvtárba. Azonos név új mentése új snapshot.

A Profilok szélesebb Setup-nézetet használ, hogy a négy oszlop és a Betöltés gomb
egyszerre látszódjon. A többi Setup-oldal szélessége megmaradt.

Alap export: Data/ShowEngine/Exports; SE-setlist export: Data/ShowEngine/Setlists.
Explicit korábbi útvonal megmarad. Az aktív show/setlist könyvtár metaadatai továbbra
is az RPP-ben vannak. A teljes saját MA3 plugin nem része ennek a javításnak.
