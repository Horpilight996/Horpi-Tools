# ShowEngine 0.5.4 — tesztkiadás

2026-09-28. Teljes, önálló Lua-fájl a 0.5.3 alapján. A régi fájlok változatlanok. A meglévő 28 szekció megmaradt; az új állapotok, szövegek, színek, műveletek és felületek a megfelelő szekcióba kerültek.

## Ami ebben a körben bekerült

- Az eredeti egyszerű stílusra épülő főképernyő: egy soros show-adatok, nagy GO/STOP, azonos méretű vízszintes előző/aktuális/következő dalmezők. Az aktuális mező fél sorral feljebb van. Külön dalnavigáció alattuk.
- Csak a dalrács görgethető. Oszlopszám és látható sorok a Customize-ban. A passzív dalok szerkesztéskor mindig látszanak, Live-ban nem; normál módban nem kattinthatók.
- Három egyenletes, négygombos némítássor; SONG/LIVE kölcsönösen kizárják egymást. Custom mentés és visszahívás.
- Közös, hétoszlopos importkezelés a kompakt Create/Edit ablakokban. Jobb klikk az importgombon törli a függő fájlválasztást, nem a projektben lévő médiát.
- Region length / BPM / basis egy sorban; a csillag pontozott ritmusértéket jelent. Bármely kiválasztott import a leghosszabb fájl pontos hosszához állítja az új régiót. A kijelzés perc:másodperc; belül a tört másodperc is megmarad. Az Editben a régióhossz és a BPM csak olvasható; az importált hosszabb média a meglévő régió végén vágódik.
- Timecode → kezdőérték → FPS → MIDI kapcsoló sorrend. Az importált TC-hez látható figyelmeztetés tartozik.
- Setlist-szerkesztés munkapéldányon, SAVE és ESC. A részleges reorder a kijelölt dalokat teszi előre, a többi sorrendjét megtartja. A kijelölések az eszközváltások között megmaradnak.
- NEW VERSION az Edit ablakban: név, megjegyzések, másolandó sávszerepek, markerek és tempótérkép. Új fizikai régió, közös sorszámozás a Create-tel, külön setlist-gomb nélkül. A setlist VERSION eszköze választja ki az aktív változatot. A másolatok külön item/take/MIDI-pool azonosítót kapnak; a hangfájlokat közösen hivatkozzák.
- DELETE csak SAVE-kor hajtódik végre. A teljes logikai dal és annak verziói törlődnek, a REAPER saját időtörlése a régiók pontos időtartamát zárja össze. Átfedő régióknál a művelet leáll.
- Markertípus-választó, ALL állapotban tiltott Add Marker; a markerléptetés a jelenlegi régión belül marad, a végén annak elejére ugrik.
- Live némítási pillanatkép, nagyobb vezérlők, csak aktív dalok; dalvégén következő aktív dalra áll és megáll. Kilépéskor visszaállítja a korábbi némításokat. Nyitott szerkesztő mellett nem kapcsolható be.
- CLEAN a szellemes gombon: a Basic Setupban elmentett sáv-rögzítéseket állítja vissza. Nem rendez át sávokat. Mentett beállítás nélkül nem változtat rajtuk.
- Automatikus SYSTEM/TC óra, kattintásos felülírással. A felülírás a következő lejátszási vagy TC-jelenléti állapotváltásig él.
- A fejléc állapotjelzője megnyitja a részleges Health Checket. A még nem vizsgált ellenőrzéseket külön jelzi.

## Első próba

