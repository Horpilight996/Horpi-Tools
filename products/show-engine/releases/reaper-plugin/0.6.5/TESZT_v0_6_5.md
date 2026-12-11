# ShowEngine 0.6.5 – Manager és belső SE setlistátvitel

2026-10-02. Alap: 0.6.4. A régi kiadások megmaradtak. A teljes Lua tartalmazza a kiválasztott L5 Load és U2 Update ikonokat; külön assetmásolás nem kell.

## Mi változott?

Felül címkézett kijelölt előnézet; ha ez a betöltött lista, külön jelzés is szerepel. Alul a betöltött lista szerkesztése: Előadó/Band, Helyszín/Venue, Dátum/Date, Info. A külön szerkeszthető összefűzött névmező helyett a cím a három alapadatból készül. Korábbi kézi listacímek betöltéskor megmaradnak; a címhez tartozó adatok módosításakor következetes új cím készül. A zenekarnév már a setlist része, betöltéskor helyreáll, a dokumentumexport is a mentett lista zenekaradatát használja.

Külön név/helyszín/dátum keresés, együtt AND feltétellel. Dátumkereső és szerkesztő azonos YYYY-MM-DD formátumot használ; év és év-hónap is elfogadott. Mindkettőhöz azonos naptárválasztó tartozik. A listarács normál méretnél 11 sor után görgethető, kisebb kijelzőn alkalmazkodik.

Rács alatt SE IMPORT / SE EXPORT / SAVE NEW / DELETE gombsor. A Delete kétlépéses marad, Esc megszakítja. Update a betöltöttet frissíti, Save New új listát készít az aktuális összeállításból. Üres Info: Nincs infó; a számláló a szerkesztőmezőben.

SE Export a kijelölt listát egy .sesetlist fájlba írja. A fájl metaadatokat, sorrendet, aktív/passzív állapotot és dal/verzió-hivatkozásokat tartalmaz; zenéket, médiafájlokat, Setupot, PDF-et/HTML-t nem. Exportnál teljes fájlútvonal adható meg; meglévő fájl felülírásához kérdés tartozik.

SE Import előbb megfeleltetési előnézetet mutat. Dalnév, verziószám és verziónév pontos, egyértelmű egyezése szükséges; más régióazonosító megengedett. Hiányzó vagy többértelmű egyezésnél nincs import. Megerősítéskor új mentett listát hoz létre, az aktuális összeállítást nem tölti át automatikusan; ehhez Load kell. Kézi megfeleltető szerkesztő és médiaátvitel nincs ebben a kiadásban. Az egyezés azonosítja a dal/verzió-adatokat, nem vizsgálja az audio tartalmát.

Health, Setup, fő Songs, Edit Setlist és Clean működése változatlan. Gépi alap-Setup még könyvjelző, nem új funkció.

## REAPER-próba

Külön mentett RPP-másolatban töltsd be a teljes 0.6.5 Lua-t; egyszerre csak egy SE-példány fusson. About: 0.6.5. A ShowEngine-műveletek után Ctrl+S menti tartósan az RPP-t.

1. Load A, majd kattints B-re: felül B kijelölt előnézete, alul A szerkesztése. Update A-t frissítse. Az L5 és U2 ikon legyen látható; az átlátszó háttér és kattintási terület megfelelő legyen.
2. Új előadó/helyszín/dátum + opcionális Info, Save New: új lista, cím az adatokból. Előadó/helyszín/dátum hiánya vagy hibás dátum piros jelzés, tárolt rekord ne változzon.
3. A névmező megszűnt; Előadó mezőben csak az előadó szerepeljen. Régi lista betöltése ne írja át magától a régi kézi címét. Adatmódosítás után az új cím következetes legyen.
4. Név, helyszín és dátum keresést külön és együtt próbáld. A naptárban hónapváltás és napválasztás működjön; a keresőválasztás ne módosítsa az alsó dátumot. Részleges év/év-hónap gépelhető; hibás nap/hónap nem menthető.
5. Adatmezőből közvetlen Load B: régi gépelés ne írja vissza A adatait B-be. Közvetlen Save New/Update a legfrissebb beírt értéket mentse.
6. Kijelölt listán SE Export. Másik mentett tesztprojektben, amelynek dalnevei/verziói egyeznek, SE Import. Előnézet, megerősítés: új mentett lista. Az aktuális összeállítás csak Loadra váltson.
7. Hiányzó dal vagy más verziónév: import letiltva, hibás sor jelölve. Azonos nevű több dal: szintén letiltva. Cancel ne módosítson semmit. Az importált lista ne írjon felül meglévő listát.
8. Delete: kijelölés, Esc, majd külön végrehajtás. Dalok/média megmaradjanak. Soklistás görgetés, magyar/német/angol felület ellenőrzése.
9. Ctrl+S, REAPER bezárása és azonos RPP újranyitása: listák, zenekaradat, metaadatok és betöltött cél maradjanak meg.

## Elvégzett ellenőrzés

Lua 5.4 szintaxis és fordításkulcsok sikeresek. Hét Manager/Health működési csoport, huszonegy korábbi regressziós csoport és nyolc új 0.6.5 próba sikeres szimulációban: zenekaradat/legacy cím; külön keresők; eltérő régióazonosító megfeleltetése; hiányzó/hibás fájl; naptár és azonos képkockás mentés; régi aktív mező Load; többértelmű dalnév; valódi fájlírás-visszaolvasás és megszakítás.

Manager, főnézet, naptár és importelőnézet három nyelven Dear ImGui-adapterrel renderelve; magyar felületek megtekintve. Az adapter az ikon PNG-ket nem rajzolja; a PNG alpha és Lua-beágyazás külön ellenőrizve. Natív REAPER-futtatás, valódi RPP újranyitás és másik gépes próba nem történt.

SHA-256: `5830fd0c361955b98c826606c12da78c493f46efc53938d7b327e5a62d501f72`.
