# ShowEngine 0.7.6 – szerkeszthetőség kizárólag exporttípus alapján

2026-10-03. A felhasználó megerősítette: a File format nem számít a mezők editálhatóságánál; a leírt Setlist/Markers tartalom számít. A 0.7.5-ben még benne maradt az SE formátum dokumentummező-tiltása. Ez eltávolítva; nincs formátumfüggő tiltás.

Egyetlen export_field_applicable lista az engedélyezés forrása. Setlist: Info és helye, Duration, Pyro, Basic/Color, két Spacer editálható. Markers: Info/helye, Note, Pyro, TC start/end, Time start/end, Color/Row/Column, Song/Type rendezés és típusfilter editálható. Kötelező No. mindig On és nem kapcsolható; Setlist Note tartalma megmarad, időcode/marker/rendezés mezői nem relevánsak; Markers Duration/Spacer nem releváns. Control dokumentumbeállítások tiltva, export továbbra is dummy.

Minden formátumnál ugyanaz az adott típus szerkeszthetősége, SE setlistfájlnál is. SE/CSV saját fájlformátuma az oda nem tartozó dokumentumformázást nem szerializálja, de a GUI-preferenciák editálhatók és megmaradnak. SE média nélküli exportot hibás dokumentum-Spacer sem blokkolja.

Fix táblázat, teljes keretes útvonal, korábbi generátorok és Setup változatlan. 0.7.4 és 0.7.5 kódjához nem nyúltunk.

Ellenőrzés: Dear ImGui tényleges egér press/release, minden aktív kapcsoló kétszeri kattintása és tárolt értékének ellenőrzése mind a 6 Setlist és 5 Markers formátumnál, beleértve a SHOWENGINE-t. Tiltási scope külön tesztelve, fix vezérlő-geometria három nyelven, 45 nézet túllógás nélkül. 30 valódi Basic/Color/Markers exportfájl XML/ZIP/Unicode/logo visszaolvasása átment. Natív REAPER-próba itt nem történt.

Saját próba: Setlistnél Duration/Pyro és Spacer legyen szerkeszthető ugyanúgy SE, PDF vagy bármely más formátumban. Markersnél Note, Pyro és négy időmező legyen kapcsolható, Duration/Spacer maradjon tiltott. Format váltása ne módosítsa ezeket a jogokat. RPP mentése kell a beállítások megtartásához.
