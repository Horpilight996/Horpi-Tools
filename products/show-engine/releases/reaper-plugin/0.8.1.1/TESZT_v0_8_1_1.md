# ShowEngine 0.8.1.1 – javított Setup-váz

2026-10-05. A visszautasított 0.8.0 külön, változatlan kiadásként megmarad. A 0.8.1.1 a működő 0.7.7 alapból készült; nem viszi tovább a 0.8.0 fölösleges aloldalait.

## Elrendezés és közös vezérlők

Hét oldalsó kategória. Csak Preferences (Track / Marker / Control) és Playback (Standard / Live) rendelkezik felső fülekkel. Song management, Export, GrandMA3, Customization és About egy-egy oldal. A felső egyelemű, illetve mezőnkénti fülek megszűntek.

Minden Setup-tábla a meglévő begin_table / header_row alapot használja. A sima beállítások egy közös setup_fields rajzolóval készülnek, azonos kéthasábos elrendezésben. Meglévő cell_input / cell_combo / cell_color_swatch, meter_input és btn vezérlők. A Setup és a korábbi Export On/Off gombja közös io_button függvényt használ. Tíz elavult Setup-sor/tábla-rajzoló és a leváltott standalone Live hozzáférési nézet kikerült ebből a kódból. A 0.8.0 több tucatnyi új navigációs fordításkulcsa nem került át.

A széles szereptáblákhoz a Setup tartalomszélessége legfeljebb 860 pixel plusz oldalsáv, a képernyőhöz korlátozva. A hosszú oldal függőlegesen görgethető; a mentési sor és navigáció kívül marad.

## Meglévő működő elemek

- Track: Used / Name / Output; ugyanebben a szereptáblában Live / Custom 1 / Custom 2 / Pin. Nem külön alsó preset táblában.
- Marker: Active, Custom név, Color, Hotkey; minden típus sorban.
- Control: minden MIDI control csoport alatti gyermeksáv tényleges felsorolása, sorszám/név/FX státusz; channel/note kiolvasás egész számként; a meglévő routingellenőrzőből kiolvasott MIDI-kimenet; Pyro/Type metaadat kiolvasása. Szerkesztési felületük egyelőre szürke.
- Standard: meglévő régióvége és Auto clock.
- Live: meglévő Stop/Keep/Start dalváltási viselkedés, alul Setlist / Prev–Next / Mute Safety.
- Song management: Show band/venue/date és teljes meglévő Create alapértéklista, immár BPM basis és kétmezős ütemmutató is. HD mode a működő szétválasztást állítja.
- Export: hat Output és hat Input sor. Az útvonal egy széles beviteli mező, Tallózás a jobb oldali cellában. A teljes effektív útvonal hoverkor elérhető; nincs keskeny oszlopba tördelt hosszú szöveg. Tallózás és kézi szerkesztés a Setup draftot módosítja.
- Customization: Language, paletta/előnézet, inaktív dalok rejtése, Grid columns. Light/Dark vezérlő nincs.
- About: meglévő SE-logó, információ és komponensverziók; ugyanazok az Updates adatok, állapotok, ellenőrző és linkgombok, mint a Health Checkben. A Health és az About ugyanazt a health_draw_update_row függvényt használja, nincs külön álfrissítő rendszer. Health gomb ezen az oldalon.

## Látható, még be nem kötött mezők

A szürke vezérlők a teljes váz részei, nem működő kapcsolók. Nem írnak konfigurációt vagy REAPER sávadatot. Nincs szöveges üres oldal helyettük.

- Track MIDI/Master külön kapcsolók: meglévő állapot kijelzése, önálló módosítás később.
- Marker alapnevek szerkesztésének engedélyezése/global Add Marker hotkey; Export/Cue mode/Time base mezők. A még el nem döntött Callsheet értékeket nem találjuk ki, az üres választó Off jelzést mutat.
- Control channel/note/output/Pyro/Type és MA3 Object/Number/Key szerkesztés; fix MIDI Type pontos értéke; Auto Patch négy mező + Apply, globális Fix JSFX. Sáv hiányában is marad a fejléc és a mezőváz.
- Playback mindkét oldalán azonos táblázatos alap: régióvége, Prev/Next lejátszás közben, dalváltási viselkedés, Auto clock. Standard Prev/Next és az új önálló Standard utólépés-beállítás, Live régióvége és Live külön Auto clock később. A tényleges régi Live régióvége továbbra is fix NEXT; a régi Auto clock közös érték marad.
- GrandMA3 egy oldalon: Enable I/O; MIDI/Network/OSC mezők; funkció/direction/command tábla; variable tábla name/BPM/duration sorokkal; Setup Import/Export gombhelyek. Nem OSC- vagy MA3-export megvalósítás.
- Customization Export palette és Live fullscreen.

