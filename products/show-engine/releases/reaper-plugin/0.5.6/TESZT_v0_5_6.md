# ShowEngine 0.5.6 – tesztútmutató

Ez az 0.5.5 folytatása. Egyetlen Lua fájl, a jóváhagyott képek be vannak építve; külön assetmappa nem kell. A korábbi kódok megmaradtak.

## Indítás

Az 0.5.5 példányt zárd be, majd az új `ShowEngine_by_Horpi_v0_5_6.lua` fájlt indítsd. A változtatásokat először a showprojekt másolatában próbáld ki. A natív BPM-alap mentéséhez a REAPER `GetSetTempoTimeSigMarkerBasis` funkciója szükséges; ha ez hiányzik, induláskor jelzi.

## 1. Fejléc, ikonok, Live és Clean

- A fejlécben az A2 szerepel, nagyobb méretben, eltávolított sötét háttérrel. A névjegyben B3 maradt.
- LIVE: a kiválasztott L5; import: I5; GO/STOP: G5. Ezek az eredeti jóváhagyott képek kivágatai.
- A Live be- és kikapcsolását többször próbáld meg. A kikapcsolás állítsa vissza a korábbi mute állapotokat. A fejléc más gombja ne aktiválódjon helyette.
- A Setupban előbb ments Live mute és Clean pin beállítást. A Clean beállításainál csak a szerepkörökhöz rendelt mute-sávok szerepelnek, nem a teljes projekt. Maga a Clean a mentett pin elrendezést állítja vissza, tehát a listán kívüli sávokat leveszi a pinről.
- A Setup tartalma görgethető; a lapválasztó és mentőgombok alul elérhetők maradnak.
- Health és Clean most még folyamatosan látható a teszteléshez. A későbbi feltételes megjelenítés feljegyezve, de nincs bekapcsolva.

## 2. BPM, ütem, alap és alapértékek

- Create és Edit: a BPM, az ütemmutató és a BPM-alap külön feliratot, közvetlen bevitelt és listát kapott. A lista melletti mezőbe írj, külön beviteli ablak nem nyílik.
- Próbáld ki: **49.1 BPM / 1/8 alap / 7/8 ütem**. A REAPER tempómarkerében is ezeket ellenőrizd, majd nyisd újra Editben.
- Próbálj pontozott alapot is: `1/4*`. Az alap a REAPER külön natív mezőjébe kerül. A támogatott értékek: `1/8`, `1/8*`, `1/4`, `1/4*`, `1/2`, `1/2*`. A `*` a pontozást jelenti.
- Editben az aktuális régió hossza csak olvasható. BPM-módosítás után ellenőrizd, hogy a következő dalok helye, tempója és az audioelemek hossza megmaradt.
- Ments például 3 percet és 91 BPM-et a Save Defaulttal. Ezután ideiglenesen adj meg más BPM-et és importálj HD-t. A Create + Next után ismét a mentett **3 perc / 91 BPM** jelenjen meg, üres importokkal. Importált hossz nem válik mentett alapértékké.

## 3. Import és timecode

- Hibás típusú vagy nem olvasható fájl: az adott importikon piros, külön hibaablak nélkül. Jó fájl újbóli kiválasztása törli a hibajelzést. Jobb kattintás törli az adott kiválasztást.
- Audiooszlopba REAPER által olvasható hang; VISUAL-ba videó vagy kép. Kép nem ad régióhosszt, a régiót tölti ki. A leghosszabb importált hang/videó adja az automatikus hosszt.
- Kikapcsolt TC mellett a TC importikon jelezzen hibát. Bekapcsolás után lehessen importálni.
- Generálj SMPTE-t és MIDI TC-t **04:37:00:00, 25 FPS** beállítással. A forrástulajdonságokban ellenőrizd a kezdést, az FPS-t és külön a kimenetet: SMPTE-sávon LTC, MIDI-sávon MTC.
- A 29.97 DF beállítás tárolása javítva: a REAPER saját 30 + drop-frame jelölését használja, így nem alkalmazódik kétszer a lassítás. DF-próbához például **04:30:00:00** vagy **04:37:00:02** használható. DF-ben a nem tizedik percek eleji `:00` és `:01` képkockacím nem létezik, ezért ilyen bemenetet nem normalizál át észrevétlenül.
- Az óra SMPTE-generátorral, kikapcsolt MIDI mellett is működjön. Álló lejátszásnál passzív, lejátszásnál aktív.
- Importált SMPTE esetén kézzel kell megadni a valódi kezdést és FPS-t; a program nem dekódolja az importált hangot. A mellé generált MIDI ezekből az értékekből indul.

