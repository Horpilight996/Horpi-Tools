# 0.8.6.4 – teljes egyeztetett feedback-kör, 2026-10-14

## Indulás és Setup

- Hibamentes indulás közvetlenül a fő GUI-ba vezet. A LOCAL/SHOW eltérés és a konkrét
  indulási problémák továbbra is megnyitják a meglévő jelentést, a kapcsolódó Setupokkal.
- A már ismert frissítés is jelentéssor: ShowEngine esetén a meglévő helyi kiadáslista,
  külső komponenseknél a már rendelkezésre álló verzióeredmény alapján. Ez nem új
  automatikus online ellenőrzés, és ismeretlen verziót nem nevez naprakésznek.
- A jelentésbe nyitott Setup szerkesztése alatt a forrásválasztó nem foglalja el a
  felső területet. A Setup az ablak tényleges maradék magasságából foglal helyet.
  A hibaüzenet korlátozott, görgethető sávban van; nem tolhatja le a Save/Cancel sort.
  Az ablak a munkaterületen belül marad. Save/Cancel után a jelentés újraértékelődik;
  ha a probléma megszűnt és nincs forrásválasztás hátra, a fő GUI indul.
- A Setup fő láblécében csak Save és Cancel maradt. Save alkalmaz és ment, majd bezár;
  Cancel elveti a szerkesztést. A profilos forrásválasztás is elvetődik Cancel esetén.
  Az Edit song és az explicit Control-műveletek meglévő Apply funkciója nem változott.
- Az OSC fejlécjelzés az alkalmazott konfigurációt vizsgálja. A még nem mentett draft
  nem válik működési hibává. A Health és Clean továbbra is az alkalmazott adatokat nézi.
- Hiányzó vagy nem egyértelmű tracknévnél a név javítható, az összes tőle függő mező
  következetesen tiltott. A meglévő track beállításai nem törlődnek ettől.
- MA3 Off/On: a rejtett mezők adatai megmaradnak. A célzott próba valódi mentési
  függvényeken keresztül ellenőrzi a parancsok és track-metaadatok megőrzését.

## Fejléc

- Clean: a korábbi szellem-gomb visszaállítva; nincs kuka.
- SE-logó alapból marad, kattintásra nem nyit külön About/képablakot. Figyelmeztető
  ikonok jelenlétében a logó eltűnik, a cím több helyet kap. A normál About Setup megmarad.
- Live: kontrasztos LIVE jelölés, aktív állapotban a meglévő piros háttér. A fejléc
  azonos gombméretét használja; a felirat saját színével nem olvad a háttérbe.
- OSC: külön kapcsolatjel, kattintásra a GrandMA3 setup nyílik. A konkrét hiba ott
  olvasható, nem a fejléc fölötti tooltipben. Meglévő szerkesztési draftot nem dob el.
- Health: nagyobb háromszög/felkiáltójel a meglévő gombkeretben. Setup: fogazott
  fogaskerék; bezárás: kisebb, rajzolt jel. A globális betűméret/színek/rács nem változott.

## Setlist manager

- A kereső/szűrő a lista alatt, az alsó műveletsor fölött van, megnevezve.
- Az Info preview rámutatáskor nem nyit tooltipet.
- A fölösleges SE-export helyét az Actual copy veszi át; az export az Export nézetben
  marad. A sor Import / Copy actual / Save new / Delete, a régi gombok méretével.
- Copy actual a ténylegesen betöltött setlistet és aktuális sorrendet/verziókat menti
  új rekordként, a meglévő mentési tranzakcióval. Nem a másik kijelölt preview-t másolja,
  nem írja felül az eredetit. Új, külön névvel betöltött setlist lesz belőle.

## Profilok, GrandMA3, Add Item

- A táblában külön LOCAL és SHOW forrássor van a fájlprofilok mellett. SHOW a projekt
  konfigurációját és hordozható helyi másolatát tölti draftba; LOCAL a gép értékeit.
  Hiányzó kulcsoknál a meglévő alapértékek érvényesek. Save aktivál, Cancel elveti.
  A forrássor draftja saját névvel új profilba is menthető.
- A név és infó kapja a rendelkezésre álló hely nagyobb részét; hosszú szöveg több
  sorban látszik. Dátum és Load kompakt. A lap alapszélességű marad, a profilmentés
  szabványos, rövidebb gomb. A felirat Profile info, nem Setup info.
- MA3 Command és Variable táblák azonos három oszlopvonalat használnak. A két alapérték-
  zárológomb egyetlen sorban, a két szélen van. Teljes LOCK/UNLOCK DEFAULT CMD/VARIABLE
  SETTINGS felirattal, két szövegsorral, a meglévő normál gombméretben; nincs két gombsor.
- Add MIDI Item beállítása a korábban kért Control oldalra került, a globális/Auto Patch
  rész alá. Az oldal görgethető, így a hossz és natív gyorsbillentyű elérhető. Az item
  működése a 0863-as: üres MIDI item, kiválasztott Control gyermektrack, aktív régión
  belül, gridhez igazítva, playback/cursor pozíción. Nem új triggerhangjegy-generátor.

## Ellenőrzés és megmaradó határok

66 automatizált működési/tárolási próba (21 + 16 + 9 + 13 megtartott, 7 új), Lua 5.4
szintaxis/címkék, valódi profilfájlok. 120 Dear ImGui nézet: 20 × három nyelv × két
képernyőméret. Külön ellenőrzött a hibás startupban elérhető Save/Cancel, hosszú profilnév,
MA3-zárolók, Control alatti Add Item és hibákkal teli fejléc logó nélkül.
Ezek szimulált API/felületpróbák. Natív REAPER és MA3 próba nem történt, ezért a teljes
base-funkciók új, natív végigtesztelését nem állítjuk késznek. A szellem natív fontmegjelenése
is a tényleges REAPER környezetben ellenőrizhető; a korábbi emoji-gomb kódja állt vissza.

A Setup főmenü új sorrendjére nincs lezárt döntés: nem rendeztük át önkényesen.
Az automatikus SE-indulás és az audio/MIDI késleltetés új ötletei nem részei ennek a
javításnak. A saját MA3 plugin, Create/Edit/Delete/Version végrehajtás, peer ACK,
tartós song-ID/sorrendkövetés és a korábbi további exporttervek továbbra is nyitottak.
A profil konfigurációs snapshot, nem a média és minden track/régió másolata.
