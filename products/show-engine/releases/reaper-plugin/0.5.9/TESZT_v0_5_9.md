# ShowEngine 0.5.9 – tesztútmutató

Alap: a változatlan 0.5.8 teljes Lua. Kiadás: 2026-10-01.

## 1. Live és Clean – elsőként

- Live: zárd be a Create/Edit/Setup ablakokat és a setlist szerkesztését, majd kattints a Live ikonra. Mentett Live-preset nélkül is belép; ilyenkor megtartja az aktuális némításokat. Mentett preset esetén azt alkalmazza.
- Kikapcsoláskor álljanak vissza a belépés előtti némítások. Lejátszás közben a Prev/Next alapból továbbra sem léptet; a Setup STOP_MOVE beállításával álljon meg és lépjen.
- Clean: válassz pinelt sávokat a Setupban, Apply. Pinelj kézzel egy oda nem tartozó sávot, majd Clean. A kijelölt szerepsávok maradjanak pinelve, a többi ne. Ne nyisson Setupot. Üres pin-lista esetén minden pint felold.
- A Clean a REAPER „Pin track to top of arrange view” állapotát kezeli. Hivatkozás: [REAPER API – B_TCPPIN](https://www.reaper.fm/sdk/reascript/reascripthelp.html).

## 2. Két Custom mentés

- A korábbi Custom mentés a Custom 1-ben marad. A Custom 2 kezdetben üres.
- Állítsd be a némításokat → Save Custom → válassz 1-et vagy 2-t.
- Mentésre várva az üres hely zölden, a már foglalt sárgán villog. Esc vagy ismételt Save Custom megszakítja a mentést, egyik korábbi mentést sem írja felül.
- Normál kattintás előhívja a kiválasztott mentést. Üres helyre kattintva nem változnak a némítások.
- Nyugalomban üres: szürke, mentett: alapszín, az aktuális némításokkal egyező: aktív szín.
- A két mentés külön maradjon meg újraindítás után is. Setup megnyitása/Apply ne töltse ki az üres helyeket.
- A Setup preset-táblában a pipa most a hallható/bekapcsolt állapotot jelenti. A tárolt régi preset értelmezése változatlan, a kijelzés és kapcsolás lett ehhez igazítva; külön Custom 2 oszlop került mellé.

## 3. Create és Edit

- A felső paraméterrész pontosan két sor: fejlécek, alattuk a vezérlők.
- Region length: lista + érték egy sorban; BPM: érték + basis-lista; signature: számláló / nevező; Timecode: érték + FPS-lista + MIDI kapcsoló, a MIDI felirat a kapcsoló fölött.
- Editben a régióhossz és BPM továbbra is csak olvasható. Ez nem bizonyíték arra, hogy a BPM szerkesztése veszélyes: annak éles REAPER-ellenőrzése még külön feladat. Az FPS Editben szintén csak olvasható maradt.
- Próbálj Create / Create + Next és Edit Apply / Apply + Exit műveletet. A korábban működő import, generálás és mentett alapértékek maradjanak változatlanok.
- Ellenőrizd a hosszabb TC- és FPS-értékek olvashatóságát a saját kijelzőskálázásodon is.

## 4. Create Song Version

- A Click generálás I/O a Click oszlopban, az import alatt legyen. Copy / Import / Generate válassza ki a saját módját, ne működjön egyszerre több mód. Mind kikapcsolva: a click kimarad.
- Az Import, Generate és Custom sorcímkék keretezettek, de nem kattintható gombok. A Copy all továbbra is valódi gomb.
- Alul két külön görgethető lista: Copy markers és Copy MIDI items. Saját főkapcsoló és All / None tartozik mindkettőhöz. Kikapcsolás szürkít, a kijelöléseket megőrzi.
- Markerek: válassz például Light + Sound típusokat. Csak ezek másolódjanak; az export beállítása ezt nem korlátozza. Ha a forrásban típus nélküli régi marker van, külön „Unclassified / Típus nélküli” sor is megjelenik.
- MIDI: csak a Control group alatti sávok jelenjenek meg, a belső almappák sávjai is. Jelölj ki egyet, egy másikat hagyj ki. Csak a kijelölt sáv MIDI itemei kerüljenek az új verzióba; más csoport, audio item és a Control szülősáv saját itemje nem része ennek a másolásnak.
- A létrehozás után az ablak záródjon be. A forrásszám, a régi itemek és markerek maradjanak változatlanok.

## 5. Főnézet és feliratok

- A Header és About meglévő logói felcserélve; nincs újragenerált kép.
- Timecode sorrend: LTC (SMPTE), MIDI, BOTH; a jelölések szögletes zárójelben. Az egyedi módok és BOTH némítási logikája maradjon helyes.
- Control Group, Official Song, Live Recording; Create Song Version; Prev/Next Song és Prev/Next Marker külön feliratok.
- A többsoros gombfeliratok soronként középre igazítottak. A főablak eredeti szélessége megmaradt.
- A marker-választón a Marker Type felirat alatt látszik a választott típus.
- Setlist-szerkesztéskor első sor: sorszám + dalnév; második: verziószám + verziónév. A verzióváltás előnézete is ezt kövesse.

## Ellenőrzés és fennmaradó tételek

Átment: Lua-szintaxis; a 28 kódszekció megőrzése; duplikált függvény- és fordításkulcsok ellenőrzése; a korábbi és új, szimulált REAPER API-val végzett működési tesztek. A tényleges Lua felületrajzoló függvények Dear ImGui alatt három nyelven lefutottak; a Create/Edit/Version és főnézet képei ellenőrizve.

Ez nem éles REAPER-próba. A teszt nem igazolja a natív hangkimenetet, az aktuális projekt routingját vagy a saját kijelzőskálázás minden hatását.

Ebben a körben nem készült el: a rövid kék óravillanás javítása, az új Health Check, a teljes új Setup, Band Manager és Export nézet. A régi két alsó nézet az utóbbiak cseréjéig megmarad. Az újonnan elkészült Health Check-jegyzet és két GUI-terv a következő egyeztetés anyaga.

Visszajelzés: képek a `02 - USER Screenshots`, jegyzet a `03 - USER Notes` mappába. Elsőként Live/Clean, majd Custom és verziómásolás eredménye legyen meg.
