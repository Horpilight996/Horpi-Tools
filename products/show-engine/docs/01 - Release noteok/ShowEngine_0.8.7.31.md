# ShowEngine 0.8.7.31 — Roles elrendezés pontosítása

Alap: 0.8.7.30 ellenőrzött másolata. Fejlesztői tesztkiadás, natív REAPER-próbára.

- Track/Marker táblák a meglévő közös táblasablon külső oldalpárnázás nélküli opcióját használják. Markerben a valóban üres jobb oldali scrollbar-hely a Name oszlopé; szükséges függőleges görgetéskor a görgetősáv helye megmarad. A Track néhány pixeles külső helye megszűnik.
- Marker REAPER oldalon a Global Add marker hotkey az eddigi szélességével középre kerül, a rendes csoportsorok alatt. A hozzáadó/típusválasztó action-kód változatlan.
- Control alsó blokk: rövid, tartalomhoz mért címoszlop; sorrend Auto name / Channel / Note / Output / Control type / MA3 object / No range / Apply. Control type: előbb típuslista, utána Pyro I/O.
- Auto name: egyetlen, két beviteli oszlopot átfogó mező, külön számozás I/O nélkül. A név végén megadott szám automatikusan indítja a számozást, megőrizve a vezető nullákat (Audio 001 → Audio 001, Audio 002). Szám nélküli szöveg esetén a tartomány minden sora ugyanazt a nevet kapja. A meglévő tartományos Apply/rollback út változatlan.
- Add MIDI item: a cím alá balra kerül a Length/Hotkey kétoszlopos rész, a meglévő vezérlőkkel és bekötéssel.

Offline ellenőrzés: valódi elkülönített ImGui-keretekben minden Roles lap; tényleges jobb oldali widgethatár, Global Add középigazítás/szélesség, Auto name mezőszélesség, alsó sorrend és MIDI-mezők közös sora. Memóriabeli számozás/range/Apply/rollback ellenőrzés. REAPER nem indult, felhasználói projekt/track/Actions/profil nem módosult.

Az elfogadott hotkey-működés, óra, Songs-görgető, sliderek/HD Split, startup, profilmentés és songformok változatlanok. A Version saját defaultjai és a hotkey-profilhordozhatóság továbbra is nyitott külön pont.
