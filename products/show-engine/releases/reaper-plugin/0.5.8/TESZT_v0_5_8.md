# ShowEngine 0.5.8 – első kör, tesztútmutató

Alap: a felhasználó által stabilnak jelölt 0.5.7 másolata. Az eredeti változatlan maradt. Nem teljes újraírás, nem az új Setup/Manager/Export kiadása.

## Mi változott?

- Create/Edit: négyoszlopos adatrész, kisebb (520 px) ablak. Régióhossz, BPM + basis, két külön ütemmező, Timecode + FPS/MIDI.
- BPM: csak bevitel; basis: csak lista; ütem: külön számláló/nevező. Editben a BPM és most az FPS is csak olvasható. A működő basis/ütem szerkesztés maradt.
- Import: SONG / LIVE / HD / STEM / Timecode / CLICK / VISUAL. Kikapcsolt vagy hiányzó szerepsáv vezérlője letiltva, állapotszín megmarad.
- Version: kisebb (600 px) ablak. Felső médiatábla, alsó hatos táblázat: régióhossz / SMPTE / MIDI TC / BPM / BPM basis / ütem.
- A két Copy all gomb valóban csoportosan kapcsol. A Markers és MIDI Control külön van, ezeket nem kapcsolja egyik csoportgomb sem.
- A click generálása külön, kifejezett választás. Az ablak puszta kirajzolása nem változtatja meg a választást.
- A BPM, basis és ütem egymástól függetlenül másolható vagy felülírható a verzióban. Másolt BPM esetén a forrás tempóváltásai megmaradnak.
- Import után a verzió hossza automatikusan a leghosszabb audio/video alapján töltődik ki, majd átírható. Állókép nem ad hosszt; nincs külön „Import length” gomb. Automatikus hossz esetén a média másodperctörtje is megmarad.
- A Live fejlécgomb négyzetes, a belső ikon megtartja képarányát. A meglévő A2 fejlécikon helye kicsit szélesebb; a képfájl változatlan, nem készült új logó.
- A megváltoztatott dalverzió setlistgombja külön lila színt kap.
- A belső alkalmazásverzió ugyanabból az értékből származik, mint a kiadás száma.

## Takarítás és előkészítés

A 28 szekció megmaradt. Eltávolítottuk a nem hívott régi timeline-mozgató/törlő segédeket, duplikált mute-kezelőket, nem használt média- és sáv-alias táblákat, a BPM-detect és régi export dummy függvényeket, a megszüntetett auto-create/rename/import-lock/auto-route beállításokat és fogyasztóikat. A sávok és a média tényleges törlési/reorder működése továbbra is a 0.5.7 működő útvonalát használja.

A még elérhető régi nézetek/Setup-részek nem lettek idő előtt kivágva: az új rendszer megfelelő körében kerülnek át vagy szűnnek meg. A rendelkezésre állás ellenőrzése közös a három dalablakban. Nem kerültek új, nem működő jövőbeli GUI-k a kiadásba.

## Mit ellenőriztem?

- Lua 5.4 szintaxis, 28 szekció, ismételt globális függvények és szövegkulcsok hiánya.
- Szimulált REAPER API-val: mentés/visszatöltés, korábbi BPM/basis értékek, timecode-konverziók és generátorbeállítások, Live navigáció, részleges reorder, aktív/passzív kezelés, importhibák, verziómásolás és bezárás.
- Új tesztek: Copy all csoportok elkülönülése; külön BPM/basis/ütem másolás; Copy-ra visszaváltás; click állapotának változatlansága kirajzoláskor; kikapcsolt sáv médiájának megőrzése; két ütemmező; négyzetes Live gomb.
- A tényleges Lua felületfüggvények 24 nézet/nyelv kombinációban futottak külön Dear ImGui környezetben. Ablakszélen túlnyúló vezérlőt nem találtam; a Create/Edit/Version képeket vizuálisan is átnéztem.

**Ez nem natív REAPER-teszt.** A tényleges Windows DPI, ReaImGui megjelenítés, audio/MIDI és projektmódosítás ellenőrzése még szükséges. A másoló/generáló műveleteket először egy mentett tesztprojekt-másolaton próbáld.

