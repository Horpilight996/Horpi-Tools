# ShowEngine 0.7.4 – próba

2026-10-03. Teljes új Lua: `02 - Code/ShowEngine_by_Horpi_v0_7_4.lua`.
A 0.7.1, 0.7.2 és 0.7.3 kiadott kódja változatlan, ellenőrzött hash-sel. A Setup újratervezése, verziózása és az MA3 tényleges exportja későbbi kör.

## Mi változott

- Export Combo/Input mezők és kis gombok azonos, 26 px magasságúak. Közös Create/Edit táblázat és gombstílus. Data, releváns Markers, Customization, Export blokknevek három nyelven.
- Export gomb balra Type/Format alatt, mappanév jobbra Browse alatt; teljes útvonal egérrel felette. Hibaszöveg és hosszú mappanév tördelve.
- Setlist és Markers saját, RPP-ben tárolt beállítások. Az új típusspecifikus beállítások első használatkor a 0.7.4-ben egyeztetett alapértékekkel indulnak; a régi közös kulcsok megmaradnak. Típusváltás nem írja át a másik típus értékeit.
- Setlist: Info on, kötelező No./Song, Note tartalom megmarad, Duration/Pyro off, Basic/Color választás, két Spacer. Markers: kötelező No./Song/Type/Marker, Note off, Pyro on, TC start/end on, Time start/end off, Color on, Row/Column, Song sort on, Type sort off. A két rendezés együtt és külön működik. Marker kimenetben nincs Setlist Spacer/Duration.
- Control dokumentumbeállításai és logószerkesztése tiltva; Type/Format/Folder/Export használható. Export után csak „MA3 export coming soon”, nincs fájlírás.
- Basic: keret nélküli dalok és mellettük note, 34/26/18 pt Band/Venue/Date, 20 pt dalok; külön PDF/DOCX/HTML/XLSX megjelenés. Color/Markers fejlécében Band/Venue/Date egyszer szerepel, alatta a kitöltött Info. Automatikus setlistnév nincs ismételve.
- Közös oszlopszélességek: keskeny No., fix dal/idő alap, fennmaradó hely a hosszabb szövegeknek. Timecode hh:mm:ss.ff; Time/Duration hh:mm:ss. Belső timecode számítás változatlan.
- Spacer elfogadja: `2,4`, `2.4`, `2;4`, `2 4`, `[2,4]`; a pont itt két sorszám elválasztója. Hibás/0/negatív/üres listatag elutasítva. Hiba nem szélesíti a GUI-t és nem blokkol Marker exportot.
- Windows PDF-logó és régi böngésző fallback abszolút, írható TEMP/TMP helyet használ; szükség esetén REAPER resource ShowEngine/Temp. Nem használja a hibás gyökérútvonalat adó os.tmpname-et. PNG-konverzió System.Drawing, rejtett PowerShell, segédfájlok takarítva.

## Gyors natív próba

1. Ezt az új Lua-t indítsd, ugyanabban a mentett show-ban. A régi kiadás külön marad. Mentsd az RPP-t is Ctrl+S-sel.
2. Setlist/PDF: Basic, logó bekapcsolva, több Spacer sorszám (például `2.4`), export. Nézd meg a logót, fejlécet, note-okat. Próbáld Colorral is.
3. Írj hibás Spacer listát (`1,,2`): jelzés, Export tiltás, változatlan szélesség. Javítsd, exportálj újra. Markersre váltva ez a Setlist-hiba ne blokkoljon.
4. Markers: TC ponttal, Time egész másodperccel; Note ki/be, Pyro meglévő explicit típusadatból, szín Row/Column; Song és Type rendezés külön és együtt.
5. Változtass Setlist és Marker beállításokat eltérően, mentsd az RPP-t, zárd és nyisd újra ugyanazt. Mindkét típus saját értéke térjen vissza. A No./név/típus kötelező marad.
6. Control: dokumentummezők tiltva, export csak coming-soon üzenet. Vissza lehessen váltani.
7. Próbáld saját logóval és saját, akár ékezetes útvonallal. A TEMP-javítás valódi Windows PowerShell próba alapján készült; a te REAPER-ed natív útvonalkezelését itt kell igazolni.

## Ellenőrzések és határok

Lua 5.4 fordítás és 21 korábbi alapteszt; további 28 megőrzött workflow és 10 célzott core regresszió átment. Új tesztek: per-kind defaults/RPP state, kötelező mezők, Spacer lista, marker rendezés/időformátum, böngésző és Control fájlmentesség. 30 tényleges CSV/HTML/XLSX/DOCX/PDF fájl Basic/Color/Markers, felső/alsó Info és beágyazott PNG-logóval; ZIP/XML, Unicode, openpyxl/python-docx/pypdf visszaolvasás. Windows System.Drawing ténylegesen lefutott szóközös logóútvonallal, os.tmpname tiltva.

Dear ImGui futtatás három nyelven, hibás Spacer/hosszú mappanév/Control esetekkel: nincs túllógó vezérlő; Combo 26 px, szélesség megmarad. PDF-ek vizuálisan ellenőrizve. Táblázatos többoldalas próba 150 dallal és Basic 70 hosszú note-tal: utolsó dal és minden note megvan. Korábbi exportmigráció/üres Spacer újranyitás átment.

Natív REAPER/hangkártya/Office próba itt nem történt; DOCX/XLSX megnyitás és nyomtatási kép a saját Word/Excel verziódban ellenőrzendő. CSV adatfájl, nincs benne logó/sorszín. Pyro Setup/Type szerkesztő nem része ennek a kiadásnak. Setup régi közös Export mezői nem helyettesítik az új Export nézet típusspecifikus mezőit; új Setup későbbi kör. RPP-mentés nélkül a show módosításai nem maradnak meg.

SHA256: `B84E841D288FF9909FB946FD59458E69DFB236B5A06E75EBA827F3EB2ED2DDB4`