## 4. Új verzió

- Saját **CREATE VERSION** ablakcím, név/verziómegjegyzés/általános megjegyzés.
- SONG, LIVE, HD, STEM, VISUAL: Copy kapcsoló, importikon. Copy kikapcsolva és import nélkül: kihagyás. Új import kikapcsolja a Copyt; Copy visszakapcsolása törli az új importot.
- SMPTE, MIDI TC, CLICK, BPM: külön Copy és Custom kapcsoló. SMPTE és CLICK mellé import is van. Custom esetén a timecode/click új generátort kap; a BPM külön beírható. Markerek és MIDI Control: csak Copy I/O. OTHER nincs.
- Régióhossz: Copy = eredeti hossz; Import = leghosszabb új hang/videó; Custom = kézi hossz. Időtartammal rendelkező új import automatikusan Import módra vált. Kép ezt nem teszi meg.
- Próbálj teljes másolatot, egy kihagyott sávot, új HD-importot és rövidebb Custom hosszt. Az eredeti dal maradjon változatlan. Rövidebb verziónál csak az új példány vágódik; a végén túli markerek nem kerülnek át. Hosszabb verzió nem nyújtja meg a másolt felvételeket.
- A MIDI Control másolása a hozzá tartozó gyereksávokat is érinti; idegen sávot nem másol.
- Nem keletkezik külön setlistgomb: az Edit Setlist / Version alatt választható az új verzió. Utána a Create Song következő szabad helyre dolgozzon.

## 5. Setlist és nyelvek

- Reordernél csak 2–3 dalt jelölj ki: a teljes előnézet sorrendje és a számozás legyen egyértelmű, ismétlődő sorszám nélkül. A többi dal megmarad.
- Passzív dal aktiválásakor az aktív csoport végére kerüljön.
- Másik szerkesztési módra váltva a függő módosítást tartalmazó mód gombja őrizze meg a színét. Az éppen kiválasztott módot egy pont is jelöli.
- Save után a sorrend maradjon meg; Escape dobja el a tervezett módosításokat. Reorder továbbra sem mozgatja a projekt régióit.
- A Create/Edit/Version új feliratait nézd meg a használt nyelveken; a hibás `BPM / Click` felülírás megszűnt. A nyelvi szövegek általános stilisztikai javítása továbbra is külön feladat.

## Mi lett ellenőrizve, és mi maradt külön körre?

A Lua szintaxis, a 28 szekció, az ismétlődő szövegkulcsok és függvénynevek ellenőrizve. Automatizált, REAPER API-t szimuláló próbák lefedik többek között az alapértékek visszaállítását, a natív BPM-alap átadását, a timecode-forrás beállításait, az importhibákat, a verziómásolást, a setlist-tervezetet és a Live visszaállítást. Ez **nem helyettesíti a valódi REAPER-felület és audio/MIDI kimenet kipróbálását**; ilyen végponttól végpontig tartó teszt itt nem készült.

Ebben a kiadásban nincs health check átalakítás, BPM-felismerés audióból, új grafikai redesign vagy telepítő. A visszajelzéseket az `02 - USER Screenshots` és `03 - USER Notes` mappákba várja a szokásos struktúra.
