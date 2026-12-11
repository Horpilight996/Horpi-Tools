# ShowEngine 0.8.7.10 – maradékleltár + profil/tárolás

Alap: a 0.8.7.9 ellenőrzött másolata. Egyetlen önálló Lua, külső kódmodul nélkül. A nyelv továbbra is a javítási szakasz végén van.

## Save, Update és a betöltött profil

- A közös setup Save, a Profiles Update, a közös beállítások közvetlen mentése, valamint a projektmentés/kilépés Local-mentési útja ugyanazt a célpontot használja: a betöltött Local-profilt. Show használatakor csak az autosave Local frissül. Másik táblasor kijelölése nem változtatja a célpontot és nem másolja rá az aktuális setupot más profilokra.
- A Profiles oldalon külön Save profile / Update / Load / Delete gomb van, a meglévő gombstílussal. Save profile új pillanatképet készít a külön Name/Info mezőkből; Update a betöltött profil tervezetét alkalmazza és menti. Load továbbra is tervezet, Save vagy Update aktiválja, Cancel visszavonja. A Load utáni kijelöléstelenítés megmaradt.
- A táblázat böngészési/újprofil-névmezői külön vannak a tényleges setuptervezettől. Setupoldal-váltás nem törli a betöltött profil nevét/infóját. A Local aktív értékei a startup bezárása és későbbi config-újraolvasás után sem váltanak vissza egy másik autosave adataira.
- Az autosave megjelenített neve LOCAL - Auto save; a névvel mentett profilé LOCAL - Xyz. A Local/Show csúszkán az előtag nélküli név jelenik meg.
- Új profilok olvasható fájlnévvel készülnek, például LOCAL - Próba.se-setup; ütközésnél számozott változattal. Update nem hoz létre új pillanatképet. A régi GUID-nevű profilok helyben, kompatibilisen használhatók; globális átnevezés/migráció nem történt.
- PROFILE_ID csak futásidejű azonosító, nem mentődik bele profilba vagy új Show-snapshotba. Egy átmásolt régi profil belső, másik gépre mutató azonosítója sem lehet mentési cél; a ténylegesen betöltött fájl útvonala az irányadó.

## Helyek és külön System-adatok

A valódi profilok egyetlen helye a REAPER erőforrásmappa Data/ShowEngine/Profiles része. A LOCAL.se-setup a sima autosave fájlja; a megjelenített neve LOCAL - Auto save. A gyökér setup.se-setup exportált teljes setup, nem további profil. A .previous és .deleted fájlok nem profilok, startup nem számolja őket annak.

Az új profil-felülírások/törlések biztonsági másolatai Data/ShowEngine/Backups/Profiles alá kerülnek. Írás/átnevezés hibájánál a régi fájl és a projektkonfiguráció visszaáll, a .tmp fájl takarítva. Sérült profiladat nem írható ki az érvényes régi fájl helyére. A már meglévő régi GUID/.previous/egyéb fájlokat ez a fejlesztési kör nem mozgatta vagy törölte.

A System / ShowEngine „Start with REAPER” preferenciája külön Data/ShowEngine/System.se-settings fájlba kerül, profiloktól függetlenül. A System oldal Save-je nem ír profilfájlt; a közös setup Save nem alkalmaz elrejtetten egy függő System-változtatást. A REAPER indítóhook integrációja szükséges és megmaradt; hiba esetén az eredeti indítótartalom helyreáll. A Start hotkey továbbra is a REAPER saját natív action-hozzárendelése, eleve nem profiladat. A natív billentyűtérkép nem lett külön saját formátummal helyettesítve.

## Maradékleltár és ellenőrzés

A kiadott fájlban 649 egyedi függvénygazda van, SE_DEFINITIONS nélkül. A DEFAULT_CONFIG alapértékek kizárólag a közös séma regisztrálóján keresztül készülnek; a főműveleti fájlokban nincs közvetlen ImGui-hívás. Az előző kör közös validátorai és GUI-témakerete változatlan. A jelen körben 27 meglévő függvény változott célzottan, 612 meglévő változatlan, 10 közös segéd került be.

A célzott offline próbák tényleges, memóriabeli fájlokat/project store-t használnak: Load–Cancel; betöltött A frissítése B kijelölése mellett; Save/Update/cfg_set/kilépési mentési út; Show csak autosave; írási és átnevezési hibából visszaállás; hibás payload elutasítása; olvasható név/ütközés; startup valódi profilokkal, üres és több Local/Show nélküli eset; későbbi config-újraolvasás; System oldal Save profilírás nélkül; natív hook más tartalmának és a billentyűtérképnek megőrzése. Valódi felhasználói fájlírás és natív REAPER-próba nem történt. Eredmény: work/se08710/CHECKS.json.

A leltár nem teljes 649-függvényes tanúsítás és nem a teljes mezőbesorolás újradefiniálása. Hátra van a nagy feedback konkrét GUI-/funkciópolish sora, a teljes setup/funkció/export és tiszta gépes ellenőrzés; régi profilfájlok esetleges rendezett migrációja; Create/Edit/Version egymást kizáró ablaknyitása; Auto name a Control rolesban a megadott Base kód alapján; autosave-bővítés és kilenc típusválasztó hotkey a korábbi ütemezés szerint. Nyelvi központosítás és egyeztetett Excel a végén. Hub/SWS/modern GUI nem változott.

Korábbi release-ek, felhasználói Sources/Feedback, profilok, projekt, Actions és REAPER-konfiguráció a fejlesztői műveletek során nem módosult. Feltöltés nem történt.
