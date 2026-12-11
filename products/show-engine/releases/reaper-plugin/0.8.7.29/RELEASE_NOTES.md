# ShowEngine 0.8.7.29 — startup és Version javítás

Alap: 0.8.7.28 ellenőrzött másolata. Fejlesztői tesztkiadás, natív REAPER-próbára.

- Startup: a megadott közös profil/setup mezők közül csak a tényleges eltérések jelennek meg, Beállítás / kiválasztott Local értéke / Show értéke formában, sárga értékjelzéssel. Nincs csoportstatisztika, darabszám vagy egyenlő mezők listája. Az értékek a táblában vannak; tooltip csak a túl hosszú érték olvasásához kell. A .28 statisztika kizárólagos feliratai törölve.
- Region bounds startup-teendő kizárólag nem elfogadott Health/LAYOUT találatból képződik; elfogadott találatból nem. A cél Health Check / Region bounds, nem setupoldal.
- Audio ellenőrzés: a futó audioengine nem válik hibássá pusztán a GetAudioDeviceInfo pillanatnyi sikertelenségétől. A megállított transport és a nem futó engine önmagában nem eszközhiba, ha az eszközadat elérhető. A szándékos bezárás felismerése a stall-tól független; valódi tartós eszközhiány továbbra is jelez. Megmarad az eddigi kiesési/visszaállási időzítés. Utolsó érvényes eszközadat a kijelzéshez megmarad.
- Version: marker/MIDI közötti 72px rés 26px-re csökkent, a rács és MIDI-oszlopok elfogadott formázása változatlan.
- A Create Song meglévő négyes gombsora egy közös megjelenítőbe került, amelyet a Create és a Version is használ. Save default / Create / Create + exit / Exit, azonos valódi gombszélességek, az egész blokk középre igazítva. Nincs második párhuzamos gombsor-implementáció.
- Version Save default a meglévő Create-default mentőfüggvény Version-adapterével menti a közös alapértékeket. Új profil-/verziódefault-tároló nincs. A Version Create ugyanazt a létrehozási műveletet hívja nyitva tartással; Create + exit siker esetén bezár; Exit létrehozás nélkül bezár. A másolás/import belső művelete változatlan.

Az elfogadott óra, Songs-görgető, All/None/HD Split megjelenés és húzás, profilmentés, setupbesorolás és startup-döntés változatlan. Az egyablakos szabály továbbra is halasztott.

Ellenőrzés: elkülönített valódi ImGui-keretekben Create/Version négyes gombsor szélesség és középigazítás, két Create callback, meglévő alapértékmentő Version-adapter; a valódi comparatorból egyetlen palettakülönbség tényleges két értékével. API-mintákkal futó engine/múló eszközadat-hiba, megállt engine, tartós kiesés és visszaállás; elfogadott és nem elfogadott Health bounds rekord startup-célja. A teszt fájlrendszere/projektadata memóriabeli, REAPER nem indult. Tényleges hardverfelismerés, region-elfogadás megmaradása és verziólétrehozás natív próbája Horpi feladata.

Audio API referencia: https://www.reaper.fm/sdk/reascript/reascripthelp.html
