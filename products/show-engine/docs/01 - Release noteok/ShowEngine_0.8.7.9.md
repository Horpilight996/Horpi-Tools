# ShowEngine 0.8.7.9 – R2–R4 kimaradt bekötések javítása

Alap: a 0.8.7.8 ellenőrzött másolata. Egyetlen önálló Lua. A nyelvi kör a felhasználó kérésére a fennmaradó rendezési/javítási feladatok végére került.

## Közös ellenőrzési szabályok

A setup séma lett az IPv4 és az egészértékű tartományellenőrzés egyetlen alapimplementációjának gazdája. A profil-/setupfájl beolvasása, a setup mentés előtti validálása és a Remote cím-/portvizsgálata ezeket hívja. Kikerült az ismételt IP-részértékellenőrzés és a kétszer megadott slot-tartomány a setupfolyamatból. A Remote protokoll-specifikus feltételei (például eltérő portok, kötelező cím) megmaradtak; az opcionális tárolt üres IP továbbra is megengedett.

A timecode-slot minden érintett beviteli úton egész számjegyes 1–8 érték. A korábbi fájlbeolvasó az 1.0/1e0 alakot még elfogadta, a setup GUI nem; ez az eltérés most megszűnt, ezek az alakok érvénytelenek. Meglévő fájlt a javítás nem konvertál vagy ír át.

## Közös GUI-téma bekötése

A teljes rajzolási kör közös stílust kap: a startup, főnézet, setup, Create/Edit/Version és másodlagos ablakok natív mezői, listakijelölései, checkboxai, natív sliderei és alapgombjai ugyanabból a UI_COLORS témából örökölnek. A meglévő kézzel rajzolt közös vezérlők továbbra is a saját közös témaszíneiket használják. A témát a frame elején egyetlen közös függvény kapcsolja be, és normál/korai/hibás visszatérésnél kikapcsolja. A korábbi loop műveleti törzse változatlan application_tick néven, a loop csak ezt a témakeretet adja köré.

A Create/Edit generálási állásai és a Version generálás/custom kapcsolói az aktív/inaktív témaszínt kapják. Az importált/missing/unsupported állapotok, Health, tényleges hibaszínek és a Save/Create/Exit műveleti színei megmaradnak. A hibás ütemmutató piros mezője és a szándékos átlátszó display-vezérlő felülírása az adott widgetre korlátozódik.

## Mi igazolt és mi maradt?

Nyolc meglévő függvény célzottan változott; 626 meglévő függvény változatlan. Öt új függvény: két közös validátor, két témakeret-függvény és a korábbi változatlan loop-törzs új neve. Összesen 639 függvény. Indulási sorrend és a nem érintett kezdeti állapot/API/tárolás az előző kiadással egyezik. A korábbi meglévő jelentéssel bíró színkulcsok értékei is egyeznek.

A célzott offline próba az elvárt ÚJ bekötéseket is vizsgálta: IP/slot/port határok és a tényleges parser/setup/Remote hívók; két paletta a valódi Create/Edit/Version mező-/generálási rajzolókon; natív mező/lista/checkbox/slider öröklött stílus; piros hiba- és átlátszó felülírás visszaállítása; a témaverem egyensúlya normál, korai és hibás frame-visszatérésnél. Ez offline ellenőrzés, nem natív REAPER-vizuális igazolás. Részletek: work/se0879/CHECKS.json és tests/closure_checks.lua.

Ez a célzottan azonosított R2–R4-hiányokat javítja; nem teljes funkció-/setupaudit. A natív próba után maradékleltár következik. A profil-Update célpontja, profilnevek/fájlszaporodás, külön System-tárolás, Create/Edit/Version kölcsönös bezárása, sliderformák, rácsok és a korábbi teljes GUI-polish nem változott. Nyelvi migráció és Excel nem készült.

Korábbi release, felhasználói Sources/Feedback, profilok, projekt, Actions és REAPER-konfiguráció nem módosult; natív app és feltöltés nem indult.
