# ShowEngine 0.8.6.1 – mit és hogyan próbálj ki

## 1. A felület

Az új önálló Lua fájlt indítsd REAPERből, majd Setup → GrandMA3.
A három kapcsoló alatt csak Destination IP / OSC in port / OSC out port szerepel.
Alap: 127.0.0.1 / 8001 / 8000. Ugyanazon a gépen maradhat localhost;
másik gép vagy pult esetén annak MA3-címét írd a Destination mezőbe.
Nincs külön saját IP, Timecode slot vagy exportgomb ezen az oldalon.

A parancsok és változók külön görgethető táblában vannak. A hosszú mezőket
egérrel rámutatva tooltipben teljesen elolvashatod.

## 2. Zárolás / felülírás

Alapból a két felülírás kapcsoló ki van kapcsolva. Feloldva szerkesztheted
a kimenő parancsokat, illetve külön a változóneveket. A bejövő címek mindig fixek.
Lezáráskor újra az alapértékek érvényesülnek; a saját beírások nem törlődnek.
Save / Apply után újranyitva is maradjon meg a választás. Üres saját kimenő
parancsmezővel az adott kimenő esemény kikapcsolható, amikor a felülírás aktív.

## 3. Már működő MA → SE fogadás

MA3 OSC-küldő sor: az SE-gép címe és a fent megadott OSC in port (alap 8001).
SE-ben GrandMA3 és OSC in bekapcsolva. Példák a megfelelő MA3 OSC-sor sorszámával:

    SendOSC 2 "/showengine/go,i,1"
    SendOSC 2 "/showengine/stop,i,1"
    SendOSC 2 "/showengine/song/previous,i,1"
    SendOSC 2 "/showengine/song/next,i,1"
    SendOSC 2 "/showengine/marker/light,i,1"
    SendOSC 2 "/showengine/song/select,i,2"

Az utolsó 2 a REAPER-régió azonosítója, nem a dal sorszáma. Választás nem indít Playt.
Go a GMA3 mute presetet alkalmazza; Stop visszaállítja a tényleges korábbi mute állapotot.

## 4. SE → MA változók / saját parancs

MA3-ban Enable Input, a megfelelő Interface és az OSC-fogadó sor Receive Command
beállítása szükséges; annak portja legyen az SE OSC out port (alap 8000).
SE-ben GrandMA3 és OSC out legyen bekapcsolva.

A ShowEngine saját MA3 pluginja még nincs ebben a release-ben: az alap
Plugin "ShowEngine" "CREATE" / "EDIT" / stb. események hozzá készített interfészek.
Ezért ezekből ne várj még MA3 objektum-létrehozást vagy rendezést.
Egy kipróbált saját parancsot a felülírást bekapcsolva adhatsz meg.
Például létező tesztmakró esetén Select song → Go+ Macro 1; normál dalválasztáskor
ezt küldi az SE. Csak olyan tesztmakróval próbáld, amelynek ismered a hatását.

Az elküldött változónevek alapból:

| Adat | MA3 globális változó |
|---|---|
| Dal régióazonosítója | $songid |
| Név | $songname |
| BPM | $songbpm |
| Infó | $songsequenceinfo |
| Verzió száma | $songversion |
| Verzióinfó | $songversioninfo |
| Aktuális dal neve | $actualsong |
| Hossz másodpercben | $songduration |
| Timecode-kezdés | $songtimecodestart |
| Betöltött setlist neve | $setlistname |
| Aktív dalok sorrendje, régió-ID lista | $setlistorder |

## 5. OSC-export és fejléc

A meglévő CONTROL → MA3 OSC exportfelületen készítsd az XML-t.
Az exporthoz nem kell külön visszirányú IP-t megadni: az SE meghatározza a saját címet.
Az importált MA3-sorok és a globális MA3 Interface / Enable Input / Enable Output
beállításai natív próbát igényelnek.

GrandMA3 bekapcsolva, mindkét OSC-irány kikapcsolva: piros OSC-jelzés a fejlécben.
Kapcsolati hiba esetén is itt jelenik meg; a részletek tooltipben olvashatók.
A jelzés hiánya nem igazolja, hogy az MA3 plugin telepítve van vagy válaszol.

## Hátralévő munka

A Create/Edit/Delete/Version MA → SE címek a táblában előkészített címek;
jelenleg nem módosítanak projektet. A saját MA3 plugin, a kétirányú automatikus
dalkezelés, a tartós dal-ID és az MA3 oldali sorrendkövetés még megírandó.