## 1. Create / Edit

1. Nyisd meg mindkettőt. Nézd meg a táblázat fejléceit, a mezők méretét, az importoszlopokat és a magyar/angol megjelenést.
2. Create: 49.1 BPM, 1/8 basis, 7/8 ütem. A REAPER tempómarkerében a BPM és basis együtt egyezzen.
3. Importálj eltérő hosszú hangokat és egy állóképet. A leghosszabb hang/video adja a hosszt; a kép ne nyújtsa meg.
4. Save Default után Create + Next: a mentett alapértékek jöjjenek vissza, ne az előző importált hossz vagy mentés nélküli BPM.
5. Editben a régióhossz/BPM/FPS csak olvasható. Név, megjegyzések és import cseréje működjön. A korábbi Apply és Apply + Exit viselkedés maradt.
6. Kapcsold ki a CLICK szerepet a Setupban: a click mezői legyenek tiltottak, a BPM továbbra is használható. Próbáld ki hiányzó/rosszul elnevezett sávval is. Meglévő média ne törlődjön emiatt.

## 2. Version

1. Teljes másolás: az eredeti változatlan, az új a következő szabad dalhelyre kerül, és siker után az ablak bezárul.
2. Felső Copy all kétszer: a rendelkezésre álló hat médiatípus ki/be kapcsol; az alsó táblázat, Markers és MIDI Control nem változik.
3. Alsó Copy all kétszer: a hat alsó oszlop változik, Markers és MIDI Control nem.
4. Próbáld ki külön a click Copy / Import / Generate / kihagyás állapotát. Ablaknyitás vagy várakozás ne kapcsoljon át semmit.
5. Importálj új hangot: automatikus hossz, majd kézi hossz. Állókép-import ne legyen hosszforrás.
6. Másolt BPM + egyéni basis/ütem, majd egyéni BPM + másolt basis/ütem. Több tempómarkerrel rendelkező dalnál is nézd meg az eredményt és az eredeti változatlanságát.
7. SMPTE generáláskor FPS akkor is választható legyen, ha MIDI TC-sáv nincs. Importált SMPTE kezdőértékét/FPS-ét továbbra is kézzel kell megadni; nincs audio-TC dekódolás.
8. Markers típusszűrése működjön; MIDI Control külön másolható. A Control type szerinti szűrés a következő, Control roles körtől lesz elérhető.

## 3. Fő nézet / visszaellenőrzés

- Live négyzetes fejlécgomb, benne az eredeti arányú ikon.
- Edit Setlist / Version: másik verzió választására lila állapot, visszaváltásra megszűnik a módosításjelzés.
- Mute gombok, Live/Clean mentett beállítások, Prev/Next, részleges reorder: a 0.5.7 bevált működése maradjon meg.

## Következő körök – egyeztetett irány

2. Új Setup, routing, Marker/Control roles, hotkeyek, Live-szabályok, beépített segédek. A Live/Custom pipa ekkor lesz „beadva/nem némítva”; a 0.5.8 régi Setup-pipája még a korábbi mute jelentésű.
3. Három fő nézet: Fő nézet / Band Manager / Export. Setlistkezelés és általános exportok.
4. MA3 Remote és Timecode export, Health Check, startup/timebase szabályok, backup, teljes szöveg/szín audit.
5. Modern grafika a stabil működésre építve.

MA3: sima Note, fader nélkül. Object lista: SEQ / macro / plugin / group / world; Number bevitel; Key lista: flash / go+ / go- / kill / learn / on / off / temp / toggle / top. Goto/Load cue-mező csak igazolt exporttal. Két exportgomb: GMA3 Timecode és GMA3 Remote. Show/Hide grandMA3 setups minden MA3-os vezérlőt elrejt, adatait megőrzi. A Timecode poolszáma nem kötelező. Ezek ebben a kiadásban még nincsenek megvalósítva.

Visszajelzés: `02 - USER Screenshots` és `03 - USER Notes`. Röviden: lépések → elvárt → tényleges eredmény.
