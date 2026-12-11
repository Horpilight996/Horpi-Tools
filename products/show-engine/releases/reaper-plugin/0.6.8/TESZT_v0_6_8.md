# ShowEngine 0.6.8 – tesztútmutató

## Betöltés

A 02 - Code/ShowEngine_by_Horpi_v0_6_8.lua teljes fájlt töltsd be REAPER Actionként. Az előző kiadás változatlan backup. A saját show-ról legyen mentett RPP-másolat; a show-adatok RPP-mentéssel maradnak meg.

## Felhasználói próba

1. Lejátszás közben Hold + navigáció/STOP: a nyomás egyszer hajtson végre, felengedés ne ismételjen; következő nyomás működjön. Típusos Prev/Next csak valódi ilyen markerhez ugorjon.
2. Manager: jelzés [Selected] vagy [Loaded]; Update továbbra is a betöltött listát frissíti. Név/venue/részleges date külön szűrhető. Próbáld mind a hét nem üres év/hó/nap kombinációt, valamint lehetetlen dátumot. Lista Info egy második sorban, hosszú szöveg teljes tooltipben. Keresés és kijelölés ne módosítsa a betöltött show-t.
3. Health Tracks/Control: tetszőleges nevű kétparaméteres mapper érvényes; régi csak Note-os hiányos. Próbáld Same=0 és konkrét csatorna értékekkel. Saját mono/stereo és MIDI-route-okat ellenőrizd; tényleges rossz útvonal kapjon részletet.
4. Region bounds: helyes itemek ne kapjanak hibát; valódi kilógó audio/MIDI itemnél látszódjon korai/késői eltérés. Ritka MIDI késői eseménye önmagában ne legyen későn induló fő forrás. Ugrás a jelzett helyre működjön. A saját korábbi minden-sor-hiba külön visszaellenőrzendő.
5. Updates: kézi ellenőrzés alatt maradjon használható az ablak. Internet nélkül ismeretlen/hiba állapot maradjon, ne egészséges. Update hivatalos oldalt nyit, nem telepít.
6. Export: válassz másik mentett setlistet is; ettől a betöltött lista ne változzon. Logo import/törlés, mappaválasztás, mezőkapcsolók. Setlist CSV és marker CSV: tényleges fájl, helyes adatok. Elválasztó 1,7 vagy [1,7], sor/vonal; hibás sorszámlista ne exportáljon. .sesetlist másik show-n belső importtal, média nélkül; hiányzó dal/verzió továbbra is tiltja az importot. RPP mentés/újranyitás után Export-beállítások maradjanak.

## Mi még előkészítés?

XLSX/DOC/PDF/HTML/MA3-generálás nincs kész, a gomb tiltott. Szín/szeletelés/Info-elhelyezés tárolódik, teljes dokumentumformázás később. A CSV adatmezőket és setlist-elválasztókat már használ; a .sesetlist mindig teljes belső átviteli adatot tartalmaz. Setup gépi Save és teljes import külön kör.

## Elvégzett ellenőrzés

Lua 5.4 szintaxis, fordítási kulcsok/függvények; 64 szimulált célzott és megtartott regressziós tesztcsoport sikeres. Hold módváltás, mindkét tényleges Base JSFX paraméterszerződése, konténeres mapper, route, régió, Manager állapotizoláció, részleges dátum, import/export és mentési visszatöltés ellenőrizve. Tíz nézet három nyelven Dear ImGui elrendezéspróbán nem mutatott vízszintes kilógást; az adapter a beágyazott ikonképeket nem jeleníti meg. A valódi PowerShell háttérellenőrző elérte mindhárom hivatalos verzióforrást, az eredmény Lua-beolvasása is ellenőrizve.

Natív REAPER-, saját RPP-, hardver- és másik gépes próba nem történt. A teljes notes-lista felhasználói elfogadása még szükséges; ez 0.6.8, nem a 0.7.0 mérföldkő.

SHA256: D547A949E6D0A5AD14CF0E5E694A55DE6ED69CBC5EF3C69C2F086F0CDF8F9791
