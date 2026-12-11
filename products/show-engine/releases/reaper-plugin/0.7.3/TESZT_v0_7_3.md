# ShowEngine 0.7.3 – tesztútmutató

2026-10-03. Alap: külön megőrzött 0.7.2. Eredeti 0.7.1 visszaállítva; minden kiadás önálló teljes Lua, egyik régi kód sincs felülírva.

## Változások

Info sheet két oszlopban, két sorral: I/O + pozíció. Mellette No., Note, Pyro indication. Második ötös sor: Timecode start/end, Time start/end, Duration. A további táblázat közös Create/Edit label/control mintájú, teljes és sortörhető szöveggel.

SE/Control formátumválasztás nem tiltja le a dokumentumbeállítások szerkesztését. Az Export és Setup gombjai nem kapják meg egy korábbi Live Hold művelet reteszét. A performance gombok védelme megmarad, Live kilépés törli a reteszt.

Control nézet nem ír előre MA3 üzenetet. Kizárólag az Export gomb után jelenik meg: MA3 export coming soon. Nincs fájlírás vagy MA3-állítás. Formátumváltás törli a korábbi exportüzenetet.

## Melyik beállítás mire hat?

- Setlist dokumentum (PDF/DOCX/XLSX/HTML/CSV): Info sheet, No., Note, Timecode start/end, Time start/end, Duration, Pyro indication, szín és két elválasztó. A dalnév kötelező; csak a kiválasztott mentett setlist aktív dalai és mentett verziói kerülnek ki. Marker-szűrés és Song/Type csoportosítás nem rendezi át a setlistet.
- Marker dokumentum: ugyanazok a közös mezők, plusz All/típusfilter és Song/Type csoportosítás külön vagy együtt. Dal, típus és markernév alapadat. No. a későbbi közös I/O terv szerint kapcsolható. Type-only csoportosítás alatt az elválasztók az adott típus dalrészei után jelennek meg.
- SE setlistfájl: teljes média nélküli mentett setlistadat és dalverzió-hivatkozások. A dokumentumformázási kapcsolók szerkeszthető preferenciák, de nem módosítják az SE-adatátvitel tartalmát.
- Control: egyelőre a formátum és célmappa állítható jövőbeli célként, az Export csak Coming soon. A többi szerkesztett érték dokumentumbeállításként mentődik, nem működő MA3 parameter.
- CSV: adatokat és opcionális színkódos oszlopot tárol; nincs logó, sorszín vagy oldalbeli pozíció. Formázott kimenethez PDF/DOCX/XLSX/HTML kell.

## Pyro pontosan

A régióban itemet tartalmazó, explicit Pyro-jelölt Control sávok Type nevei egyedi listába kerülnek: Konfetti / CO. Nem Pyro és régión kívüli sáv kimarad. Nem számolunk lövést és a MIDI-item hosszából nem becsülünk effektidőt.

A Control roles Pyro?/Type teljes szerkesztője még a későbbi Setup kör. A mostani reader P_EXT:SHOWENGINE_PYRO és P_EXT:SHOWENGINE_PYRO_TYPE adatot olvas. Régi adatoknál típus helyett sávnév; teljes jelöléshiánynál régi verzió-PYRO metaadat kompatibilitás. Explicit aktuális jelölések felülírják a régi metaadatot. Üres lista nem becsült Pyro-biztonsági állítás.

## Saját show-n próba

1. Régi futó példány leállítása, új 0.7.3 teljes fájl indítása. A 0.7.1/0.7.2 fájlokat ne cseréld le. RPP mentés kell a show-beállítások tartós mentéséhez.
2. Ellenőrizd a fenti pontos 5+5 elrendezést és teljes címkéket. Info toggle és pozíció egymás mellett legyen, Pyro felül; alsó öt mező mind időadat.
3. SETLIST/SHOWENGINE, SETLIST/PDF, MARKERS/PDF és CONTROL/MA3 mindegyikében kattints a közös mezőkre és írj a Spacer mezőkbe. Érték változzon, formátumváltás/újraindítás után megmaradjon. Hibás Spacer vagy üres setlist kizárólag tényleges dokumentumexportot tilthat.
4. Marker Song/Type mind a négy kombináció, külön típusszűrés; kész fájlban ellenőrizd az eltérést. Setlistet közben ne rendezze át és ne töltse be.
5. Control kiválasztásakor nincs Coming soon banner. Export után pontosan MA3 export coming soon; nincs fájl vagy projektadat módosítás. Más formátumra váltás után régi üzenet tűnjön el.
6. Pyro adat esetén Konfetti/CO típuslistát ellenőrizd; nem Pyro, régi stale metaadat és régión kívüli tartalom ne jelenjen meg. Új Setupot ehhez még nem építettünk.
7. Live Hold után Export/Setup gombok reagáljanak; dalgomb/Nav/Mute továbbra is a saját védelmi módját kövesse. Live be-/kilépést és normál méretű Health-et is nézd meg.
8. Egy setlist és marker export mind az öt dokumentumformátummal; ékezet, logo, hosszú Note, start/end érték, színek és két elválasztó. Excel/Word alkalmazásbeli megnyitás és nyomtatási elrendezés saját próba.

## Ellenőrzések / korlátok

Lua 5.4 szintaxis, egyedi funkciók/feliratok és fordítási hivatkozások. 21 alap + 28 megőrzött workflow + 10 célzott korábbi + 6 export + 4 első feedback + 4 új kérés + migrációs szimulált tesztcsoport. 40 tényleges CSV/HTML/XLSX/DOCX/PDF fájl visszaolvasva ZIP/CRC/XML és dokumentumolvasókkal; Unicode/logo megmarad. Külön 11 oldalas PDF teljes tartalommal/ismétlődő fejléccel. 13 GUI-nézet három nyelven vízszintes kilógás nélkül; Info/time és aktív Marker export képe vizuálisan ellenőrizve.

Natív REAPER/show/hardver próba és Office alkalmazásbeli megnyitás nincs igazolva. A Windows PDF PNG-logóhoz beépített képkezelés kell; a kiadott Lua-nak nincs Python/Office függősége. Saját show-ban az időszakos Live hiba minden esetének lezárása még nem igazolt.

0.7.1 SHA256: 40FBCD51B496A4E32B484E1600DC04249121EBBC23661F270E3E2072ABA7E8FC
0.7.2 SHA256: 38D29CFA0546D918E05D883FDD73DB2B382DAAEC4606298FCD55F973612A0A93
0.7.3 SHA256: D1396C9D28378D1A0334ADDDC691E02C35E5F13FCD5598320DC2FD1E0B56D704
