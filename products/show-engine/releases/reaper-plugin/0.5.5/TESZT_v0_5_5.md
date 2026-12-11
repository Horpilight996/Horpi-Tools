# ShowEngine 0.5.5 – tesztútmutató

A 0.5.4 közvetlen folytatása. A teljes korábbi fájl megmarad. Ez tesztelésre átadott kiadás; valódi REAPER-es, hang- és MIDI-kimenetes ellenőrzés még szükséges.

## Indítás

Csak a ShowEngine_by_Horpi_v0_5_5.lua fájlt kell másolni: a képek bele vannak csomagolva, nincs külön assets mappa vagy ZIP. REAPER-ben az új Lua fájlt töltsd be, a régi futó ShowEngine példányt előtte zárd be. A projekt másolatán tesztelj, különösen a Create/Edit/Delete műveleteket.

A1 a későbbi telepítőhöz van fenntartva; telepítő ebben a csomagban nincs. A fejléc B2-t, a logóra kattintva nyíló névjegy B3-at használja. A címsor a mentett T10 minta. Az eredeti képlapok változatlan másolatai a Lua adatdefiníciós szekciójába vannak ágyazva; a felület csak a megfelelő részletüket jeleníti meg. Emiatt a Lua fájl nagyobb, de önállóan hordozható. Az import, GO/STOP és LIVE ikonok a választott motívumok kódban rajzolt, témázható változatai.

## 1. Gombok és elrendezés

- LIVE, LIVE mute, CUSTOM mute, marker CUSTOM és a kétféle PREV/NEXT fölé húzva az egeret ne legyen azonosítóütközési üzenet. Kattintás csak a választott funkciót érintse.
- Fejléc: ikonok azonos méretűek, jobb oldalra igazítva. Az információs sáv egy sor, / elválasztással. A CURRENT doboz normál kék; a három dalnév nem nyit felugró névablakot.
- A setlist legfeljebb 11 sort mutat, kisebb képernyőn kevesebbet, hogy a kezelők elférjenek. A görgetősáv ne takarja a negyedik oszlopot.
- A Create Song / Create Version / Edit Song / Edit Setlist sor négy egyforma gomb.
- Nyelvet és színtémát váltva a feliratok, valamint a rajzolt kezelőikonok maradjanak olvashatók. A logó és a T10 cím jóváhagyott képi grafika, nem átszínezett témaelem.

## 2. Create Song – elsőként ezt ellenőrizd

- Setupban állíts be egyértelmű értékeket: például 5 perc, 137 BPM, 7/8 és 30 FPS. A 7/8 a Custom lehetőséggel adható meg. Új Create ablak ezeket töltse be; a listák végén ne legyen üres sor.
- BPM melletti pipa bekapcsolva, basis 1/4: a létrehozott REAPER tempómarker 137 BPM és 7/8 legyen. Külön próbáld a pontozott alapértéket is (például 120 BPM, 1/8* = 90 negyed/perc). A BPM-pipa kikapcsolva szándékosan nem hoz létre tempómarkert.
- Save Default után zárd be és nyisd újra a Create ablakot. BPM, ütemmutató, FPS, kézi hossz és generálás kapcsolói maradjanak meg.
- Import nélkül, létező és Setupban engedélyezett CLICK sávval: CLICK bekapcsolva legyen natív click item; kikapcsolva ne készüljön. Ha sárga az állapot, nézd meg a Setupban megadott sávnevet: a hiányzó sáv nem azonos a kikapcsolt generálással.
- Külön próbáld a MIDI nélkül létrehozott SMPTE generátort. Az óra a régión belül álló lejátszásnál is mutasson TC-t, lejátszáskor lépjen.

## 3. Import és hossz

- Audio oszlopba több, REAPER által megnyitható hangformátum; VISUAL-ba videó és JPG/PNG. Hangoszlopba kép/videó, VISUAL-ba sima hang ne legyen elfogadva.
- Csak kép: a kézi régióhossz maradjon, és a kép a teljes régióra kerüljön. Ne jelenjen meg a korábbi mesterséges 1:01 hossz.
- Több hang/videó: a leghosszabb valós időtartam adja a Song length értékét. A kép ebben nem vesz részt. Utolsó időtartamot adó import törlésekor térjen vissza a kézi hossz.
- Jobb kattintás az importgombon törli a kiválasztott fájlt. A TC kikapcsolva ne fogadjon TC importot. Piros állapot = szerep kikapcsolva a Setupban; a generálás pipa önmagában ne tegye pirossá.

