# 0.8.7.34 – célzott REAPER-próba

1. Playback: a Song end mindkét oszlopában mindhárom lehetőség egyszerre legyen olvasható és a kijelölt jól elkülönüljön. Próbáld a fogantyú húzását, majd Save/újranyitást. A jelentés maradt: megáll és a szám elejére lép / helyben megáll / megáll és a következő számra lép.
2. Songs grid size: Standardban és Live-ban külön 75%, 100%, 125% vagy 150%. A dalgomb szélessége ÉS magassága együtt változzon; a soronkénti darabszám a helyhez igazodjon. Az egész ablakot a százalék ne méretezze. A görgető maradjon használható.
3. Clock type: a lista egy adat-oszlopot foglaljon; az óra stílusa és mérete a korábbi maradjon.
4. Contrast: Save után Live módban legyen látható a különbség. On esetén fedő, sötét Live-háttér, visszafogott inaktív gombok és megmaradó kiemelések; Standard nézet ne változzon.
5. Full screen Off + Live: az ablak sarka/széle méretezhető legyen, a felület kövesse. Live ki/be kapcsolás után is maradjon meg a futás közben beállított Live-méret; normál módba visszalépve álljon vissza a normál méret. Mozgasd képernyőszélre, és engedd el: ne rezegjen.
6. Audio: működő lejátszás mellett nézd meg a Health audio sort. Ha továbbra is téves hibát jelez, annak pontos szövegét küldd el. Eszközvesztés próbát csak ha neked kényelmes, leállított lejátszás mellett végezz; a tesztkód nem nyúlt a valódi eszközödhöz.

Korlát: a Windows letiltotta a külön ImGui-tesztkönyvtárat, ezért ez a kiadás Lua-logikai és rajzolásiparancs-ellenőrzést kapott; teljes natív grafikus és REAPER-igazolást nem.
