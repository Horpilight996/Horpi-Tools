# 0.8.4.2 – REAPER-ellenőrzés

Indítsd a `02 - Code/ShowEngine_by_Horpi_v0_8_4_2.lua` fájlt; About: 0.8.4.2.
A kódot nem kell soronként átnézni. Egy másolt show-n próbáld:

1. Customization: Standard 4 oszlop, Live 2; az inaktív dalok elrejtése külön
   változzon. Apply, váltás Standard/Live, Save, Ctrl+S, újranyitás.
2. Nyitási irány: Left/Right/Center, majd keskeny Setup-oldalról Track rolesra és
   vissza. A megfelelő oldal/közép maradjon, monitorszélen férjen a képernyőre.
   Fullscreen Live és vissza után ne maradjon nagy vagy elcsúszott az ablak.
3. MA3: csak a közös OSC-tábla görgessen; Actual/Duration/Timecode start és az alsó
   Export setup gomb legyen elérhető. A hálózati részek szürkék, még nem funkciók.
4. About / Health Updates: azonos normális gombméret, GrandMA3 Remote egy sorban;
   csak újabb verzió gombja aktív. Indulás/Check update ne villantson konzolablakot.
   Health középen, Help valódi rövid súgót nyit; Update egyelőre letöltési oldalt.
5. Export: helyes spacer után például a dalszámnál nagyobb számot írj a listába.
   A hiba a túl nagy számot/maximumot mutassa, az ablak magassága ne változzon.
   Más típus/formátum és hosszú útvonal mellett is maradjon az elrendezés.
6. Főnézet: show-adatok középen; Version dialógusban a dalnév középen;
   fullscreen órán tényleg nagyobb szöveg; Live/Health ikon a gombon belül.
   Control sikeres sor zöld OK, Auto Patch Start/Step fejlécek középen.
7. Rövid működési próba: marker hotkey, MIDI-routing, Control note/channel és Fix,
   dal/verzió létrehozás, setlist Load/Update. A korábban jó működés maradjon jó.

Belső ellenőrzés: Lua szintaxis, mentés/migráció és működési regressziók, háromnyelvű
Dear ImGui rajzolás + kisebb felbontás/nagyobb betű; helyi Windows indítópróba.
Ezek nem helyettesítik a natív REAPER-show próbáját. Új funkciók és automatikus
telepítő nem tartoznak ehhez a javító körhöz.
