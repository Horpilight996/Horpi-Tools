# ShowEngine 0.5.7 – tesztútmutató

Ez a 0.5.6 javított tesztverziója, a 0.5.6_TEST jegyzetei és az utána egyeztetett döntések alapján. A régi kódok megmaradtak. A teljes program és a korábban jóváhagyott ikonok egyetlen Lua fájlban vannak.

## Mi lett ellenőrizve nálam?

- Lua szintaxis; a 28 kódszekció megmaradt, nincs ismételt globális függvény vagy szövegkulcs.
- Szimulált REAPER-hívásokkal: mentés/visszatöltés, Create alapértékek, BPM és basis oda-vissza kezelése, Live navigáció, verzióablak bezárása, markerszűrés, importállapotok, setlist módosításjelzés; a korábbi timecode- és részleges reorder-ellenőrzések is lefutottak.
- A tényleges Lua felületfüggvények külön Dear ImGui környezetben lefutottak: Create, Edit, Version és mind az öt Setup oldal, angolul, németül és magyarul. A mezők és gombok vízszintesen elfértek. Ez nem a REAPER-ben futó ReaImGui vagy a Windows DPI-beállításaid teljes tesztje; az ikonok megjelenítését ott külön kell ellenőrizni.

**Nem sikerült végigfuttatni az elkülönített natív REAPER-próbát.** Nem állítom, hogy az audio/MIDI-kimenet, a REAPER saját BPM-kijelzése vagy minden éles projektbeli művelet ellenőrzött. A mentés/Live/Clean korábban jelentett közös hibáját natív REAPER-ben nem sikerült reprodukálnom; a mentést visszaolvasásos ellenőrzéssel egészítettem ki, a Capture felülírásokat eltávolítottam, és a beállítások útját szimulációban ellenőriztem. Ezekkel kezdd a próbát.

## 1. Setup → Save → újranyitás → Live / Clean

1. A 0.5.7-et töltsd be; a korábbi ShowEngine-példányt zárd be, hogy ne két verzió kezelje egyszerre a projektet.
2. Setup / Basic: állíts be egy könnyen felismerhető Live és Custom némításkombinációt. A pipa továbbra is **némítást** jelent. SONG és LIVE nem szólhat egyszerre.
3. A Clean listában jelölj ki 1–2 szerepsávot. A listák továbbra is a ShowEngine szerepsávjaira épülnek.
4. Save, majd Setup újranyitás: minden kiválasztás maradjon meg. Apply után is ellenőrizd. A Capture gombok már nincsenek ott.
5. Kapcsold be a Live-ot: a mentett némítások lépjenek életbe. Kikapcsoláskor az előtte fennálló némítások térjenek vissza.
6. Pinelj egy további, a Clean listában ki nem jelölt sávot. Clean: a mentett pinelrendezés álljon vissza, ne a Setup nyíljon meg.
7. A REAPER-projekt mentése és újranyitása után is ellenőrizd a beállításokat. A Setup értékei projektfüggők; másik projektnek külön beállításai lehetnek.

Ha itt hiba van, a pontos sorrend fontos: melyik értéket állítottad, Save vagy Apply volt-e, azonnal vagy csak újranyitás után veszett-e el. Ha mentési hibaüzenet jelenik meg, annak szövegét is küldd el.

## 2. Create – BPM, basis és mentett alapértékek

Az egyeztetett kompakt sor:

**REGIO LENGTH → hosszlista → hosszbevitel → BPM → BPM-lista → BPM-bevitel → basis → ütemmutató.**

Nincs külön BPM-pipa. A click kapcsolója az import/generálás részben maradt. A név a sor végéig ér; alatta a külön Timecode sor: kezdőérték, FPS, MIDI és a kapcsolója.

1. Próbáld ki a korábban hibás értékeket: **15, 49.1, 60, 90, 120, 240**. Először 1/4 alappal, utána például 1/8 és 1/2* alappal.
2. A REAPER tempómarkerében **a beírt szám és a kiválasztott basis együtt** egyezzen. Az Edit visszaolvasása is ugyanazt mutassa. A REAPER belső negyed-alapú tempója és a választott ritmikai egységben megadott BPM külön érték; a kód ezeket a határfelületen kezeli, a bevitelt nem írja át.
3. Állíts be például 90 BPM-et, 3:17 egyéni hosszt, 7/8 ütemet, 30 FPS-t és kikapcsolt MIDI-t. Save Default, ablak bezárása, újranyitás: ezeket kapd vissza.
4. Ezután ments nélküli más BPM és importált HD-hossz következzen. Create + Next után a **mentett alapértékek** térjenek vissza, ne az előző import hosszát és nem mentett BPM-ét örökölje.
5. A hosszba a leghosszabb importált audio/video számítson; állókép ne adjon hosszt. Import nélkül maradjon használható a saját hossz.
6. A Setupban megadott első timecode és dalonkénti lépés alapján töltődjön ki a következő kezdőérték.

## 3. Live + Prev / Next

