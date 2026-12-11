# ShowEngine 0.8.1.4 – célzott próba

## Betöltés

A 02 - Code/ShowEngine_by_Horpi_v0_8_1_4.lua fájlt töltsd be REAPER-ben; a fejlécben 0.8.1.4 legyen. Korábbi kiadás maradjon meg. A projektadat-próbához az RPP-t is mentsd.

## GUI

1. Indulás, majd Home / Manager / Export és Setup megnyitás; nincs indulási hiba.
2. Preferences széles, a többi kategória keskenyebb. Válts köztük oda-vissza ugyanabban az ablakban; az alsó Save / Apply / Cancel végig elérhető.
3. Track: Role / Name / Used sorrend, csoportfejlécek és teljes feliratok. Görgess jobbra is: Routing és Out. A Muted/Unmuted a sáv tényleges draftállapotát jelöli; kattintva váltson mindkét irányba. Song és Live ne lehessen egyszerre aktív. Cancel dobja el, Apply tartsa meg a módosítást.
4. Marker: görgetősáv a sorok közelében, Global add a Hotkey alatt látszik; alapnév-kapcsoló a teljes tábla alatt. Jobbra görgetve Cue mode és Timebase, fejléc ne lógjon ki a táblából.
5. Control: minden control gyermek szerepeljen; note/channel egész szám. Kompakt Fix és két Auto Patch sor. Ezek szürke előkészítések, nem kérünk valódi javítás/patch végrehajtást.
6. Playback mindkét fül, Live alján Safety; világosabb nevek. Show setup: Gap between songs és az alsó HD audio layout is elfér.
7. GrandMA3: három kis kapcsoló; Send/Receive OSC. Az öt táblázatos oszlop egyszerre látszik, Name/BPM/Duration az elején. Lefelé görgetve további funkciók és Export setup. IP/Port tooltip formátumot mond, nem gépi alapértéket. OSC nincs még bekötve.
8. Customization: Language, színek, Grid, kapcsolók nem nyúlnak óriásira. About: négy zöld SE-gyermek, Update all a jobb Update oszlop alatt; Check update ugyanazon a soron. Elválasztó alatt Health check.
9. Próbáld a használt képernyőméreten és Magyar/English/Deutsch nyelven. Ha bármi kilóg: képernyőkép és kijelölt kategória a 04 - User feedback mappába.

## Elvégzett ellenőrzések és korlát

Lua 5.4 szintaxis; duplikált függvény- és fordításkulcsok, hiányzó szöveghivatkozások; a korábbi globális függvények megmaradása. 21 korábbi regresszió, 16 korábbi Setup-próba, 4 indulási/főciklus-próba, 7 új célzott Setup-próba sikeres. Utóbbiak a tényleges Mute kapcsolást, preset tárolást, szélességet, Marker helyeket, Auto Patch vezérlőket, OSC oszlopokat és About gombsorát ellenőrzik.

Dear ImGui-val a tényleges Lua rajzolók 51 Setup/scroll/adatos nézetét és 9 teljes Home/Manager/Export főciklusnézetét rajzoltuk, három nyelven, 1280×720 tesztképernyőn. A nem görgethető vezérlőknél nem jelzett vízszintes túlfutást. A fontos javított oldalakat képen is ellenőriztük.

Ez szimulált REAPER API-k mellett futott. Natív REAPER-, hangkártya-, MIDI- és OSC-próbát nem helyettesít; a fenti kézi próba még szükséges.
