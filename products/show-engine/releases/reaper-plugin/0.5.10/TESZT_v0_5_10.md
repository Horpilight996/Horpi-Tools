# ShowEngine 0.5.10 – tesztútmutató

A 0.5.9 folytatása, a régi fájl változatlan. A teszteket mentett projektmásolatban végezd; az előző ShowEngine-példányt zárd be.

## Elsőként

1. **Create Version:** nyisd meg, görgess a marker- és Control-listán, jelölj több elemet, készíts verziót. Nem szabad EndChild hibával leállnia. A forrásdal maradjon meg, siker után az ablak záródjon be.
2. **Live:** Setup / Alap alatt külön hozzáférés állítható a setlisthez, Go/Stophoz, navigációhoz, mute-hoz, Customhoz, Cleanhez és az órához. Tiltva / engedélyezve / dupla kattintás / hosszú nyomás. Alapérték: setlist dupla kattintás, a többi tiltva. A Live kikapcsolása mindig elérhető. Hosszú nyomás kb. 0,7 másodperc, nyomva tartva egyszer hajt végre.
3. **Live lépés:** Stop / lejátszás megtartása. Ellenőrizd a dalválasztást és a Prev/Next gombot is. A Live mute-beállításait külön a meglévő táblázatban állítsd be; kilépéskor álljanak vissza az előző némítások.
4. **Clean és Custom:** a korábbi mentett beállítások működjenek tovább; üres Custom mentés zölden, felülírás sárgán villogjon, Esc megszakítja a mentési kiválasztást.

## Óra és markerek

- TC jelen van, lejátszás áll: piros. Ha mindkét TC-kimenet némított, mellette mute-jel.
- Lejátszás alatt mindkét TC némított: zöld/sárga váltás és mute-jel. Egy kimenet visszakapcsolásakor ez megszűnik.
- Az óra jelenlegi felismerése a támogatott TC-generátorra épül; audio LTC dekódolás nem került bele.
- Marker módban mindkét irányban körbelépés, régiókezdetet is beleértve; kiválasztott marker-típus szűrése maradjon meg.
- Az aktuális dal kijelzése a kijelölt dal színét használja; rövidített LTC és Custom 1/2 feliratok.

## Setlist Manager

- A régi Note Matrix / Markers főnézetek helyett Songs / Setlist Manager / Export fülek.
- Állíts össze sorrendet, aktív/passzív dalokat és dalverziókat. Töltsd ki a nevet, infót, helyszínt, dátumot és verziót; Save New.
- Készíts egy másik összeállítást, mentsd más néven. A csempe kijelölése önmagában nem tölti be: ehhez Load kell. A zöld keret a betöltött összeállítást jelöli.
- Load állítsa vissza a sorrendet, aktív/passzív állapotokat, dalverziókat és show-adatokat; régiók és itemek nem mozdulnak el.
- A mentés után létrehozott új dalok régi setlist betöltésekor passzívan kerülnek a végére. Hiányzó dal/verzió esetén a betöltés álljon meg változtatás nélkül.
- Update a kiválasztott mentést frissíti, Save New újat készít. Save New nem jelent automatikus Loadot.
- Lejátszás, Live mód és megnyitott szerkesztő közben mentés/betöltés tiltott. Projektmentés és újranyitás után is ellenőrizd a listát.

## Logó és Export

- PNG / JPG / JPEG import, legfeljebb 10 MB. Előbb mentsd el az RPP-t.
- Az import valódi: másolatot készít az RPP mellett a `ShowEngine Assets` mappába, és relatív hivatkozást ment. Az eredeti képet nem módosítja.
- Ellenőrizd az előnézetet, újranyitást, logó I/O-t, a négy sarok és a hat infópozíció mentését.
- Remove Logo a hivatkozást távolítja el; a képfájlt nem törli.
- A közös export-setlist kiválasztható. **A teljes fájlexport és a végleges exporttáblázat még nincs kész.** A pozíciók egyelőre beállítások, nem elkészült dokumentumot rendeznek át.
- A MA3 előkészítés régiónként vizsgálja, mely Control-sávon van átfedő item; az üres sávot kihagyja. Tényleges MA3-export/import teszt még nem végezhető ezzel a kiadással.

## Health Check – előkészített, részben működő ellenőrzések

- Summary / Tracks / Control / Updates fülek, görgethető listák és újraellenőrzés.
- Kapcsolj be egy nem létező role-sávot: legyen hiba. Duplikált név, master send eltérés, hibás timebase is legyen jelezve.
- Control: hiányzó/régi/kikapcsolt mapper, érvénytelen fix csatorna, valamint azonos csatorna ÉS note ütközése jelezve. Csak azonos note más csatornán nem ütközés.
- Dal- és setlistszám, betöltött setlist, telepített komponensverziók megjelennek. Ismeretlen ellenőrzés ne jelentsen hamis OK-t.
- A teljes hardver/MIDI routing ellenőrzés, online frissítéskeresés és automatikus javítás még nincs kész. Az ismeretlen frissítési állapot nem riasztja a fejlécet.
- A projekt timebase eltérését jelzi; annak automatikus javítását ez a kör nem ígéri. A Health Check önmagában nem módosítja a projektet.

## Ellenőrzés a kiadás előtt

Lua szintaxis, a 28 kódszekció, duplikált függvények/szövegkulcsok, korábbi működési tesztek és az új logikai esetek ellenőrizve szimulált REAPER API-val. A felületek három nyelven helyi ImGui-környezetben renderelve. Ez nem helyettesíti a natív REAPER-, hang- és MIDI-tesztet. Edit BPM továbbra is csak olvasható; biztonságos élő átírását ez a kör nem vezette be.

A screenshotokat a `02 - USER Screenshots`, visszajelzést a `03 - USER Notes` mappába tedd.
