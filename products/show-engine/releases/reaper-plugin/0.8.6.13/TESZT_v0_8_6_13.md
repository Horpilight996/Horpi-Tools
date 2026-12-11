# 0.8.6.13 – tesztsorrend

Ez az egész SE-körhöz készült, nem csak az indulási javításhoz. A visszajelzésben elég a pont száma, „jó / hibás” és hibánál a történés. Elrendezési hibához egy kép sokat segít.

## 1. Betöltés és indulás

1. Zárd be az előző SE-példányt. A .13 Lua fájlt külön töltsd be a REAPER Actions ablakában. Elsőre egy elmentett show másolatával próbáld.
2. Ellenőrizd a System oldalon a 0.8.6.13 verziószámot.
3. Új, üres projektnél ne legyen kitalált SHOW/LOCAL eltérés. Ha mégis van, kérlek a különbségek listáját fotózd le; ez a tiszta állapotot modellező próbában nem jelentkezett.
4. Ha vannak az adott REAPER SE-adatmappájában mentett profilok, jelenjenek meg induláskor a Profiles listában. Választás után a profil a Setupban ellenőrizhető, Save-val alkalmazható. Másik gépre a profilfájlt is át kell vinni; a Lua önmagában nem tartalmazza a mentett profilokat.
5. Az indulási hibák Setup gombja a megfelelő oldalra vezessen. A Back térjen vissza a jelentéshez. Cancel vonja vissza a nem mentett változásokat, de ne zárja be a Setupot.
6. Ugyanitt próbáld ki a Control Fix all és Apply műveleteit; utána ugyanezeket normál indulás után is. Az eredmény legyen azonos.
7. Megállított projektnél a projekt, sávok és itemek időalapja automatikusan Time legyen. Nézd meg, hogy egy meglévő item kezdete és hossza nem változott. Ehhez nem kell külön javítógombot nyomni.

## 2. Alapnézet és Live

1. Válts normál → Live → normál módba többször. Teljes képernyővel is próbáld. Visszatéréskor a GUI maradjon a korábbi normál méretben.
2. Ha van több monitor vagy eltérő Windows-méretezés, az érintett másik gépen is fontos ez a próba.
3. A fejléc kattintásai a látható ikonhoz tartozó funkciót indítsák. A megszokott LIVE ikon maradjon meg.
4. A TC-órában az FPS és a mute jelzés váltakozzon; ne legyen miattuk plusz fejlécgomb vagy új sor.
5. Próbáld a három dal-környezetkijelzést, majd egy hosszabb dallistában a kézi görgetést és dalváltást. Ne maradjon félbevágott dalsor, és ne harcoljon folyamatosan a kézi görgetéssel.

## 3. Beállítások, profilok, dátumok

1. Track/Marker roles: a rögzített azonosító oszlopok maradjanak láthatók; a Basic/Mute/Route és Marker csoportok lépcsősen legyenek elérhetők.
2. Változtass meg egy nevet, Save, módosítsd újra, majd Cancel. A mentett változat álljon vissza, a Setup maradjon nyitva.
3. Profiles: kijelölés, Load, külön Save profile, meglévő profil felülírásának megerősítése. A betöltött profil törlése legyen tiltva; másik profil törlésénél legyen megerősítés.
4. Dátum: csak év; év+hónap; csak hónap; hónap+nap; teljes dátum; február 29. szökőévben. Ne ajánljon értelmetlen hónap-/naplistát.
5. Band/Venue: a Show setupban hozzáadott érték a közös listában jelenjen meg; a Setlist manager is ugyanazt használja.
6. Setlist manager Create copy: új példány készüljön, a jelenleg betöltött setlist maradjon betöltve.
7. SE folder: nyíljon meg a REAPER saját adatain belüli Data/ShowEngine mappa. Ha más útvonalat vársz, kérlek a tényleges és az elvárt teljes útvonalat írd fel; azonos mappanév két külön REAPER-telepítésnél két külön helyet jelenthet.

## 4. Control, MIDI-item, delay

