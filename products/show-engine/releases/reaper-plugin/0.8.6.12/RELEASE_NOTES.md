# 0.8.6.12

## Preferences
- Közös, a betűméretből és feliratokból számolt szélesség. A Track roles első
  Role/Name/Used/Pin szakasza fér ki; a következő szakasz vízszintes görgetéssel érhető el.
- Track Role oszlop rögzített; Name két I/O-cella + köztük a táblázati térköz.
  Basic/Mute/Route szakaszok közös I/O-rácsot használnak. A GMA3 mute cella
  kikapcsolt MA3 mellett szürkített, helye megmarad, így a rács nem ugrik.
- Marker No/Name rögzített. Active/Export/Color/Hotkey ugyanaz az I/O-szélesség;
  Showcaller listák 1,5× I/O-szélességűek. A felső csoport- és oszlopcímek rögzítettek.
- Control No/Name rögzített; Status szélessége a Channel/Note két cellájával és
  térközével egyezik. Name kisebb, hogy a függőleges görgetősáv mellett a Note elférjen.
  További csoportok: Output/Type/Pyro és MA3 Object/Number/Key.
- Minden Status gomb kattintása az eddigi soronkénti Fixet ütemezi. A külön Fix
  oszlop megszűnt. Fix all a Status alatt, a csatornasorok görgetésén kívül marad.
- Egy közös alsó tábla: Channel start/step; Note start/step; MA3 Object/Key,
  alattuk MA3 Number start/step; Control type (Pyro/Type); Output; egy sorszámtartomány;
  egy Apply. A cím az MA3 két sorára közös. A régi oszlopcímsor helyett mezőhintek.
- Az Apply a megadott tartomány patch- és globális értékeit ugyanabban a már
  meglévő, előzetesen validált tranzakcióban alkalmazza; nincs külön részleges batch.
  Üres paraméter megtartja a meglévő értéket; MA3 kikapcsolva az MA3 mezőket nem alkalmazza.
- Alul a MIDI-item címe, Length és Hotkey ugyanezen a rácson. Kisebb térközökkel
  kis ablakban is teljesen láthatók; a csatornatáblának saját görgetése van.

## További polish
- MA3: Commands és Variables a saját első szürke fejléc-cellában, a Name helyén.
  Mindkét szürke címsor rögzített a saját táblája függőleges görgetésekor.
- Profiles: az elválasztó mindhárom oszlop saját rajzolási csatornájában végigfut;
  vékony, halvány fehér. A 0.8.6.11 profilbetöltési és sorrend-működése maradt.
- Egyetlen Folders oldal: output, alatta input táblázat; alattuk a meglévő SE folder
  gomb, majd After export. Az Aboutban lévő SE folder gomb megmaradt.
  Export és Manager ugyanide nyit; nincs két külön Import/Export fül. Kis képernyőn
  ez az oldal görgethető, hogy az alsó gomb és beállítás is elérhető legyen.

## Export
- Setlist: ShowEngine file, XLSX, DOCX, PDF.
- Markers: XLSX, CSV, PDF, Showcaller file.
- Control MA3-formátumok változatlanok.
- A korábbi egyeztetés forrása: a felhasználó eredeti 2026-10-10 funkciójegyzetének
  2. oldala, az Állapotjelölés - 0.8.4.1 mappában. A ShowEngine és a Showcaller
  legfrissebb chat-pontosításai elsőbbséggel alkalmazva.
- Showcaller: a felhasználó szerint a fogadó szoftver későbbi projekt, fájlszerkezet
  még nincs. A formátum a listában előkészítve, magyarázattal; az Export gomb inaktív,
  nem ír kitalált fájlt. A Marker roles ehhez tartozó értékei nem kész külső integráció.
- Visszaállítás: export_set_option már a projektben/gépen ténylegesen tárolt
  értékkel is összevet, nem csak CONFIG-fal. A profilmezők cfg_get-ből jönnek, így
  a memóriában már alapértéknek látszó mező nem hagyhat meg egy régi tárolt felülírást.
- A négy After export mód megmaradt. Reset all a korábban meghatározott alapértékeket
  állítja vissza; nem minden I/O-t állít Offra. Sikertelen export nem nulláz.

## Ellenőrzés
Lua 5.4; valós tárolófüggvények helyettesített REAPER extstate API-val (eltérő cache és
projektadat); sikertelen fájlírás; pontos formátumlisták; közös batch tartomány és MA3
számozás, érvénytelen későbbi értéknél nincs részleges írás. Dear ImGui egérkattintás:
Status/Fix all/Apply és fejléc. Célzott 13/16 px kis képernyős nézetek, 16 px-nél három
nyelv; görgetés szélsőértékei, rögzített oszlopok/címsorok, MIDI-mezők teljes elférése,
Folders alsó gomb és Showcaller tiltás.

Ezek helyettesített REAPER-próbák. Valódi REAPER/MA3/hardver/MIDI működés még nincs
igazolva; a felhasználói próba szükséges. Új kép nem készült, SWS működése változatlan.
