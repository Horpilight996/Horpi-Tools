# 0.8.6.7 — fejléc és hibás elrendezések helyreállítása

- Fejléc: a meglévő tömör gombhátterek visszaállítva; O1/H2/S2 eredeti képszínek,
  újraszínezés nélkül. Live háttere a meglévő kék, az aktív állapot a képet színezi.
  A képek üres margóját a megjelenített képrész szűkítése csökkenti; nincs új grafika.
- 26×26-as gombkeretek, a meglévő 6 px-es gombköz. A látható ikoncsoport összezár,
  rejtett ikonhoz nincs üres slot. X a nézet tényleges célszélességének jobb szélén.
  A cím képmérete marad, a körülötte lévő szabad hely veszi fel a szélességváltozást.
- Egérlenyomás és felengedés között az ikonok láthatósága rögzített: egy közben
  megjelenő hiba nem mozgathat másik műveletet a kattintás felengedési helyére.
- Control: a csatornatáblán ScrollY és ScrollX; a Control külső tartalma és a patch
  panelek nem görgethetők. Az alsó eszközök méretét levonjuk a csatornatábla helyéből.
  MIDI-hossz és hotkey a patch rácsához igazítva, azonos cellát kitöltő szélességgel.
  A globális Pyro kitölti a saját rácscelláját, nem fél szélességű.
- Playback: az Auto clock a meglévő beállításoszlopot tölti ki; a felirat ismét
  „Playback on song change” / „Lejátszás számváltáskor”, nem „Song change”.
- MA3: a lock-gombok teljes „commands/variables” szavakkal, egy sorban, normál
  26 px magassággal; nincs két sorba szorított és levágott felirat. Két egyforma
  gomb tölti ki a sort. Variables irányoszlop nélkül, a hibaleírás továbbra lent.
- Profiles: minden rekord egy sor. Név/info rövidítve, teljes tartalom tooltipben;
  mentési dátum egy sorban, idő tooltipben. LOCAL/SHOW mellett nincs magát ismétlő
  magyarázat. Az egész sor kijelölhető, az eredeti tárolt adatok változatlanok.
- About: az SE-indító gyorsbillentyű és autostart egyszerű, igazított felirat +
  vezérlő sor; a 0.8.6.6-ban hozzáadott külön táblázat megszűnt.
- Kilépés: az X után már nem rajzoljuk tovább a teljes oldalt. Egy idempotens
  takarítás fut, az egyik rész hibája nem hagyja ki a többit. A képekkel rendelkező
  ImGui-kontextust nem romboljuk le kézzel, majd takarítjuk újra az atexitben.

Megmarad a 0.8.6.6 dátum-, BPM-, Save-, MIDI-note-, Health-, updater- és autostart
működési módosítása, valamint az SWS használata. Ezeket ez a kör nem tervezi újra.

Ellenőrzés: Lua-betöltés, célzott ImGui-nézetek, tényleges egér down/up események
mind a hat fejlécgombon; közben megjelenő warning; cellaszélességek és teljes
láthatóság 13/16 px betűnél; hibát tűrő, egyszeri kilépési takarítás.

NEM történt natív REAPER-teszt. A korábban jelentett REAPER-fagyás megszűnése,
hardver/OSC és a valós képernyőn való használhatóság még nincs igazolva.
