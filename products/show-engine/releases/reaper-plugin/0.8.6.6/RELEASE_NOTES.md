# 0.8.6.6 — egyeztetett polish

## Fejléc és szövegek

- O1 hálózati csatlakozó, H2 pajzs/sztetoszkóp és S2 fogaskerék képi ikon.
- 26×26-as fejlécgombok, négyzetes Live badge; a Live állapot a képet színezi.
- A ShowEngine-cím 106 px-es képfelületen állandó, nem függ a hibák számától.
- A szellem megmarad; a figyelmeztetéseknél korábban elrejtett SE-logó szabálya marad.
- Import felirat a Setlist Managerben; tömörebb lejátszási feliratok.
- BPM-megjelenítés két tizedesig, felesleges nullák nélkül. A háttérben tárolt
  meglévő daltempókat nem kerekíti át tömegesen.

## Setup és vezérlők

- Save mentés után nyitva hagyja a normál Setupot. Cancel az utolsó mentés
  utáni draftot veti el. Az indulási jelentés működését nem terveztük újra.
- Bezáráskor a kategória/alnézet emlékezete törlődik. Alap GUI → Show setup;
  Export és Setlist Manager → Folders/Export. Célzott OSC/Health hivatkozások
  továbbra a problémához tartozó oldalt nyitják.
- Track roles kijelzési sorrend: Official, Live, HD, Click, Stem, Visual,
  MIDI TC, SMPTE TC, Control. A belső DRUM_STEM tárolókulcs megmarad, hogy
  a meglévő show-k adatai ne vesszenek el; a felirat Stem.
- A globális Pyro ugyanaz a 40 px-es I/O-gomb, mint a Control sorokban;
  a választott tartományra a meglévő batch alkalmazás kezeli.
- Add MIDI Item a Control globális/patch eszközei alatt, kompakt hossz- és
  natív REAPER-hotkeymezővel. Az item egy teljes hosszúságú note-0 triggert
  kap, amelyet a sáv saját JSFX-e a beállított note-ra/channelre alakít.
  Sikertelen létrehozás/note-beszúrás visszavonja az új itemeket.
- Auto clock a Roles méretéhez igazítva; MA3 lock/unlock és Profile Save/Load
  normál, 26 px magas gombok. A MA3 gombokon rövid felirat, a teljes korábbi
  DEFAULT ... SETTINGS név tooltipben; nincs apróra méretezett betű.
- HD Split a Show setup háromoszlopos rácsán; a lista szövegeiben szóközök
  jelennek meg, a tárolt enumértékek változatlanok.
- MA3 Variables: Név/Variable oszlopok, irány nélkül. A Commands iránya marad.
  Az OSC-hibaleírás a táblák/gombok alatt van, nem tolja le a hálózati mezőket.
- Customization csoportcímek: Általános, Színek, Nézetek.
- Profiles: nagyobb név, közepes infó, fix dátumoszlop. A hosszú szöveg a
  saját oszlopában törik, a teljes sor kijelölhető; Save profile/Load közös sorban.
- SE-indító hotkey az About alján, címkézett blokkban. A tényleges fő SE-akciót
  regisztrálja. A MIDI-item és a marker-hotkeyk natív REAPER-akciók maradnak.

## Dátumok

Minden közös dátummezőben azonos, javított választó: az év a mai év körüli
±100 év, a már mentett ezen kívüli év szintén választható. Hónap 1–12,
nap az adott hónap/szökőév szerint. Minden rész külön kihagyható, az üres rész
nem jelent nulla évet/hónapot/napot. Támogatott marad az év, év+hó, csak hó,
hó+nap és teljes dátum; év nélkül február 29. is lehetséges. Év/hó váltásakor
a már érvénytelen nap törlődik, nem alakítjuk át egy másik dátummá.

## Health és frissítés

- A Health a GetAudioDeviceInfo mellett az Audio_IsRunning értékét is nézi:
  a driver adatainak visszaadása nem fedheti el a leállt audio engine-t.
  Az öt másodperces hibatürelem és három másodperces stabil helyreállás marad.
  A várt idle eszközbezárás külön állapot, nem hardverhiba-bizonyíték.
- ReaImGui verzióellenőrzés a hivatalos ReaTeam Extensions csomagindexéből,
  az elavult GitLab-cím helyett. Update → ReaPack Synchronize packages.
  ReaPack hiányában konkrét üzenet, nem működőnek látszó weblapnyitás.
- Windows x86/x64 REAPER/SWS Update: a hivatalos oldalról az architektúrának
  megfelelő telepítő letöltése, exe-fejléc ellenőrzése, majd a telepítő indítása.
  A telepítő saját lépéseit el kell végezni, REAPER-újraindítás szükséges lehet.
  Nem írunk DLL-t futó REAPER alá és nem végzünk csendes kényszertelepítést.
- ShowEngine Update a meglévő HELYI release-katalógusból ellenőrzi az újabb,
  teljes Lua szintaxisát, regisztrálja és aktiválásra ütemezi. Telepített példányhoz
  távoli/private-repós SE-katalógus továbbra sincs bekötve; ezt nem nevezzük késznek.

## Automatikus indulás

About → ShowEngine indítása: hotkey és „Indítás a REAPER-rel”. A kapcsoló
Save-re módosítja a natív Scripts/__startup.lua saját, határolt blokkját.
Más eszközök indítókódját megőrzi, módosítás előtt backupot ír. Félbemaradt vagy
duplikált saját blokknál nem írja át a fájlt. Az indító a valódi SE ReaScript-akciót
futtatja, ezért a hotkeyregisztráció is a helyes fájlt használja. Futó példány mellé
nem indít másodikat; meglévő autostart bekapcsolásakor az új verzióra frissíti
a hivatkozást. Az autostart nem függ az SWS-től, az SWS többi használata marad.

## Ellenőrzés és korlátok

Lua 5.4 betöltés; célzott viselkedési próbák; korábbi tárolási/OSC-próbák;
PowerShell-szintaxis; Dear ImGui futtatás angol/német/magyar kis képernyős nézeteken.
Nem történt natív REAPER/MA3-, fizikai hangkártya-, újraindításos autostart- vagy
valódi telepítőteszt. Különösen a driver fizikai hibafelismerése a konkrét hardveren
ellenőrizendő; az Audio_IsRunning nem önmagában vett fizikai eszközjelenlét-API.

A Showtool, teljes SWS-eltávolítás, modern GUI, teljes nyelvi projekt, STEM és
Live Rec további fejlesztése nem része ennek a polishnak.

Technikai források:
- https://www.reaper.fm/sdk/reascript/reascripthelp.html#Audio_IsRunning
- https://github.com/cfillion/reaimgui (ReaTeam Extensions / ReaPack terjesztés)
- https://github.com/cfillion/reapack/blob/master/src/main.cpp (_REAPACK_SYNC)
- https://www.reaper.fm/download.php
- https://sws-extension.org/
