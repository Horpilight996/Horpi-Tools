# Rövid tárolási próba – 0.8.7.12

Csak ezt az új Lua-t indítsd. Régi kiadás futtatása ismét a régi Data/ShowEngine helyre mentene.

1. Startupban látható-e az autosave és a Horpi-profil? A korábbi Load/összehasonlítás hibáját külön jegyezzük, ez a kör nem igazolta annak javítását.
2. Ugyanazzal a profilnévvel kétszer ments. A REAPER/ShowEngine/Profiles alatt egyetlen ilyen nevű fájl maradjon, a tartalma/dátuma frissüljön; ne keletkezzen számozott vagy .previous fájl.
3. Egy közös setup Save a betöltött profil fájlját írja; a külön System-mentés csak a System/System.se-settings fájlt módosítsa. Ha a korábbi MIDI/Load hiba visszatér, a pontos lépést jegyezd fel.
4. Az export Folders oldalon az üres alapértékek Setlist / Markers / ShowTools files / Grandma3 helyre mutassanak. Korábban kézzel megadott útvonal megmarad; üresre törölve az új alapot használja. A Chamsys célmappa előkészített.
5. Bezárás után ne legyen Data/ShowEngine, .previous vagy ottmaradt .tmp. A jelenlegi négy megőrzött fájl: Profiles/LOCAL.se-setup, Profiles/LOCAL - horpi.se-setup, System/setup.se-setup, System/System.se-settings.
