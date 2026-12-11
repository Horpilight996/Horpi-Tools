# ShowEngine 0.8.1.2 – tesztútmutató

2026-10-05. Kód: ../02 - Code/ShowEngine_by_Horpi_v0_8_1_2.lua. Az előző kiadás a felhasználó kérésére 0.8.1.1 lett; eredeti kódja és feedbackje megmaradt. Ez az egyetlen aktuális tesztútmutató ehhez a kiadáshoz.

## Elvégzett ellenőrzések

- Lua 5.4 szintaxis; nincs ismétlődő globális függvény/fordításkulcs vagy hiányzó literális T-hivatkozás.
- 21 korábbi regressziós ellenőrzés: konfiguráció, mentési alapértékek, BPM/timebase, Live, verziómásolás/import, mértékmutató, GUI-életciklus, fordítások, fejléc.
- A hat előző Setup-specifikus teszt: navigáció/draft, preset-kizárás, szürke helyőrző nem ír adatot, minden Control gyermek és egész channel/note, mappaböngészés/Cancel, közös I/O vezérlő.
- Új tesztek: idő/TC tárolási adapterek és BPM korlát; hibás szöveg blokkolja az egész Apply-t; érintetlen idő tárolási pontossága nem változik; FPS-váltás után a frame érték újraellenőrződik; Global add szöveg megmarad; fix oszlopszélesség/görgetőkeret; OSC iránymodell; pontosan négy SE-komponens; Update all csak ismerten újabb URL-t nyit és nem dupláz; B2 asset mérete/kerete; négyrészes helyi release felismerés és üres tervmappák kihagyása.
- A tényleges Lua oldalrajzolók Dear ImGui tesztrenderben: 10 Setup oldal, három nyelv, 1920×1080 és 1280×720; külön vízszintesen elgörgetett Track/Marker/Control, MA3 alsó rész és fejléc. A kis képernyős assetrender a beágyazott eredeti ikonokat használta. Nem észleltünk a görgetési kereten kívüli vezérlő-túlcsordulást.
- Régi Lua fájlok és eredeti feedbackek SHA256 ellenőrzése; az átszámozott előző kód csak verziómetaadatban tér el a megőrzött eredetitől.

Ezek automatizált és rajzolási ellenőrzések. **Nem natív REAPER-teszt**, nem tényleges hang/MIDI/OSC-hálózati próba.

## Kérlek ezt nézd meg REAPERben

1. Másold/betöltsd a fenti Lua-t a szokásos módon; egy mentett tesztshow-n próbáld. A Save/Apply a show-adatot állítja, tartós RPP mentéshez továbbra is Ctrl+S kell.
2. Nyisd meg a Setupot. A fejléc végének, jobb oldali tartalomnak és mentési gombsornak egy keretbe kell esnie. A GUI lényegesen keskenyebb, mint az előző screenshotjaidon.
3. Track/Marker/Control alján húzd a vízszintes sávot mindkét végére. Minden oszlop és a Control sorvégi Fix JSFX hely érhető el; a szövegek nem lóghatnak ki a táblából. Controlnál az Auto Patch/globális Fix szakasz megmaradt, nagy listánál függőlegesen is görgethető.
4. Ellenőrizd a Track és Marker oszlopsorrendet. Marker Global add mezőjét írd át, Apply + Ctrl+S + újranyitás után maradjon meg a szöveg. Ez még nem működő globális shortcut.
5. Controlban minden gyermeksáv legyen jelen, nem csak a hibásak. Note/Channel egész szám. Hiányzó/bypass/offline vagy rosszul paraméterezett FX-nél sárga/piros jelzés; hoverre teljes hibaszöveg. A Fix/Auto Patch még szürke, nem kész javítófunkció.
6. Playback Auto clock legyen kis kapcsoló, Live Safety legalul.
7. Show setup: Band; Venue/Date egy sorban. Naptárban próbáld év / év+hónap / teljes dátum / hónap+nap kombinációt. Alapértékek háromoszlopos táblában, alul HD mode.
8. Időhöz `00:05:00`, TC-hez `01:00:00.00`, BPM-hez például `123.456` írható. Hibás `00:99:00`, túl nagy frame, `10000` vagy `120.1234` BPM után Save/Apply nem menthet semmit, piros mezőt kell mutatnia. Javítás után ismét menthető. Cancel dobja el a draftot.
9. Export mappatáblákban hosszú útvonal beírható/böngészhető; hoverre teljes effektív útvonal. Customization két palette/preview, Grid/Hide közös sor, Live fullscreen lent.
10. MA3 oldalon külön Send/Receive, közös öt oszlopos tábla, külön Active; nincs Off az iránylistában, nincs Import gomb. Görgess le és jobbra a változóadatokhoz, majd az egyetlen Export setup gombhelyhez.
11. Aboutban B2 ikon + leírás, alatta frissítések és négy SE-gyermeksor. Check hivatalos verziókat kérdez; Update a hivatalos oldalakat nyitja. Update all csak ténylegesen észlelt újabb külső verziónál aktív, nem telepít automatikusan. Ha helyben a release mappából fut a script, a 0.8.1.2-t fel kell ismernie.
12. Nyisd/zárd a Setupot, majd próbáld Home, Live és normál Export megszokott működését. A Setup szélessége nem változtathatja meg ezek alapméreteit.

## Ami továbbra is előkészítés

Track MIDI/Master külön kapcsolása; marker base-name engedélyezés és globális shortcut működése; cue/timebase új mezők; Control szerkesztés/Fix/Auto Patch; Live új mezői; MA3 hálózati backend és setup-export; külön exportpaletta; Live fullscreen. Szürke mező látható, de nem ígér működést. A meglévő funkciók Save/Apply útja megmaradt.
