# ShowEngine 0.8.1.5 – célzott REAPER-próba

A 02 - Code/ShowEngine_by_Horpi_v0_8_1_5.lua fájlt töltsd be. A régi kód maradjon meg; projektadat-ellenőrzéshez az RPP-t is mentsd.

1. Induljon el, majd Home / Manager / Export / Setup. A verzió 0.8.1.5 legyen.
2. Válts végig minden Setup kategórián. A teljes Setup alap GUI-szélességű, csak Preferences dupla; az oldalak magassága egyezzen. Save/Apply/Cancel elérhető maradjon. A rövid oldalak alján a nagyobb üres hely most szándékos. Kis képernyőn a hosszú oldal görgethető.
3. Track: Used, Live, Custom 1/2, Pin, Audio/MIDI, Master egyforma gombszélesség. Mute váltás mindkét irányban; a Song/Live kizárás maradjon. Cancel eldobja, Apply megőrzi a draftot.
4. Marker: teljes fejléc, Global add, alapnév-kapcsoló megmarad. A kapcsolók egységesek.
5. Control: egy fejléc. Mapper és szűk Channel/Note/Number; Output/Object/Key azonos szélesség. Görgess jobbra: Fix alatt Fix all; hosszú listánál is kint maradjon a függőleges listán kívül. Auto Patch két sor, az Apply is elérhető. Ezek még szürke előkészítések.
6. Playback: Region end / Prev / Next playback / Auto clock. Nincs Song change while playing. A listákból és tooltipből egyértelmű legyen Stop playback / Keep playback, Single click / Double click / Hold button. Live alatt Safety. Standard és egyes Live mezők még előkészítések.
7. Setup Export: 6 output és 6 input mappa, soronként egy típus, egységes Browse. Hosszú útvonal mezőként szerkeszthető; teljes útvonal tooltipben. Browse + Apply és Browse + Cancel ellenőrzés.
8. MA3: egységes kapcsolók; MIDI output kompakt. Külön OSC control és Variables; Name/BPM/Duration, Active és Variable name. 1920×1080-on a teljes oldal, az Export setup gombbal együtt elférjen; kisebb képernyőn görgess az aljára. Valódi OSC-küldést ez a verzió még nem végez.
9. Customization: közös label/control táblázat, kompakt listák és egységes kapcsolók. About: MIDI note force egy sorban, zöld gyermekverziók, korábbi Check/Update all helye megmarad.

## Elvégzett ellenőrzések

Lua 5.4 szintaxis, egyedi függvény-/fordításkulcsok, hiányzó szöveghivatkozások; minden korábbi globális függvény megmaradt. 21 korábbi regresszió, 16 Setup-próba, 4 indulási/főciklus-próba és 7 új célzott ellenőrzés sikeres. A caption-próba ellenőrzi, hogy az érthető listaszöveg mögött a tárolt kulcs változatlan marad.

A tényleges Lua rajzolók Dear ImGui képei három nyelven, 1280×720 és 1920×1080 tesztképernyőn; jobbra/alul görgetett nézetek, 80 Control-sáv és teljes Home/Manager/Export/Setup főciklus is ellenőrizve. A végső hosszú Control-listánál a Fix all és Auto Patch Apply elhelyezését képen is ellenőriztük.

Az ellenőrzés szimulált REAPER API-val futott. Natív REAPER-, hang/MIDI/OSC próba nem történt. A GUI elfogadása a saját képernyődön történő próba után lehetséges; marad a 0.8.1.x számozás.
