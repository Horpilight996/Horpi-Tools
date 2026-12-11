# ShowEngine 0.8.7.12 – tárolási mappák és felülírás

Alap: a 0.8.7.11 kiadás ellenőrzött másolata. Ez a kör a mappákra és a fájlmentésre korlátozódik; a korábban jelzett Load/alkalmazás, auto-clock összehasonlítás és MIDI-mentési hibák javítása nincs igazolva.

- Közös alap: a REAPER erőforrásmappája / ShowEngine, Data nélkül.
- Profiles: minden Local-profil. Azonos nevű profil Save ugyanazt a fájlt írja; nincs számozott másolat.
- Exports: Setlist, Markers, ShowTools files, Grandma3, Chamsys. Az SE/SC saját formátum a ShowTools files alapmappát használja; a Chamsys mappa előkészített célhely, nem új exportáló implementáció. Kézzel beállított egyedi célmappák megmaradnak.
- System: gépszintű System.se-settings, megőrzött setup.se-setup, Temp és Updates.
- Profil/setup felülíráskor nincs .previous vagy archívum. Az írás rövid életű .tmp fájlt használ, amit lezáráskor eltávolít/átnevez; az előző tartalom memóriában marad az írási hiba visszaállításához. Ez nem áramkimaradás elleni backup.
- A profil Delete a megerősítés után ténylegesen töröl, nem archivál.
- A REAPER által elvárt JSFX Effects és indítóhook Scripts helyét ez a kör nem módosítja.

Ezen a gépen a régi Data/ShowEngine 14 fájlja rendezve: két aktuális profil és két setupfájl megőrizve, tartalmuk hash-ellenőrzött. A három Horpi nevű profil közül a legfrissebb PROFILE_DATE maradt meg; az autosave külön. A régi mappa és a korábbi másolatok eltávolítva.

Ellenőrzés: teljes Lua fordíthatósága; célzott memóriabeli fájlrendszerpróba ismételt mentéssel, írási/átnevezési hibával, külön System-mentéssel és exportútvonalakkal; módosítási határ ellenőrizve. 14 függvény és a verzióblokk változott, 1 útvonalkatalógus hozzáadva, az elavult backupfüggvény eltávolítva. 842 meglévő blokk változatlan. Natív REAPER-tesztet Horpi végez; nem futtattunk REAPER-t vagy Update/feltöltést.
