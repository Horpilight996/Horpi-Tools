# ShowEngine 0.8.6.16

A .14 és .15 feedback közös alapjavítása, kizárólag három területen.

- A régi profilok EXPORT_SPACER_SCHEMA=1 és =2 értékkel is beolvashatók. A belső migrációs jelölő nem kapcsoló, új profilba nem kerül be, régi profilból nem írja át a futó konfigurációt. A tényleges kapcsolók ellenőrzése megmaradt.
- A setup tartalmának helye nem függ siker-/hibaüzenettől. A sikeres mentést 1,2 másodperces DONE/FERTIG/KÉSZ gombfelirat jelzi. A hiba és az áttekintést igénylő üzenet külön, bezárható felugróban marad olvasható.
- Az oldalmenü visszahúzva a gombok 12 pixeles szélét mutatja. Rámutatásra nyílik, a teljes menüterületen belül marad, annak elhagyásakor visszahúzódik. A menü és tartalom együttes szélessége állandó.

Célzott, REAPER nélküli Lua 5.4 ellenőrzések: régi profilok és valós kapcsolók ellenőrzése; Show-adatok kizárása a profilbetöltésből; menühatárok és állandó szélesség; mentési visszajelzés lejárata és sikertelen startup-mentés; azonos tartalmi magasság minden setupoldalon, üzenettel és anélkül; rejtett gyermekablakok párosítása; teljes hibaüzenet megőrzése; fordíthatóság és felirathivatkozások.

A natív REAPER-megjelenés és működés felhasználói ellenőrzésre vár. A többi roles-/oldalspecifikus polish, fejléc/FPS, Create/Edit/Version, sliderek és export nem része ennek a körnek. SWS maradt. Online feltöltés nem történt.
