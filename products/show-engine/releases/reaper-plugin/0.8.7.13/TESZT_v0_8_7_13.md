# Rövid próba – 0.8.7.13

Az új Lua-t indítsd. Profiles oldalon a Profile name legyen horpi, a Profile info előbb üres, majd default, majd teszt. Minden alkalommal Save profile, kijelölés nélkül. Három külön sor/fájl maradjon. Azonos horpi/default párost újramentve három maradjon.

Betöltött Local profil közös setup Save-je csak annak fájlját frissítse; a másik két fájl tartalma ne változzon. Show használatakor az autosave fájl frissüljön. Ha a korábban jelzett Load/MIDI hiba visszatér, külön jelezd; annak teljes javítását ez a kör nem állítja.

A Hubot indítsd újra, hogy a helyi Python és HTML módosítások betöltődjenek. A körök a feliratok előtt legyenek. Belépési/ellenőrzési hibánál a kiadások maradjanak láthatók, nem ellenőrizhető jelzéssel. A mentett név/jelszóval automatikusan próbáljon belépni. A helyben nem létező távoli kiadások külön törlendő sorok: kijelölés + Update. Ha szükséges, a Hub saját Update-je telepíti az előkészített 2026-11-07.1 backend kódot a meglévő Supabase kulccsal. A szerverfrissítés/kijelölt törlés éles próbája még nem történt meg az agent által.
