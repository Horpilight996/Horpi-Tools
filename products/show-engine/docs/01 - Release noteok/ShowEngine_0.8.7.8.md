# ShowEngine 0.8.7.8 – R4 szerkezeti rendezés

Alap: a 0.8.7.7 ellenőrzött másolata. A kiadott fájl továbbra is egyetlen önálló Lua.

## Mi változott a kód felosztásában?

- A közös vezérlők típusonként külön gazdához kerültek: gomb/I/O, szöveg, mező/lista, tábla, slider, roles-tábla, paletta, megjelenítésválasztók, figyelmeztetés, óra és song-beviteli elemek. Nem készült új vezérlő a meglévők mellé.
- A dimenziók és a meglévő UI-metrikák a dimensions.lua részhez, a téma alkalmazása a design.lua részhez, a közös opciólisták a ui_options.lua részhez tartoznak.
- A palettaértékek egyetlen palette_catalog.lua gazdát kaptak. A régi DATA.PALETTES / MARKER_COLOR_PRESETS / PALETTE_OPTIONS mezők ugyanarra az adatra hivatkoznak; nincs második másolat vagy megváltoztatott színsor.
- A vegyes main/setup elrendezések nézetenként követhetők: Songs, manager/naptár, export, Create song, közös Edit/Create version keret, song-/versionmezők, startup/health/about; valamint külön frame, navigáció és minden setupoldal. A közös form- és setupmezők a GUI-részben maradnak, nem általános vezérlőnek álcázva.
- Az importválasztás/állapot műveleti segédei a médiaimport részt használják; a megjelenítő súgó a song-import GUI-részhez tartozik.

141 meglévő blokk áthelyezve. Mind a 634 függvény törzse változatlan, a méretek, opciósorrendek, paletták és indulási adatsorrend megmaradtak. A per-nézet elrendezési értékeket nem tettük egy mindent összemosó globális méretté. A fennmaradt helyi feliratok teljes nyelvi auditja és a konkrét GUI-polish külön feladat.

## Ellenőrzés

Offline fordítás és az előző release-szel való egyezésvizsgálat: függvénytörzsek és futtatható utasítások; közös változócellák; két indulási minta állapota, API-hívásai és tárolási eredménye; közös dimenzió-/opciókatalógus; palettaértékek és valódi közös hivatkozások; képek és segédkódok. Eredmény: work/se0878/CHECKS.json. Natív REAPER-próbát nem végeztünk.

Ez szerkezeti kör. A kinézet, nézetnyitási szabályok, profilfrissítés és startup működése az előzővel egyezik. A Create/Edit/Version kölcsönös bezárása, külön System/ShowEngine helyi tárolás, Update célpontja/olvasható profilnevek/több tárolóhely és a korábbi nagy GUI-polish továbbra is nyitott. Az Update minden profilt azonosra író felhasználói visszajelzése javítandó hiba, nem elfogadott működés.

Korábbi release, felhasználói Sources/Feedback, profil, projekt, Actions és REAPER-beállítás nem módosult. GitHub/Hub feltöltés nem történt.
