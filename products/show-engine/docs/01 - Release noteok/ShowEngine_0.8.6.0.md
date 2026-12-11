# ShowEngine 0.8.6.0 – fejlesztői tesztverzió, 2026-10-12

Alap: 0.8.5.1. Egyetlen önálló Lua fájl; a korábbi GUI és grafikai payload megtartva.

- Windows OSC UDP küldés és fogadás, az SE által automatikusan indított,
  rejtett PowerShell/.NET segédfolyamattal. Nincs külön telepítés vagy kézi szerverindítás.
  A segéd csak UDP-csomagokat továbbít; a bejövő szöveget nem futtatja kódként.
- IP-k és portok szerkeszthetők. Hálózati mezők és kapcsolók LOCAL, a parancsok,
  változónevek és a GMA3 mute a SHOW részei. A korábbi tárolási tulajdonosok megmaradnak.
  Alap: localhost, MA3 8000 / SE 8001; a felhasználó IP-je nincs beégetve.
- MA3 → SE: Go, Stop, Prev, Next, Light marker, dalválasztás régióazonosító alapján.
  A dalválasztás nem indít Playt és nem aktivál GMA3 mute-ot.
- OSC Go előtt GMA3 mute; egyetlen eredeti snapshot. Stop, külső REAPER-stop,
  Live-kilépés, projektváltás, OSC-kikapcsolás és segédfolyamat-hiba után visszaállítás.
- SE → MA3: szerkeszthető /cmd parancssablonok Create/Edit/Delete/Select/Current/Setlist
  eseményekhez. Alapból üresek és inaktívak; MA3 objektumokat az SE nem töröl/létrehoz
  magától. Változók opcionálisan SetGlobalVariable parancsokkal küldhetők.
- CONTROL export: Timecode XML, MIDI Remote XML, OSC Remote XML. Az OSC export
  a kapott OSCData mintát követi; külön MA3-fogadó és SE-célú küldő sor készül.
- Timecode: aktív dalok a kiválasztott setlistből; régióhoz viszonyított MIDI note-on,
  Flash/Temp esetén note-off; a dal timecode kezdete OffsetTCSlot. Csak a kapott
  mintával igazolt SEQ célok; Goto/Load cue-cél és loopolt MIDI külön következő feladat.
- MIDI Remote: Control mapping, explicit 1–16 csatorna / 0–127 note; Note trigger.
  Numerikus MA3 célazonosítók natív importtal még ellenőrizendők.
- Health: régiós eltérések elfogadása/visszavonása; RPP-ben tárolt fingerprint,
  újrajelzés releváns szerkesztés után. Elfogadott szám a Summaryban és a részleteknél.
- Első SHOW/RPP-mentés után első LOCAL fájl létrehozása, ha még nincs mentett LOCAL.
  A meglévő LOCAL nem íródik felül, a SHOW forrásválasztás nem változik meg.

Ellenőrzés: 21 korábbi működési regresszió, 16 tárolási/startup próba,
12 új integrációs eset, 3 XML-próba, valódi kétirányú localhost UDP, 18 Dear ImGui nézet.
Natív REAPER + grandMA3 együttműködés és XML-import még felhasználói próbára vár.

Külön megmaradó munka: a saját MA3 dalobjektum-generáló plugin és makrófolyamat,
tartós dal-ID kiosztás véglegesítése, speciális import/export, MIDI-item beszúrás,
nyelvi véglegesítés a GUI előtt, új GUI, végső manual/telepítő. Ezeket nem jelöljük késznek.