A régi tárolási mechanizmus változatlan. Ez nem RPP/gépi alap teljes migráció, nem új machine Save és nem automatikus RPP-lemezmentés. A korábbi exportlogó adatai megmaradnak; az exportlogó külön szerkesztőjének végleges helyét az Export-rész átbeszélésénél kell rendezni, az About nem kapta vissza a 0.8.0 rossz helyre tett exportlogó-paneljét.

## REAPER-próba

1. A 0.8.1.1 fájlt külön actionként töltsd be, a régi kiadások maradjanak meg.
2. Nézd végig a hét kategóriát. Felső fülek csak Preferences és Playback alatt legyenek. Más oldalon az egységes táblázatok legyenek láthatók.
3. Trackben Live/Custom 1/2/Pin legyen a Used/Name/Output mellett. Próba egy Custom állapottal, majd Cancel; ne alkalmazzon közben élő mute-ot.
4. Controlban minden csoport alatti sáv jelenjen meg, üres/mute/disabled is. A note 17 egész szám legyen. Ellenőrizd a kiolvasott FX státuszt és a valódi MIDI-kimenet nevét.
5. Playback két oldala hasonló felépítésű, Live legalján a három Safety sor. A még szürke mezők szándékosan nem működnek.
6. Song managementben a Show adatok és Create alapértékek egy oldalon legyenek. Ellenőrizd a BPM basis/ütemmutató érték megtartását Apply után.
7. Exportban tallózz egy hosszú útvonalat. Nem magas, tördelt szövegoszlop legyen, hanem szerkeszthető útvonal és mellette Tallózás. Lapváltás tartsa meg a draftot, Cancel dobja el.
8. MA3-ban görgess le: a variable tábla és a két gombhely is jelenjen meg. Customizationben ne legyen Light/Dark vagy felső mezőfül.
9. About és Health Updates ugyanazokat az állapotokat és frissítési linkeket mutassa. Natív logó betöltésekor jelenjen meg a meglévő grafika; hiányzó grafikánál nem foglalunk üres képdobozt.
10. Save/Apply/Cancel próba, majd rövid Home/Manager/Export/Live regressziópróba. Végül RPP Ctrl+S.

## Elvégzett ellenőrzések

Teljes Lua 5.4 szintaxis, egyedi függvény/nyelvi kulcsok és közvetlen fordítási hivatkozások. Hat célzott teszt: navigáció/draft/mentés; preset kizárás; jövőbeli vezérlők kattintása nem ír adatot; teljes Control gyermeklista/egész MIDI adatok; hosszú mappa tallózás/Cancel; közös Setup/Export I/O. Húsz megtartott alapfunkciós teszt.

Dear ImGui alatt tényleges Lua rajzolófüggvények: mind a 10 oldal három nyelven, továbbá 1280×720-as képernyőn a teljes laplista, görgetett MA3-alja és három mesterséges Control tesztsáv. Nem észleltünk vízszintes vezérlőkilógást. A végső markerérték/kijelzés-pontosítás után az érintett nézeteket három nyelven újra ellenőriztük.

A preview képek ellenőrző környezetből származnak. A Control-képen Test kezdetű sávok mesterséges adatok, nem a felhasználó show-ja. Natív REAPER/hardver próba még szükséges.


2026-10-05: a felhasználó kérésére 0.8.1 → 0.8.1.1 átszámozás. Csak a kód verziómetaadata változott; működési kód nem. Az eredeti kiadott Lua teljes, változatlan példánya megőrizve a fejlesztői work/setup082 mappában. A felhasználó feedback-fájljainak eredeti neve/tartalma változatlan.
