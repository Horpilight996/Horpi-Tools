# ShowEngine 0.8.0 – Setup navigációs alap

2026-10-05. Kiindulás: 0.7.7; a korábbi kiadások változatlanok. Irányadó terv: a 0.8.0 Sources „Show engine notes 080 - Setup - összefoglaló” PDF-je. Hivatkozási számai a korábbi „ShowEngine_Setup_aktualis_lista” PDF pontjai.

## Elkészült

A jelenlegi gomb-, szín- és táblázatstílusban bal oldali kategóriák és felső aloldalfülek. Hét kategória, 22 aloldal. Legfeljebb három felső fül egy sorban, hosszabb kategóriák két sorban. Kategóriánként megjegyzi az utoljára választott aloldalt a futó munkamenetben.

A tartalom külön görgethető, a navigáció és a Save / Apply / Cancel a görgetésen kívül van. A Setup szélessége a korábbi tartalomszélesség plusz egy oldalsó navigáció. A táblázatokat nem zsugorítottuk az oldalsáv miatt.

Bekötött meglévő részek:
- Preferences / Track roles: korábbi Used / Name / Route táblázat, Live és Custom 1/2 állapotok, Clean pin kijelölés.
- Preferences / Marker roles: korábbi típus-engedélyezés, Custom név, szín és hotkey.
- Playback / Standard: régióvége, Auto clock.
- Playback / Live: Setlist / Prev–Next / Mute hozzáférés, dalváltási lejátszásviselkedés, Auto clock.
- Song management: Show data és Create song alapértékek/import-szétválasztás.
- Export: meglévő hat bemeneti és hat kimeneti alapmappa valódi tallózóval.
- Customization: nyelv, fényerő/paletta/előnézet, inaktív dalok rejtése, Grid size.
- About: meglévő frissítésellenőrzés és Updates részletek, névjegy, exportlogó beállításai átmenetileg a Logo/info alatt, Health Check megnyitása.

A draft / Save / Apply / Cancel és a meglévő tárolási kód megmaradt. Lapváltás nem alkalmaz és nem töröl adatot. Ez nem az új gépi Setup Save megvalósítása, és nem az összes adat RPP-be költöztetése.

## Következő Setup-blokkok helye

A teljes Control szereptábla, Auto patch/Fix JSFX, GrandMA3 Enable/MIDI/Network/OSC/Variables, az Export color és Live ablak oldal még egyértelmű jelzéssel ellátott előkészített hely. Nem működő kapcsolókat nem mutatunk kész beállításként.

Track roles és Marker roles a régi működő oszlopokat tartalmazza: a teljes 080-as új oszlopkészlet még nem készült el. A MIDI control csoportsáv továbbra is a Track roles része, ez nem a teljes Control altáblázat.

Auto clock jelenleg közös Standard/Live érték, ezt a felület kiírja. A Live régióvége jelenleg rögzítetten következő dal; a Standard Prev/Next új választója még nincs bekötve. A korábbi Live Custom/Clean/Clock hozzáférési értékek megmaradnak az adatban, de az új Live-védelmi táblázat a 080-as váz három csoportját mutatja.

Az Export GUI-ban már meglévő választókat és a régi CueCollab placeholder táblázatot nem duplikáljuk új Setup-oldalként. A régi Advanced szabálykapcsolók nem kerültek át a navigációba; az alkalmazáskód és meglévő értékeik változatlanok. A rögzített projekt/track/item alapbeállítások átalakítása későbbi feladat.

Health SUMMARY MIDI device tömörítése és channel/note egész kijelzés célzott átnézése nem része ennek a navigációs kiadásnak.

## Gyors REAPER-próba

1. A 0.8.0 Lua fájlt új actionként add hozzá; a 0.7.7 actiont és fájlt tartsd meg.
2. Nyisd meg a Setupot. Nézd végig a hét bal oldali kategóriát és a felső füleket. A hosszabb táblázat görgetésekor a navigáció és az alsó mentés maradjon elérhető.
3. Show data alatt módosíts egy adatot, válts másik lapra, majd vissza. Az adat maradjon meg szerkesztésként. Cancel után az eredeti legyen érvényben.
4. Create song alatt állíts BPM-et, Apply után a Setup maradjon nyitva, az új alapérték érvényesüljön. Save zárja be a Setupot.
5. Marker szín/hotkey, Track route, inaktív dalok rejtése és paletta a meglévő módon működjön.
6. Default folders alatt próbálj egy bemeneti és kimeneti mappát tallózni. Ments, majd nyisd újra a Setupot.
7. About / Updates részletek az Updates Health oldalra nyisson; About / Check a Summaryra. Logo/info exportlogó-beállításai legyenek elérhetők.
8. Próbáld ki kisebb ablakmagasságnál is a görgetést, és egy hosszú mappaútvonalat. Ezután rövid Home / Manager / Export / Live próba.
9. Végül mentsd az RPP-t is. A show hordozhatóságának teljes tárolási átalakítása külön következő feladat.

## Ellenőrzés

Lua 5.4 teljes fájl szintaxis; egyedi függvény- és fordításkulcsok; minden közvetlen T() hivatkozás megléte. Négy célzott működési teszt: kategóriák/aloldalak és megjegyzésük; draft lapváltás/Apply/Cancel/Save/reload; inaktív dalok fordított kapcsolója; Updates oldal megnyitása. Húsz megtartott alapfunkciós teszt is sikeres.

A tényleges Lua rajzolófüggvényeket Dear ImGui környezetben 22 oldal × 3 nyelv = 66 nézeten futtattuk, több képkockán. Nem volt észlelt vízszintes vezérlőkilógás. A mellékelt képek ebből az ellenőrző környezetből származnak, nem a felhasználó REAPER-show-jának képernyőképei. Natív REAPER és hardver próba a fenti lista szerint még szükséges.
