# ShowEngine 0.8.6.1 – fejlesztői tesztverzió, 2026-10-13

Alap: 0.8.6.0. A meglévő felület stílusa és grafikai payloadja megmarad.

- MA3 Setup: GrandMA3 / OSC in / OSC out kapcsolók. Alattuk egy háromoszlopos,
  kétsoros hálózati tábla: Destination IP, OSC in port, OSC out port.
- Nincs SE bind / return címmező és Timecode slot mező az OSC Setupban.
  Az SE-fogadás a helyi interfészeken figyel, továbbra is csak a megadott MA3
  forráscíméről fogad csomagot. Az OSC XML export a visszirányú helyi címet
  a destination felé használt útvonalból határozza meg, UDP-adatküldés nélkül.
- Az OSC-export a meglévő exportfelületen marad; nincs külön Setup exportgomb.
- Külön parancs- és változótábla. Előbb SE → MA, utána MA → SE sorok.
  Nincsenek soronkénti aktív/inaktív kapcsolók. A globális iránykapcsolók érvényesek.
- Alapparancsok és alapváltozók alapból zárolva. A két külön felülírás kapcsoló
  feloldja a saját mezőket. Lezárva az alapértékek érvényesülnek, de a saját értékek
  megmaradnak. A kapcsolók és saját mezők SHOW-beállítások, menthetők és újratölthetők.
- Rögzített plugin-protokoll változói: dalazonosító, név, BPM, infó, verzió,
  verzióinfó, aktuális dal, hossz, TC-kezdés, setlistnév, teljes rendezett azonosítólista.
  Eseményváltozók a pluginparancs elé kerülnek a küldési sorban.
- OSC-probléma jelzése csak a fejléc piros OSC gombján, részletek a tooltipben.
  Nem került új OSC-sor a Check/Health nézetbe.

## Pontos működési határ

A táblák a saját MA3 plugin közös interfészét is tartalmazzák. A MA3 plugin és a
kétirányú automatikus Create/Edit/Delete/Version objektumkezelés MÉG NINCS KÉSZ.
A bejövő négy ilyen cím jelenleg tervezett, nem hajt végre műveletet.
A kimenő alapparancsok a ShowEngine nevű plugin eseményeit hívják; ez a plugin még
nincs ebben a release-ben. Saját, kipróbált MA3-parancs felülírással használható.
A setlist változó egy rendezett régióazonosító-lista; az MA3 objektumok Move
műveletét feldolgozó plugin és a tartós dalazonosító-stratégia külön hátralévő munka.

Működő MA → SE útvonalak: Go, Stop, Previous, Next, Light marker, Select.
A sorok tooltipje jelöli a még nem bekötött plugin-funkciókat.

Ellenőrzés: Lua 5.4 szintaxis, 21 megtartott működési regresszió,
16 tárolási/startup próba, 9 célzott OSC/alapérték próba, 24 Dear ImGui nézet
(EN/DE/HU, normál és kis képernyő/font16, zárolt/feloldott/figyelmeztető állapot).
Natív REAPER + MA3 együttműködés ebben a körben nem volt ellenőrizve.
