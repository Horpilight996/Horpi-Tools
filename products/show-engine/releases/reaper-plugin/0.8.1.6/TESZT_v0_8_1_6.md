# ShowEngine 0.8.1.6 – célzott GUI-próba

A felhasználó kérésére javított 0.8.1.6 kód: 02 - Code/ShowEngine_by_Horpi_v0_8_1_6.lua. Az elutasított 0.8.1.6 és minden munkalépés megőrizve a fejlesztői work/setup0816 mappában. A futó SE-t állítsd le, majd indítsd újra ezt a Lua-fájlt, hogy a már memóriában futó példány helyett a javítás töltődjön be. Ez GUI-kör, nem OSC/Auto Patch bekötés.

1. Indulás, Home / Manager / Export / Setup váltás. A verzió 0.8.1.6 legyen. Minden Setup alap szélességű, csak Preferences dupla; közös magasság és elérhető Save/Apply/Cancel.
2. Track: Role címkék egy sorban, Name 146 px, On/Off alapból 36 px és a szöveghez igazított Muted/Unmuted; Pin a Used után, majd Live/Custom1/Custom2/GMA3. Csoportcímek és két soros fejlécek középen. Jobbra görgetve Route teljes. A GMA3 preset változtatása Apply + újranyitás után megmaradjon; Cancel dobja el. Normál Play-re ettől még ne változzon a mute.
3. Marker: Name kitölti a fennmaradó részt, nincs vízszintes görgetés. Active/Export/Color azonos szélesség, fejlécek igazítva. Unlock base marker names mellett Locked (még szürke).
4. Control: Status és rövid hiba, teljes részlet tooltipben; Channel/Note egész szám, a fejlécek férjenek ki. Görgess jobbra: Fix all a Fix oszlopa alatt. Sok Control-sávval az Auto Patch és a globális setterek is elérhetők maradjanak, kisebb képernyőn szükség esetén külső görgetéssel.
5. Auto Patch egy tábla: Channel / Note / MA3 item number, Start/Step, közös No range / Full range a Patch mellett. Mellette Output / MA3 Object / Key és három Apply. Szürke előkészítés, nem javít/patch-el még.
6. Playback Standard/Live: kompakt label/control, Region end action, Playback on song change, Auto clock change. Live alatt Safety. A már működő listák megőrzik a régi tárolási kulcsokat.
7. Show setup: Venue és Date azonos magasság, a naptárgomb is. Részleges dátumokat is lehet választani, a Manager dátumkezelése maradjon jó. First song position / Default region length két sor, Timecode FPS.
8. MA3: Local/MA3 IP és két külön fogadóport érthető példával; kompakt MIDI output. Egy OSC funkciótábla Command/Variables oszloppal. A tetején a Create/Edit song bekeretezett címkesablonja legyen. Command/Variables magában a táblázatban, vízszintesen görgethetően; a teljes érték tooltipben is elérhető. Nincsenek Setup/Data gombok vagy részletablak. Edit/Current song bent, Create version nincs. A kapcsolók és parancsmezők még szürkék, hálózati küldés nem történik.
9. Customization: két paletta egymás mellett, mindkettő alatt saját preview. A működő Software paletta választása frissítse az előnézetet; az Export paletta még előkészítés. Live mode in fullscreen név.
10. About: csak verziószám, egy soronként; Check update férjen ki. Health check kompakt gomb. A Health továbbra mutassa a részletes frissítési állapotot.

## Elvégzett ellenőrzések

Lua 5.4 szintaxis/egyedi kulcsok/függvények/szöveghivatkozások; 21 korábbi regresszió, 15 Setup-regresszió, 3 indulási/főciklus-próba és a régi indulási hiba reprodukálása, 7 új célzott próba: sikeres. A korábbi globális függvények megmaradtak. Az elfogadott Export mappaoldal kódja változatlan.

Tényleges Lua rajzolók Dear ImGui-val, szimulált REAPER API-val: három nyelv, 1280×720 és 1920×1080, görgetett nézetek, 80 Control-sáv; 13/16 px betűméret és teljes Home/Manager/Export/Setup főciklus. Natív REAPER-, MIDI-, MA3- vagy OSC-próba nem történt. A GUI végleges elfogadása a saját REAPER-próba után lehetséges.

GMA3 mute automatikus alkalmazása/visszaállítása, OSC hálózat, MA3 plugin és a szürke patch/setter mezők működése a következő bekötési körök feladata. A döntések a Sources/BOOKMARK_MA3_OSC_0816.md fájlban vannak.

A méretezés ellenőrzése képi átnézéssel együtt történt. A natív REAPER megjelenését és a saját show-n való használatot ez nem igazolja. A következő verzióról és a GUI elfogadásáról a felhasználó dönt; 0.8.1.x marad.
