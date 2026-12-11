# ShowEngine 0.8.1.7 – célzott teszt

A korábbi futó SE-t állítsd le, majd a 02 - Code/ShowEngine_by_Horpi_v0_8_1_7.lua fájlt indítsd. A korábbi kódok megmaradtak.

1. Felső Track/Marker/Control/Standard/Live/Import/Export fülek: egyforma 100 × 36, balra igazított sorban. A bal főmenügombok 89 × 36 maradjanak.
2. Track: mind a nyolc állapot-/mute-/type-oszlop azonos szélességű; Type egy sor. A csoport-elválasztó a szürke fejléc teljes magasságán fut. Role/Name/Output mérete és minden működő beállítás maradjon jó.
3. Control: Pyro/Fix egyformán 40 px. Auto Patch üres paraméterek, Range a táblán belül From/To mezőkkel. A jobb oldali táblának saját szürke fejléce, középre igazított címei, 80 px-es listái és azonos Apply gombjai legyenek. Ezek még előkészítések: patch/Apply nem hajt végre műveletet.
4. Live: a Safety listái a felső listákkal ugyanazon a rácson legyenek; a már működő választások mentése és Cancel maradjon jó. Standard változatlan.
5. Show: a naptárgomb négyzet, 26 × 26. A részleges dátumválasztás és a Manager korábbi dátumkezelése megmaradjon.
6. Folders: Import csak a hat input sort, Export csak a hat output sort mutassa. Browse, Apply/Save és Cancel a korábbi mappakulcsokkal működjön. Oldalváltás ne dobja el a draftot.
7. MA3: egy IP + MIDI output a közös rácson, majd output/input port. Egyetlen közös tábla funkció- és változósorokkal; az utolsó mező Command / Variable. Name, BPM, Info, Actual, opcionális Duration/Timecode start. Nincs külön Variables tábla, külön Command+Variables oszloppár vagy plugin/OSC-line mező. A teljes lista függőlegesen görgethető.
8. Customization: két paletta egymás mellett preview-val; Language és az alsó mezők ugyanazt a kétoszlopos rácsot kövessék.
9. About: Remote a GrandMA3 szó alatt induljon. A Health részletes update nézete megmaradjon.

Ellenőrzött: szintaxis/szövegek/függvények, megtartott mentési és működési regressziók, startup és főciklus, háromnyelvű Dear ImGui rajzolás szimulált REAPER-rel és tényleges geometriai méretek. Natív REAPER/MA3/MIDI/OSC teszt nem történt. OSC/Fix/Patch/setterek bekötése külön feladat. Részletek a Sources/FEEDBACK_JAVITASOK_0817.md fájlban.