1. A zenekari projekt másolatában indítsd az új Lua-fájlt. A régi ShowEngine ne fusson mellette.
2. Ellenőrizd a főképernyő és a két szerkesztő méreteit a saját Windows-méretezéseddel. A logó és a kiválasztott végleges ikonrajzok még nincsenek beépítve; egyszerű feliratok/szimbólumok vannak.
3. A Basic Setupban rendeld hozzá a SONG/LIVE és a többi sávot. Állíts össze egy némítási állapotot, rögzítsd Live-ként, majd mentsd a setupot. Ugyanitt rögzíthetők a CLEAN által visszaállítandó pin beállítások.
4. Próbáld a részleges reordert, ACTIVE módosítást, majd ESC-et. Utána ismételd meg SAVE-val.
5. Importálj két eltérő hosszú médiát; ellenőrizd a Song length váltást. Jobb klikkel távolítsd el a fájlválasztásokat, és ellenőrizd az előző kézi hossz visszatérését.
6. Készíts egy új verziót; ellenőrizd a másolt itemeket, majd a setlist VERSION eszközével válts rá. Ezután Create-tel hozz létre egy új dalt: külön következő helyet kell kapnia.
7. Próbáld a GO/STOP-ot, a régióvégi Live megállást, valamint a némítások visszaállítását.
8. A DELETE próbát mindenképpen a projektmásolaton végezd: nézd meg a következő régiók, itemek, tempó- és automatizálási pontok helyét, majd az Undo-t is.

## Nyitott részek — nem tekintendők késznek

- A végleges L5/I5/G5 grafikai elemek, alkalmazáslogó és tipográfia nincsenek beépítve. A modernizált stílus továbbra is későbbi munka.
- A kilenc külön marker-shortcut automatikus telepítése/regisztrálása és a JSFX automatikus beágyazása/telepítése még hiányzik.
- A teljes Note Matrix és a teljes rendszer-/kimenetellenőrző Health Check még nincs megvalósítva. A mostani Health Check elsősorban a sávszerepeket és a dalállapotokat jelzi; nem hitelesít hardverkimenetet.
- A MIDI jelölő vezérli a TC_MIDI szerep generátorának létrehozását, de az új native timecode-forrás kimeneti módját ebben a kiadásban ellenőrizni/beállítani kell a REAPER forrástulajdonságaiban. A kód a meglévő forrás kimeneti módját megőrzi; nem találgatja a nem igazolt SEND mező értelmezését. Ez még nem a végleges automatikus MIDI-generálás.
- Importált LTC hangot az óra nem dekódol. Az egyező kezdőérték és FPS a felhasználó felelőssége. Az óra jelenleg a natív 24/25/30 fps, nem drop-frame generátorokat olvassa.
- A verziómásolás médiaitemeket, itemen belüli adatokat, markereket és opcionális tempótérképet másol. A sávautomatizálás külön másolása még nincs benne. Régióhatáron átnyúló itemnél másolás helyett hibát jelez.
- A Live preset a jelenlegi némítások rögzítésével állítható be. Külön, szerepenként szerkeszthető preset-táblázat még nincs.
- A show-verziókat kezelő külön manager és az egyéb korábbi placeholder funkciók változatlanul további munkák.

## Ellenőrzés és korlátai

Lua 5.4 fordításellenőrzés és 23 szimulált működési teszt sikeres. Külön szerkezeti ellenőrzés igazolja a 28 szekciót és a közös importállapotot. A próbák többek között a draft elvetést, részleges reordert, sorszámozást, némításokat, Live visszaállást, verziómásolást, markerhatárokat, importhosszt, hibás fájlok előzetes elutasítását és a GUI-hívások párosítását fedik le.

Ezek helyettesített REAPER-hívásokkal futottak. A tényleges REAPER GUI, natív időtörlés/Undo, tempótérkép, hardveres MIDI/SMPTE kimenet és Windows DPI-méretezés nincs élő REAPER-ben igazolva. A törlésteszt a natív műveletnek átadott pontos időhatárt ellenőrzi, nem magának a REAPER-nek a működését.

Fejlesztői API-ellenőrzés: [REAPER ReaScript referencia](https://www.reaper.fm/sdk/reascript/reascripthelp.html), [ReaImGui ablakkezelés forrása](https://github.com/cfillion/reaimgui/blob/v0.10.0.5/api/window.cpp). A GUI nem látható ablaka után nem küld második End/EndChild hívást.
