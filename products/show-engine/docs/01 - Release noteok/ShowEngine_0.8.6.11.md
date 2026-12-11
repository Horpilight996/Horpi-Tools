# 0.8.6.11

- Setlist Manager → Input folders; Export → Export folders; alapnézet → Show setup.
- Cancel normál Setupban nyitva marad, ugyanazon az oldalon, és visszatölti a mentett
  konfigurációt. Az indulási jelentésből nyitott szerkesztésben megmarad a visszalépés.
- MIDI-item hossz: 1/32, 1/16, 1/8, 1/4, 1/2, 1/1, 2/1 hangérték; a tempótérképet
  követi, a grid finomságától független. A kezdőpozíció továbbra a gridre igazodik.
  Új tárolókulcs: MIDI_ITEM_NOTE_LENGTH, alapérték 1/4. A régi grid-egység kulcsot
  profilkompatibilitás miatt olvassuk, de már nem abból számoljuk a hosszt.
- Az eredeti ShowEngine-felirat a teljes szabad címmezőt használja, középre igazítva.
  A külön SE-logó és az elfogadott ikonképek változatlanok. A helyet az aktuális
  nézet és látható ikonok határolják; az ikonok kattintási helye nem változott.
- Show-info tooltip csak túl hosszú tartalomnál; Custom 1/2 tooltip csak Save custom
  állapotban, üres hely vagy felülírás szerint.
- Export listában [Loaded] jelöli a betöltött setlistet; csoportcím: Export options.
- MA3: Name és Direction egyforma szélesség; Variables középső oszlopa üres,
  értékei a Command oszlopa alatt; a két lock-gomb a Name/Direction alatt.
- Profiles: SHOW első, LOCAL UNSAVED második, utána a helyi mentések. Fix LOCAL
  előtag, ismétlés nélkül; régi fájlok átírása nélkül jelennek meg előtaggal.
  Új mentéskor az előtag fájlba is kerül. Keskenyebb dátumoszlop, a nyert hely a névé,
  halvány vízszintes sorvonal. Sikeres Load törli a kijelölést; nélküle Load inaktív.
- Folders → Export alatt After export: Reset all (alap), Keep all,
  Keep data, markers & type, Keep export options. Csak sikeres export után lép életbe.
  Data/markers mód megtartja a mezőválasztásokat, marker-bevonást és Export típust;
  a formátum a típus alapformátuma lesz. Export options mód a típust és formátumot
  tartja meg. A mappák, logó, palettabeállítás és setlistadatok nem törlődnek.
- JSFX: kizárólag note=0 ÉS channel=0 mellett teljes áteresztés; a MIDI-esemény
  csatornája, note-ja, többi bájtja és időzítése változatlan. Más értékeknél a régi
  mapper működés marad. A Health eleve nem számolja a 0/0-t MIDI-ütközésnek.

JSFX-frissítés: induláskor a már telepített, pontosan a korábbi SE-verzióval egyező
Effects/ShowEngine/FixedNoteMapper_withChannel_v1.jsfx frissül, .pre_0_8_6_11 mentéssel.
Hiányzó vagy egyedileg módosított fájlt ez a migráció nem ír át. Az első SE-indítás
után REAPER-újraindítás szükséges a már betöltött effekt újrafordításának biztosításához.
A külön JSFX a 02 - Code mappában is megtalálható. A Fix művelet az új forrást telepíti.

Ellenőrzés: Lua 5.4; útvonalválasztás, Cancel draft, hét hangérték tempóváltással,
négy export policy és sikertelen fájlírás; profilsorrend és mentett LOCAL előtag;
JSFX-fájl migráció/backup és módosított fájl megőrzése; fejléc egér down/up célpontok;
célzott Dear ImGui nézetek 13/16 px-en, 16 px mellett angol/német/magyar.
Natív REAPER-/JSFX-fordítás-/MIDI-/MA3-próba nem történt.
