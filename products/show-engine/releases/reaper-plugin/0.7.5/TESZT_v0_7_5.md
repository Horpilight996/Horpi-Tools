# ShowEngine 0.7.5 – fix Export-táblázat

2026-10-03. A felhasználó a 0.7.4 GUI-t elutasította: nem eltüntetni/átrendezni kérte a mezőket, hanem a nem alkalmazható helyeket letiltani. A 0.7.4 kiadott Lua érintetlen. Új teljes kód: `ShowEngine_by_Horpi_v0_7_5.lua`.

## Javítás

A 0.7.3 teljes fix táblázatelrendezése visszaállítva a mostani 26 px controls és külön exportprofilok mellett. Info két cella; No./Note/Pyro ugyanott. Öt időmező végig látható ugyanabban az öt cellában. Tíz markermező két ötoszlopos blokkban minden módban. Color/rendezés/Spacer 1/2 állandó helyen, nincs típustól függő oszlopszám, átrendezés vagy mezőeltüntetés.

Csak a nem használható mezők tiltottak: Setlistnél a markerfilter/rendezés és TC/Time mezők; Markersnél Duration/Spacer; Control és SE adatfájlnál dokumentumbeállítások. Kötelező No. mindig tiltott On. Setlist Note tartalma megmarad, külön kikapcsolás tiltott. Color helye két sorban állandó: Setlistnél a külön On/Off tiltott, alatta Basic/Color; Markersnél On/Off és alatta Row/Column. Type/Format/Browse/Export használható marad.

Browse alatt saját keretes mező mutatja a TELJES kimeneti útvonalat, nem csak a „Downloads” végnevet. Karaktersortörés, szélességhez mért sorok, minden útvonal-karakter megmarad; önálló rajzolási határ. Hosszú útvonalnál a mező és mellette az Export gomb azonosan magasodik. Egér felette a teljes útvonal külön is megjelenik.

Az exportgenerátorok, Basic/Color fájlformázás, temp/logo és Spacer parser ebben a javításban nem változott. Setup/MA3 fejlesztés továbbra is külön későbbi kör.

## Ellenőrizve

- Lua 5.4 szintaxis, egyedi függvények/szövegkulcsok.
- Dear ImGui 15 nézet három nyelven, hibás Spacer/hosszú útvonal/Control esetekkel: nincs túllógó vezérlő; vizuális ellenőrzés.
- Automatizált összehasonlítás: Setlist PDF / Markers PDF / Control minden táblázatvezérlőjének sorrendje, x/y koordinátája, szélessége/magassága azonos mindhárom nyelven.
- Letiltási hatókör külön ellenőrizve Setlist, Markers, Control és SE esetén; kiegyensúlyozott BeginDisabled/EndDisabled. A nem releváns mezők láthatók maradnak.
- Teljes útvonal sortörésének visszaösszefűzése byte-pontosan az eredeti útvonal.
- 30 tényleges Basic/Color/Markers CSV/HTML/XLSX/DOCX/PDF fájl PNG-logóval, XML/ZIP és Unicode visszaolvasás átment.
- 0.7.4 eredeti SHA256 változatlan: B84E841D288FF9909FB946FD59458E69DFB236B5A06E75EBA827F3EB2ED2DDB4.

## Saját REAPER-próba

Elsőként csak válts Setlist / Markers / Control / SE között: a táblázatnak ugyanott kell maradnia, kizárólag a tiltás változhat. Nézd meg a Browse alatti teljes útvonalat hosszú mappával is. Utána exportpróba. Mentsd az RPP-t a beállítások megtartásához.

Natív REAPER- és Office-próba itt nem történt; a fenti ellenőrzés tesztkörnyezetben és valódi generált fájlokon futott. A teljes Setup újratervezése nem része ennek a kiadásnak.

Új kód SHA256: `32A8D7719D9E8B1FAEF9C020B76720F02140BEB2B6F1813D2FFAFA2EB69F9ECE`
