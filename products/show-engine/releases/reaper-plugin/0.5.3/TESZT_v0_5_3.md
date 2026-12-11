# ShowEngine by Horpi — v0.5.3 tesztverzió

A teljes, önálló Lua-fájl: `ShowEngine_by_Horpi_v0_5_3.lua`.
Alapja a v0.5.2; a korábbi fájlok változatlanok. A 28 kódszekció sorrendje megmaradt.

## Látható változások

- A főablak eredeti szélessége és a meglévő vezérlők megmaradtak. Az ablak az új sorok miatt magasabb.
- Két sor, soronként négy azonos, 97 × 42 méretű mute gomb:
  MIDI TC / SMPTE TC / BOTH / MSC; HD / STEM / CLICK / VISUAL.
- A setup meglévő sávszerepeihez kapcsolódnak; hiányzó vagy kikapcsolt szerep esetén a gomb nem használható.
- A setlist fölött balra zenekar, helyszín, dátum, show-verzió; jobbra előző, aktuális, következő dal. A dalok az aktív setlist sorrendjét követik; lejátszás közben a lejátszópozíciót figyelik.
- Az infósáv és az új gombok a meglévő Customize-palettát/fényerőt használják. Az új feliratok angol, német és magyar szövegbankban vannak. A hosszú infószöveg rövidül, egérrel fölé állva teljesen olvasható.
- Az inaktív dal normál módban nem kattintható; szerkesztési módban továbbra is kezelhető. A meglévő elrejtés kapcsoló megmaradt.
- Az órára kattintva rendszeridő és generátor-timecode között lehet váltani; a választás megmarad.
- Az Active és Version szerkesztési módok eltérő funkciószínt kaptak.

## Create / Edit

- Create: a régióhossz külön mező. Kézi percérték vagy — kiválasztott HD-fájlnál — HD-hossz választható.
- Külön HD, STEM, VISUAL importsor. A BPM/Click sor fájlgombja most CLICK-fájlt választ; a STEM saját sorba került. A TC import és a fájl nélküli generálás megmaradt.
- Edit: név, verziómegjegyzés, külön általános megjegyzés; alul HD / STEM / CLICK / VISUAL importgombok.
- Az Editben kiválasztott fájl csak Apply után kerül be. Az adott dal régióján belüli, adott sávon lévő anyagot lecseréli; más sávokat nem cserél le.
- A régiónál hosszabb importált elem vége a régió végére rövidül, a rövidebb elem megőrzi a hosszát. A forrásfájl nem változik.
- A fájlgomb CLEAR/ELVET állapota a függőben lévő fájlválasztást törli, nem a projektben lévő anyagot.
- Hiányzó fájl/sáv vagy régióhatáron átnyúló, cserével érintett elem esetén hibaüzenetet ad.
- Az új import azonosítása nem az utolsó sávelem alapján történik, ezért egy korábbi dal szerkesztése nem mozdítja el a későbbi elemet.
- A műveletek visszaállítják a szerkesztőkurzort és a sávkijelölést. Hiba esetén lezárják az undo/blokkolt frissítés állapotát; automatikus teljes visszagörgetés nincs.

## Timecode: jelenlegi határ

A kijelző a natív, egy take-et tartalmazó LTC/MTC-generátor forrásbeállításából és a lejátszópozícióból számol, a sáv/elem némítását figyelve. A 24/25/30 fps, nem drop-frame formátum támogatott. Eltérő generátorérték esetén nem mutat találomra időt.

Ez nem a fizikai kimenetre kiküldött jel visszamérése. Importált LTC-hang, 23.976/29.97 fps, drop-frame vagy több take esetén nincs hitelesített kiolvasás; ilyenkor vonalak jelennek meg. A forrás SEND módja és FPS-beállításának módosítása ebben a kiadásban nincs újraimplementálva: a Create/Edit FPS-választójának tényleges generátorra alkalmazása továbbra is külön javítandó. Az órához a generátor valódi FPS-ét olvassa.

Forrásformátum ellenőrzéséhez: [ReaTeam – State Chunk Definitions](https://github.com/ReaTeam/Doc/blob/master/State%20Chunk%20Definitions), API: [REAPER ReaScript dokumentáció](https://www.reaper.fm/sdk/reascript/reascripthelp.html).

## Rövid REAPER-teszt

1. Projektmásolatban állítsd le a régi ShowEngine scriptet, és töltsd be az új Lua-fájlt az Action Listből.
2. Nézd meg a két mute sort, az infósávot, majd válts palettát és nyelvet. Próbálj hosszú dalnevet és helyszínt is.
3. Nyomd meg külön a HD/STEM/CLICK/VISUAL gombokat; a megfelelő sáv némuljon. A TC MIDI/SMPTE/BOTH régi működése is maradjon meg.
4. Állítsd át az aktív setlist sorrendjét, hozz létre egy dalt: a korábbi sorrend maradjon meg. Próbáld az inaktív dal kattintását és elrejtését.
5. Create: próbáld a kézi régióhosszt HD-fájllal is, majd a HD-hossz módot; HD/STEM/CLICK/VISUAL importot és Create + Nextet.
6. Edit: írj két külön megjegyzést, importálj egy fájlt, nyomj kétszer Apply-t, majd nyisd újra. Ne duplázódjon az import, és a következő dal maradjon helyben.
7. Kattints az órára. 25 fps-es generátornál ellenőrizd a kezdőidőt, lejátszást és némítást. Rendszeridő módban a gép óráját kell mutatnia.

## Ellenőrzés és további csomagok

Lua 5.4 fordítás, valamint szimulált REAPER/GUI API-val import-, metaadat-, setlist-, némítás-, órakijelzés- és hibakezelési tesztek futottak. A főablak gombméreteit és a GUI stílusállapotainak lezárását is ellenőriztem. Valódi REAPERben, tényleges hang/MIDI-kimenettel és képernyőn még nincs visszaigazolva.

A Reorder/Delete kódrésze változatlan. A Delete-időrés bezárása, verziómásolás, Note Matrix/Health Check szétválasztása, JSFX/marker telepítés és show manager későbbi csomag.