1. Nézd át mindhárom táblacsoportot: Status/Channel/Note; Output/Type/Pyro; MA3 Object/Number/Key. No/Name maradjon rögzítve.
2. Próbálj egy soron Status javítást és Fix allt. A közös alsó patchben egy szűk No range tartományon változtass egy értéket; a többi sor maradjon változatlan.
3. MIDI-item: 1/4, 1/1 és 2/1 hossz, eltérő REAPER-rács mellett. A hangérték határozza meg a hosszt, ne a pillanatnyi grid. Hotkeyből is teszteld.
4. A mapperben külön a channel „-”, külön a note „-”, majd 0/0 bypass. A meg nem változtatott adat menjen át; a bypassra ne jelezzen azonos ch/note hibát.
5. Delay: automatikus érték, egyéni ms, majd a mező kiürítése. Többszöri be-/kikapcsolás után se halmozódjon. Lejátszás közben ne írjon új sáveltolást.

## 5. Dal/verzió és import

1. Új dal, szerkesztés és új verzió: nevek, verziójegyzet, BPM, ütemmutató, TC/FPS, HD split. A verzió saját jegyzete maradjon meg újranyitás után.
2. Régióhossz: egyéni hh:mm:ss, importált hossz és két fix hossz. Az egyéni érték ne vesszen el puszta listaváltástól.
3. A Stem szülősáv alá tegyél néhány különböző nevű sávot. Az importlista ezeket sorrendben vegye át. Átnevezés vagy átrendezés után is a megfelelő sávra kerüljön az import.
4. Importálj tempóváltásos MIDI-fájlt a fájltól eltérő projekt-BPM mellett. Az események időbeli helye maradjon helyes, ne írja át a projekt tempótérképét, ne nyisson váratlan importablakot.
5. Ismert kezdésű/FPS-ű LTC WAV-val és MIDI TC-vel ellenőrizd a felismerést. Sztereó fájlnál a második csatornán lévő LTC-t is próbáld. Egy sima zenefájlt ne ismerjen fel timecode-ként.
6. Felismerési hiba esetén maradjon kézzel megadható a kezdés/FPS. Elemzés után ne maradjon ideiglenes sáv vagy item.

## 6. Remote control

1. Nézd át a megbeszélt háromoszlopos sorrendet: OSC Send/Receive, ART Send/Receive, adapterek/MIDI-kimenet, MA3/ChamSys, majd a táblázatok.
2. OSC küldés és fogadás külön kapcsolható legyen. A Commands/Variables fejléce és oszlopsorrendje ne essen szét görgetéskor.
3. Ha most elérhető MA3, ellenőrizd a korábbi működő parancsokat is. Külső vevővel az ARTnet TC küldését, kezdését és FPS-ét külön kell kipróbálni.
4. ART Receive és ChamSys egyelőre inaktív előkészítés. Record és MIDI tools csak üres oldalak, az egyeztetés szerint.

## 7. Export

1. Setlist és Markers között váltva ellenőrizd a Data értékek közös megőrzését és a típusonként utolsó formátumot.
2. Állíts szűrést, rendezést és spacereket, majd exportálj. Siker után a beállított visszaállítás történjen meg; sikertelen export ne nullázzon.
3. PDF/XLSX/DOCX: rövid és hosszabb lista, eltérő igazítás és sor/oldal érték. Nyisd meg a létrejött fájlt, nézd meg az ékezeteket, oldaltöréseket, jegyzeteket.
4. Ellenőrizd az Output foldert és a Browse választást. A ShowCaller saját formátuma továbbra is tervezett, nem kész exportformátum.

## 8. Health és frissítés

1. A System és Health ugyanazokat a komponens-/verzióadatokat mutassa. ReaPack jelenléte is legyen látható. Ennek hiánya önmagában ne akadályozza a már telepített ReaImGui használatát.
2. Várd meg a verzióellenőrzést. Az SE a GitHub-adatbázisból ellenőriz; most a privát fejlesztői kiadásokat is. Ezen a gépen meglévő GitHub CLI-belépés szükséges hozzá. Egy tiszta gépen, ilyen hozzáférés nélkül ennek hiányát kell jeleznie, nem hamis „naprakész” eredményt.
3. A .13 még nincs feltöltve: helyi tesztként újabb lehet a GitHubon lévő .12-nél. Ez nem indokol letöltést vagy visszaállást.
4. Az update gombot csak tényleges újabb komponens kipróbálásához használd. Az automatikus ellenőrzés nem jelent automatikus telepítést lejátszás közben.
5. Health Tracks/Control/Layout: oszlopok, görgetés, régióhiba elfogadása és visszavonása. Az összesítés ugyanazokat az eredményeket tükrözze.

Ha az 1–2. pontnál alapvető indulási/méretezési hiba van, azt küldd el először; nem szükséges a többi tesztet végigszenvedni. Ha ezek jók, a további pontok külön-külön is elvégezhetők.
