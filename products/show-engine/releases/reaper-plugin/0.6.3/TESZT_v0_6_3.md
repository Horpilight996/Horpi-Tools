# ShowEngine 0.6.3 – tesztútmutató

Készült: 2026-10-02. Alap: 0.6.2. Teljes Lua: `02 - Code/ShowEngine_by_Horpi_v0_6_3.lua`.

## Változások

- Save New és Update előtt a név, helyszín és dátum ellenőrzése. Üres vagy hibás mezők piros háttérrel jelennek meg, nagy hibapopup nélkül; a hibás mentés nem írja át a tárolt listát. Info továbbra is opcionális.
- Első névjavaslat: Setup band name / venue / date. A kézzel módosított vagy betöltött név megmarad. A névjavaslat követi az időközben módosított Setup-adatokat, amíg az érintett mezőket nem szerkesztették kézzel.
- Részleges dátum menthető: év, év-hónap vagy teljes dátum; legalább év szükséges. Valódi naptári ellenőrzés megmaradt.
- Az Info karakterjelzője a mező jobb végében van. 120 Unicode-karakter; korábban tárolt hosszabb Info változatlan újramentése nem csonkolja az adatot.
- Manager: a Load a felső Go helyén és méretében, mellette az előnézeti adatok. Négyszlopos listarész, szokásos ablakméretnél 11 sor után görgetés. Kisebb képernyőn a listarész magassága alkalmazkodik. Alul az adatmezők és Save/Update, majd a navigáció; az ablak ezek után véget ér.
- Manager és Health háttérszíne a palettához igazodik, átlátszatlan.
- Health Summary három működési sora: Songs összes/aktív/inaktív, mentett setlistek száma, aktuális setlist neve. Komponensverziók az Updates nézetben. A további diagnosztika továbbra is előkészítés.
- Nyelvi finomítások: All Timecode, Click, MIDI Control, Create, Show mode, Custom mute 1/2. A főnézet két custom gombja továbbra is 1 és 2. Mindhárom nyelven azonos szövegek egyszer szerepelnek a közös nyelvi táblában; külön fordítások megmaradtak. Nem létező új Setup-funkció nem készült.

## Próba REAPER-ben

Külön mentett teszt-RPP másolatán töltsd be az új teljes Lua fájlt. About: 0.6.3.

1. Setupban adj meg band name, venue és date adatokat. Betöltött setlist nélkül a Manager névjavaslata ezekből álljon össze. Kézi átnevezés után a név ne változzon vissza; betöltött listánál a tárolt név maradjon.
2. Töröld a nevet, helyszínt és dátumot, majd Save New: a hiányzó mezők legyenek pirosak, ne legyen hibapopup és ne keletkezzen lista. Töltsd ki őket, ismét Save New: sikeres mentés. Ugyanezt Update esetén is ellenőrizd.
3. Próbáld: 2026; 2026-10; 2024-02-29. Ezek menthetők. Üres év, nap hónap nélkül, 2026-02-29 és 13-as hónap nem menthető. A hibás Update ne módosítsa a korábbi rekordot.
4. Info üresen menthető. Ékezetes szövegnél a számláló karaktert számoljon, a mező jobb szélén. 120 karakter menthető, 121 karakteres új módosítás nem. Régi hosszabb Info ne csonkolódjon.
5. Az utolsó mező módosítása után közvetlen Save/Update az új értéket mentse. Kijelölt B előnézete mellett betöltött A esetén az Update A-t módosítsa.
6. Sok mentett listánál a 12. sorhoz görgetés kelljen. Keresés, kijelölés, Load, kétlépéses Delete és Esc továbbra is működjön. Törlés a dalokat és médiát ne érintse.
7. Summary: Songs all/act/inact, setlistszám és aktuális név helyes legyen. A komponensverziók az Updates alatt szerepeljenek. Tracks/Control előkészített sorai nem kész diagnosztikai eredmények.
8. Nézd meg magyar, angol és német nyelven. Ellenőrizd a Songs, Edit Setlist, Clean, verzióváltás és lejátszás működését; a két custom gomb felirata 1 és 2.
9. Mentsd, zárd be, nyisd újra a teszt-RPP-t: listák, betöltött cél és metaadatok maradjanak meg.

## Elvégzett ellenőrzések

Lua szintaktikai betöltés, fordításkulcsok és függvények ellenőrzése sikeres. Hét Manager/Health működési csoport, huszonegy korábbi regressziós csoport és hat új 0.6.3 próba sikeres szimulált REAPER-környezetben. A tényleges Lua felületei 36 háromnyelvű Dear ImGui próbaváltozatban renderelve; további soklistás, hibajelzéses és törlési állapot képen ellenőrizve.

Natív REAPER-futtatás és valódi RPP újranyitás nem történt. Ezeket a felhasználói próba igazolja. A korábbi kiadások és a nyelvi Excel nem módosultak.