## 4. Edit Song

- Hossz/BPM/ütemmutató csak olvasható mező; Timecode/FPS/MIDI sor rendezett. A New Version gomb a főképernyőn van.
- PREV SONG/NEXT SONG váltáskor a fő setlist kijelölése is váltson.
- Alsó sor: SAVE DEFAULT / APPLY + NEXT / APPLY + EXIT / EXIT. Példa: FPS 30 → SAVE DEFAULT → APPLY + NEXT. A következő dalon a 30 FPS legyen előkészítve, de csak Apply írja a dalba; a dal saját TC-kezdete maradjon.
- Create/Edit közben nyitható Setup. Visszatérve a be nem mentett mezők maradjanak meg.

## 5. Live, Custom, Clean

- Basic Setupban külön táblázat van Live és Custom némításokhoz: pipa = néma. SONG és LIVE egyszerre nem állítható hallhatóra a táblázatban. Save/Apply szükséges a mentéshez. Az első megnyitás a jelenlegi állapotot készíti elő.
- Live gomb szerkesztés közben, illetve mentett Live beállítás nélkül inaktív. Zárd le a szerkesztést, mentsd a Basic Setupot, aztán teszteld.
- Live belépés alkalmazza a mentett némításokat; kilépés pontosan a belépés előtti némításokat állítsa vissza. Dal végén következő aktív dalra áll és megáll; utolsó dal végén megáll.
- Clean alatt sávonként választható a felső rögzítés. Mentés után a szellem gomb ezt állítsa helyre, a sávok sorrendjét ne módosítsa. Ha még nincs mentés, a gomb a Basic Setupra vezet.

## 6. Setlist és markerek

- Edit Setlist megnyitásakor minden csempén balra egymás alatt a sorszám és verzió, mellettük a név. A részleges reorder továbbra is csak a kijelölt elemekkel dolgozik; Escape elveti a piszkozatot.
- Marker típust váltva az Add Marker és a típusgomb színe kövesse a Setupban megadott színt. CUSTOM típus ne érintse a CUSTOM mute-ot. ALL mellett Create inaktív; utolsó markerről Next a dal elejére menjen.
- Delete próbát csak projektmásolaton: pontosan a régió időtartama távozzon, a mögötte lévő régiók ennyivel kerüljenek előrébb.

## Ellenőrzés és nyitott korlátok

A Lua-fordítás és a 36 működési/szerkezeti ellenőrzés sikeres; a részletes fejlesztői napló nem része a felhasználói csomagnak. A beágyazott grafikák visszaolvasását az eredeti képek ellenőrzőösszegével is ellenőriztem. Ezek szimulált REAPER API-val futnak. A külön REAPER tesztpéldányban a próbafuttatás nem indult el, ezért valódi REAPER/GUI/audio/MIDI tesztet nem állítok késznek.

- Az eredeti 15 BPM / 1/4 hibát a szimulált környezet nem reprodukálta; a mezők átadását és mentését célzottan ellenőriztem. A fenti 137 BPM / 7/8 próba ezért elsődleges.
- A natív TC-forrás kimeneti módját továbbra sem írom át találgatott SEND-értékkel. Új MIDI TC itemnél REAPER Source properties alatt ellenőrizni kell a MIDI (MTC) kimeneti módot. Ennek teljes automatizálása nyitott; importált LTC hangot a plugin nem dekódol.
- Importált TC esetén a megadott kezdőidő és FPS kézi adat. A fejléc órája natív generátort olvas, nem a hangban levő LTC-t és nem a tényleges hardverkimenetet. A meglévő óramegjelenítés 24/25/30 nem drop-frame módra korlátozott.
- Hiányzó CLICK/TC sávokat ez a javítás nem hoz létre automatikusan. A szerephez létező, megfelelő nevű sáv szükséges. Ritkább képformátumokat külön jelezz vissza.
- Health Check és Note Matrix teljes átalakítása, marker/JSFX telepítőbe csomagolása nem része ennek a körnek.

Visszajelzés: a 0.5.5_TEST / 02 - USER Screenshots és 03 - USER Notes mappákba jöhet. Írd mellé a várt és tényleges működést, a használt nyelvet/témát, valamint a hiba előtti lépéseket.
