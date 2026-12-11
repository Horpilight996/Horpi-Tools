# ShowEngine 0.8.6.3 – visszajelzések és Add MIDI Item

Alap: 0.8.6.2. Egy önálló Lua fájl; a korábbi kiadások változatlanok.

## Mentés, profilok és indítás

- Apply/Save a felület rajzolása után, egyszer fut le. A kivétel nem szakítja meg
  a felületet: a hiba a Setupban marad olvasható. Változatlan Control-beállításnál
  nincs újabb FX-keresés; a tartós beállításokból csak az eltérő értékeket írjuk.
- A helyi mentésben talált üres OSC destination blokkolta a validálást és ezzel
  az Apply/Save és Profil mentése műveletet. Az üres érték most 127.0.0.1.
- A szándékosan üres saját OSC-parancs mentés/visszatöltés után is üres marad.
- Profilmentés: LOCAL és SHOW setup együtt, név, infó és automatikus dátum.
  Minden mentés új snapshot; azonos név nem ír felül korábbit. A fájlt visszaolvassuk.
  Betöltés a táblázat sorának Load gombjával, majd Apply/Save. Külön Import nincs.
  A lista fájlrendszer-cache frissítéssel olvas, mentés után azonnal és egyébként
  kétmásodpercenként. A régi LOCAL-only profilok is betölthetők.
- Profilok a szokásos alapszélességen; dátum két sorban, Load látható.
- Startup: a forrásválasztás után is ugyanaz a jelentés, az eredeti eltéréslista
  és a kiválasztott forrás marad látható, ugyanakkora ablakban. A választás gombjai
  inaktívvá válnak. A legutóbb választott exportformátum nem okoz álkonfliktust.

## Health, OSC és About

- Ha nincs aktív Health-eltérés, nincs fejlécikon, zöld pipa sem. A Health továbbra
  is megnyitható az Aboutból. Régiós eltérésekhez látható Accept all és Revoke all.
  Az elfogadott sorok zöldek és visszavonhatók; az elfogadás az RPP-metaadat része.
- Az audioeszköz automatikus bezárásakor, álló lejátszásnál nem villog figyelmeztetés.
  A REAPER ilyen beállításait csak olvassuk. Egyéb eszközvesztés öt másodperc tartós
  hiány után jelez. A beállítások megváltoztatását új SE-indításkor olvassa be.
- OSC: érvényes szerkesztett draftnál egy korábbi szállítási hiba nem jelenik meg
  állandóan. Hibás IP/port vagy MA3 On + mindkét irány Off továbbra is figyelmeztet.
  A Setup bezárása után valódi működési hiba továbbra is jelezhet.
- OSC-táblák alatti gombokon a teljes LOCK/UNLOCK DEFAULT CMD/VARIABLE SETTINGS
  felirat van. Alapszélességen két kompakt rácsra igazított sor; ahol mindkét teljes
  felirat elfér, egy sor. Nincs levágott felirat vagy új exportgomb.
- SE Folder a Help alatt, a rácson. Megnyitás a rajzolás után, Windows útvonallal;
  az alap REAPER resource/Data/ShowEngine könyvtárat nyitja.
- About modulnevek: SE Core engine, Marker engine, MIDI engine, Remote engine.
  A meglévő MIDI JSFX fájlnév kompatibilitás miatt megmarad, a leírása MIDI engine.

## Add MIDI Item

Setup → Show setup: hosszválasztó és REAPER gyorsbillentyű.
Hosszak: 0.25 / 0.5 / 0.75 / 1 / 1.5 / 2 rácsegység.
Lejátszáskor a lejátszófej, egyébként a kurzor helyén, rácshoz igazítva készül.
A kijelölt MIDI control gyermektrackeken, az aktív dalrégión belül működik.
Üres MIDI itemet készít, automatikus hangjegy nélkül. A trigger tartalmát a user
programozza/felveszi. Más tracken, régión kívül vagy régióhatáron túlnyúló hosszal
nem készít itemet. Sikertelen létrehozás visszavonja az új itemeket és visszaállítja
a képernyőfrissítést. Natív action neve: ShowEngine - Add MIDI item.

## Ellenőrzés és határok

59 automatizált működési/tárolási próba: 21 megtartott működés, 16 storage/startup,
9 OSC, 13 új visszajelzési/Add Item próba. Valódi profilfájl mentés/visszatöltés.
Lua 5.4 szintaxis és címkeellenőrzés. 90 Dear ImGui előnézet: 15 nézet × 3 nyelv
× két méret. Ezek szimulált felületpróbák, nem natív REAPER-képernyők.
A változatlan PowerShell OSC-küldő/fogadó saját 127.0.0.1 tesztfolyamatok között
mindkét irányban byte-azonos csomagot továbbított és rendesen leállt. A sandbox
hálózati korlátozásán kívül futott; nem küldött parancsot REAPERnek vagy MA3-nak.
A kanonikus forrásból készült build az ellenőrzött candidate-del byte-azonos.

Natív REAPER + MA3 próba nem történt; a user által tapasztalt fagyás megszűnését
ott kell ellenőrizni. A saját MA3 plugin, Create/Edit/Delete/Version végrehajtás,
peer ACK/heartbeat, tartós dal-ID/sorrendkövetés, teljes globális MA3 number/Pyro
batch és natív XML-import továbbra is külön nyitott feladat. Az OSC fejlécikon
hiánya nem bizonyítja, hogy az MA3 válaszolt. A profil a beállításokat tartalmazza,
nem a teljes show média-/track-/régióállományát. GitHub-művelet nem történt.
