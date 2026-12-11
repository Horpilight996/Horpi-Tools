# ShowEngine 0.8.7.26 — Create Version elrendezésjavítás

Alap: 0.8.7.25 ellenőrzött másolata. Fejlesztői tesztkiadás, natív REAPER-próbára.

- A Create Version hat adat-/I/O-oszlopa a Create/Edit közös hatos rácsával azonos szélességű. A bal oldali sornevek ehhez plusz helyet kapnak; a hatos rácsot nem szűkítik.
- A Version teljes tartalmát levágó belső gyermekablak megszűnt, az ablak a tartalomhoz igazítja a magasságát. A MIDI-lista saját görgetése megmarad.
- A marker-másolás a hatos adatrács első három oszlopát követi. Színes kitöltés helyett keret és színes név, minden név+I/O pár között kis függőleges szünet.
- A MIDI-másolásban visszaáll a jelölőnégyzetes lista; a név és channel/note külön igazított oszlopban marad.
- A Version két All/None vezérlője a meglévő közös slider opcionális körfogantyús megjelenítését használja, a felirat a kör mellett van. Más slider megjelenése változatlan.

Az elfogadott óra és Songs-görgető forrása változatlan. Az üzleti másolási/import/mentési műveletek és az egyablakos szabály változatlanok; az utóbbi továbbra is halasztott.

Offline ellenőrzés: tényleges ImGui-keretekben Create és Version adat-oszlopok 80 px egyezése, marker 3×3 rács szintén 80 px; teljes Version ablak 616×676 px, függőleges görgetési maximum 0; marker I/O és All/None kattintások működnek. Ez nem natív REAPER-igazolás. Natív próba Horpinál.