- Live + lejátszás alatt az alapbeállítás: **ne történjen semmi**.
- Setup / Basic → Live: Prev / Next lejátszáskor → másik lehetőség: **Stop + előző / következő dal**.
- Ezzel előbb álljon le a lejátszás, majd az előző/következő aktív setlistdal elejére álljon. Ne induljon el automatikusan.
- Live végén továbbra is következő dal + Stop; az utolsó végén csak Stop.

Ez a most egyeztetett szabály a két Prev/Next gombra vonatkozik. A setlist dalgombjainak lejátszás alatti viselkedésére nem terjesztettem ki külön döntés nélkül.

## 4. Edit

- A BPM csak kijelzés: nem szerkeszthető, az Apply is a dalból visszaolvasott értéket használja.
- A basis, ütemmutató, timecode/FPS/MIDI, név és megjegyzések továbbra is szerkeszthetők. A régióhossz a korábbi külön egyeztetés szerint egyelőre csak kijelzés maradt.
- **Apply** ment, de nem lép másik dalra. **Apply + Exit** ment és bezár.
- A külön Prev Song / Next Song gombok megmaradtak.
- Ellenőrizd, hogy a basis/ütem módosítása nem mozdítja el a következő dalok médiáját, régióit és tempómarkereit.

## 5. Új verzió

Felső tábla: **SONG / LIVE / HD / STEM / VISUAL / CLICK**, Copy original és Import new sorral, felesleges Custom sor nélkül. A bal felső üres cella rejtett.

Alsó tábla: **Region length / SMPTE / MIDI TC / BPM / üres elválasztó oszlop / Markers + MIDI Control**. Az oszlopok a felső táblával azonos szélességűek.

- Hossz: eredeti másolása, saját percérték vagy az import hossza.
- SMPTE/MIDI: saját Copy és Generate választás. A SMPTE alatt kezdőérték, a MIDI alatt FPS-lista; SMPTE-hez import is van.
- BPM: Copy, saját szám, basis és ütemmutató.
- Markers: Copy és típusszűrő; All minden típust másol. MIDI Control külön Copy.
- A click eredeti példánya másolható vagy új fájl importálható; ezek nélkül új click generálódik, ezért ehhez megfelelő click-sáv szükséges.
- Próbáld ki külön a teljes másolást, egy új importot és egy saját hosszú verziót. Az eredeti dal maradjon változatlan; az új a következő szabad helyre kerüljön.
- **Siker után az ablak bezárul.** Nem nyílik meg az eredeti Edit. Sikertelen ellenőrzéskor maradjon nyitva.
- Az új változat az eredeti dal verzióválasztójából legyen elérhető, ne külön alapdal-gombként.

## 6. Importállapotok

A jelzés közvetlenül az importgombon van; a tooltip röviden megnevezi az okot.

- **Zöld:** a kiválasztott fájl importálható.
- **Szürke:** nincs fájl kiválasztva.
- **Piros:** hiányzó vagy üres média.
- **Magenta:** nem megfelelő / nem támogatott médiatípus az adott szerephez.
- **Sárga:** az adott generálás/import ki van kapcsolva.
- **Narancs:** a szerepsáv hiányzik vagy ki van kapcsolva.

Jobb kattintással törölhető a kiválasztott import és a hibajelzés. Hibás új választás után a régi jó fájl nem alkalmazódhat észrevétlenül: javítsd a választást vagy töröld a jelzést. Kikapcsolt SMPTE-re importálás ne nyisson külön hibaablakot. Importált TC mellé a generált MIDI időzítését továbbra is a megadott kezdőérték/FPS határozza meg, az audio tartalmából nem olvassuk ki.

## 7. Elrendezés és setlist

- Főablak: változatlan alapszélesség. A2 logó fejlécmagasságon belül; Live a gombstílusba illesztve; GO/STOP mögött nincs szürke gombkitöltés.
- Setup: tartalomhoz igazodó, képernyőmagassággal korlátozott oldalak. Az Advanced választói legyenek teljesen elérhetők. Hosszú oldalon görgetni lehet.
- A setlist rácsa Edit Setlistbe lépéskor ne menjen össze.
- Ugyanazt a verziót újra kiválasztva ne jelenjen meg módosításjelzés. Másik verzió választása, majd visszaváltás az eredetire szintén ne számítson változásnak.
- A részleges reorder továbbra is csak a setlistet rendezze át. A régiók helye ettől ne változzon.

## Most nincs újratervezve

Health Check, Note Matrix, About és a teljes későbbi Setup-design. A Clean/Health későbbi feltételes láthatósága sem lett bekapcsolva: a teszteléshez mindkettő látszik.

## Visszajelzés helye

- Képek: `0.5.7_TEST/02 - USER Screenshots`
- Jegyzet: `0.5.7_TEST/03 - USER Notes`

Hibánként: műveletsorrend → elvárt eredmény → tényleges eredmény. A BPM-hibához a beírt BPM + basis + ütemmutató, valamint a REAPER tempómarkerének képe együtt a leghasznosabb.
