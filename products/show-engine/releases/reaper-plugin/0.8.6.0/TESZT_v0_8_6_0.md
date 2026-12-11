# 0.8.6.0 – rövid próba és MA3 / OSC útmutató

## Indítás

A 02 - Code mappa ShowEngine_by_Horpi_v0_8_6_0.lua fájlját töltsd be REAPERben.
Az első próbához legyen megnyitva egy másolat a showból. Az OSC alapból ki van kapcsolva.

## Ugyanazon a gépen

SE Setup / GrandMA3:

| Mező | Localhost példa | Hálózati példa |
|---|---|---|
| MA3 IP | 127.0.0.1 | a saját géped aktuális IPv4-címe |
| SE bind IP | 127.0.0.1 | ugyanaz az aktuális IPv4-cím |
| SE return IP / MA3 destination | 127.0.0.1 | ugyanaz az aktuális IPv4-cím |
| OSC-kimeneti port | 8000 | 8000 |
| OSC-bemeneti port | 8001 | 8001 |

A te IP-d, más gépé és más show hálózata eltérhet: ezek LOCAL mezők.
Ha a MA3 Interface választója nem kínál loopbacket, a hálózati példát használd.
Külön pultnál MA3 IP = pult címe; bind/return IP = REAPER-gép címe.
Maskot, gatewayt és Windows hálózati beállítást az SE nem módosít.

Mentés/Alkalmazás után GrandMA3 + Send OSC + Receive OSC bekapcsolható.
Az OSC: READY azt jelenti, hogy az SE helyi UDP-segédje működik; nem igazolja,
hogy az MA3 válaszol. Hibás IP/portnál vagy foglalt portnál hiba jelenik meg.
Hiba után javítsd a beállítást, vagy kapcsold ki, majd vissza a GrandMA3 kapcsolót.

MA3 In & Out / OSC:

1. Válaszd ki a megfelelő Interface-t; engedélyezd az Inputot és Outputot.
2. Az SE Setup export gombjával készíts OSC XML-t; importáld a megfelelő MA3 sorokba.
3. A fogadó sor portja 8000, Receive Command = Yes.
4. A küldő sor portja 8001, Destination IP = SE return IP, Send Command = Yes.
5. Prefix üres, UDP. A globális Interface és Input/Output kapcsolók nem soradatok;
   ezeket a sorimport után is külön be kell állítani.

## MA3 → SE tesztmakrók

Az alábbiakban a 2 a küldő OSC-sor száma; importhelytől függően cseréld ki.
A Go és Stop valóban vezérli a REAPER lejátszását; először álló próbaprojektben használd.

```text
SendOSC 2 "/showengine/song/select,i,1"
SendOSC 2 "/showengine/go,i,1"
SendOSC 2 "/showengine/stop,i,1"
SendOSC 2 "/showengine/song/previous,i,1"
SendOSC 2 "/showengine/song/next,i,1"
SendOSC 2 "/showengine/marker/light,i,1"
```

A Select sor Active kapcsolója legyen Be. Az 1 itt a REAPER dalrégió azonosítója,
nem a setlistbeli sorszám. Prev/Next az aktív dalsorrendet követi, a két végén nem ugrik körbe.
Select/Prev/Next nem indít Playt. Go előtt a Tracks/GMA3 mute oszlopban adj meg presetet;
Stop után ellenőrizd az eredeti némítások visszaállását. Ugyanezt külső REAPER Stop,
OSC-kikapcsolás és projektváltás után is próbáld ki.

## SE → MA3

A parancs mezőbe MA3-parancs kerül, például a Select sorba `Go+ Macro 1`.
Active + Send OSC kell hozzá. Az SE a /cmd címen szövegként továbbítja.
Automatikus Create/Edit/Delete kapcsolók csak a showhoz illő parancs megadása után használandók.
A saját dalobjektum-generáló MA3 plugin még nincs ebbe a verzióba beépítve.

Sablonokban elérhető: `{id}`, `{name}`, `{bpm}`, `{info}`, `{duration}`, `{tc}`.
Setlist esetén `{setlist}` = aktív régióazonosítók vesszővel elválasztva.
A helyettesített értékek idézőjeles szövegek. Ismeretlen mező parancshibát jelez,
és nem vonja vissza a már sikerült SE-dalszerkesztést.

A változósorok Active kapcsolója opcionális: a változónév eleji `$` elhagyható.
Aktív sornál SetGlobalVariable útján a név/BPM/Info/aktuális dal/időtartam/TC-kezdés
kerül a megadott MA3 globális változóba. Változónév: betűvel vagy aláhúzással kezdődő,
betűket, számokat és aláhúzást tartalmazó név.

## CONTROL / XML export

Control Setupban a mentett MA3 Object / Number / Key és a MIDI mapper csatorna/note
adja a megfeleltetést. Az All/0 csatorna nem elég: állíts konkrét 1–16 csatornát.
Az exportkönyvtárak a már meglévő Folders / MA3 TC, MIDI, OSC mezők.

- MIDI Remote: kontrollsávok megfeleltetése, Note trigger; önmagában nem hoz létre sequence-t.
- Timecode: kiválasztott setlist aktív dalai és verziói; MIDI hangjegyekből események.
  Az események dalrelatív idejét és az OffsetTCSlotot külön kezeli. Flash/Temp elengedést is exportál.
  Első körben SEQ célokat használj; Goto/Load cue-cél és loopolt/határt átlépő MIDI még nem támogatott.
- OSC Remote: két kapcsolati sor; a konkrét makróparancs nem az OSC-tábla külön oszlopa.

Natív importpróba: először egyetlen SEQ/Flash kontrollal exportálj. MA3-ban nézd meg a célobjektumot,
a slotot, kezdő-offsetet, nyomás és elengedés időpontját. A saját exportsablon DataVersionje
2.5.0.3; a kész XML-ek MA3 2.5.1.0 natív importja még nincs igazolva.

## Health / LOCAL

A Health régiós részleteinél kipipálható egy szándékos eltérés; visszavonás ugyanott.
Ctrl+S után RPP-ben megmarad. Próbáld ki újraindítással, majd érintett itemhossz,
forrás/take, MIDI-tartalom vagy régióhatár szerkesztésével: újra kell jeleznie.
Más dal szerkesztése és MIDI note selection nem törli az elfogadást.

LOCAL nélkül a SHOW/RPP következő tényleges mentése létrehozza a gépi Setup-fájlt;
a háttérfigyelő legfeljebb kb. 2 másodperc késéssel veszi észre. Létező LOCAL-t nem ír felül.
Az RPP mentésének észlelését REAPERben is ellenőrizni kell; a működési próbák API-helyettesítőkkel készültek.

## Elsődleges MA3 dokumentáció

- [OSC és /cmd](https://help.malighting.com/grandMA3/2.5/HTML/remote_inputs_osc.html)
- [SendOSC](https://help.malighting.com/grandMA3/2.5/HTML/keyword_sendosc.html)
- [SetGlobalVariable](https://help.malighting.com/grandMA3/2.5/HTML/keyword_setglobalvariable.html)

Ellenőrzött helyben: Lua szintaxis, regressziók, XML-szerkezet, localhost UDP küldés/fogadás,
desktop és font16/kisebb képernyős nézet. Natív REAPER/MA3 próbát nem állítunk elvégzettnek.
