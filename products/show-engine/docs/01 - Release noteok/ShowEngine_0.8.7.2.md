# ShowEngine 0.8.7.2 – R2: beállítások és tárolási szabályok központosítása

Alap: az elfogadott R1, 0.8.7.1 ellenőrzött másolata. Fejlesztői tesztkiadás; natív felhasználói próba még hátra.

## Változás

- Egy közös mezőleírás kezeli az alapértéket, adattípust/validálást, Show/Local besorolást, átmeneti/belső állapotot, profilba kerülést, mentési eseményt, összehasonlítási csoportot és a régi tárolási helyek olvasását.
- A mentés, betöltés, profilolvasás, startup Local-adatgyűjtés és export utáni reset ebből használja a szabályokat. Az export profilfüggő alapértékei is ugyanitt vannak.
- A DEFAULT_CONFIG és UI_GLOBAL_KEYS a meglévő hívók kompatibilitási nézete maradt, nem külön szabályrendszer. A kiadott Lua továbbra is egyetlen önálló fájl; a közös leírás a 6. fejezetében található.
- A zenekar/helyszín/dátum Show-adatként jelölt, profilfájlba nem kerülhet. A régi CONFIG.SHOW_* elérés és RPP-tárolás a kompatibilitás miatt megmaradt.
- 16 meglévő függvény lett átkötve, 609 meglévő függvény utasításai változatlanok, 8 közös sémafüggvény került be.

## Megőrzött működés, további feladatok

A 340 meglévő alapértékes mező besorolása, a profilfájl formátuma és a mentés eredménye egyezik az R1-ével. A meglévő export utáni adatmegőrzés/reset maradt: siker esetén a markerfilterek, spacerek és a profilok rendezési/szeletelési értékei állnak vissza; a tartós exportadatok megmaradnak. Sikertelen export nem resetel. Régi PDF alapján nem állítottunk vissza korábbi szabályt.

Ez az R2 adatkezelési rendezés. A startup nyers sorainak GUI-polish része, a profilnév formázása, a sliderek, a nyelvi központosítás és a többi megjelenítési kérés továbbra is a fennmaradt listán van. R3–R4 hátra. SWS-kiszedés, új autosave vagy új hotkey nincs ebben a kiadásban.

## Ellenőrzés

Offline Lua 5.4 fordítás és összevetés az R1-gyel: inicializálás alapértékekkel és mentett beállítási mintával; változatlan függvények és közös változócellák; azonos induló állapot és API-hívások. Célzott viselkedéspróba: a 340 mező besorolása; Local/ALL profil bájtra egyező mentése-visszaolvasása; régi profilból Show-adatok kizárása; hibás profiladatok elutasítása; korábbi Remote/ShowCaller tárolási helyek olvasása; külön névterű Show/Local mentési út; sikeres és hibás export utáni állapot.

Az ellenőrzés memóriabeli fájltartalmat és tárolást használt. Valódi fájlírás, REAPER-vezérlés, személyes projekt/beállítás módosítása és Hub/GitHub-feltöltés nem történt. A tényleges lemezes és natív használatot a felhasználói próba ellenőrzi.
