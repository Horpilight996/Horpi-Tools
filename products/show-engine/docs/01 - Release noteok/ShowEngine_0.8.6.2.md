# ShowEngine 0.8.6.2 – visszajelzések javítása, 2026-10-13

Alap: 0.8.6.1. A kiadott korábbi fájlok változatlanok. Egy önálló Lua fájl.

## A most jelzett eltérések

- Startup: a LOCAL/SHOW választás és a jelentés ugyanabban az ablakban egyszerre
  látszik. A forrás kiválasztásáig az indítás és a Setup-linkek inaktívak.
- LOCAL/SHOW eltérés: táblázat mutatja a különböző beállításokat és mindkét értéket.
  A megszűnt bind/return IP-k, a profil leíró metaadatai és a legutóbbi inputfájl
  cache-e nem indokolnak eltérés-választást. A régi üres MA3 destination az új
  localhost alapértékkel azonosnak számít. Valódi eltérést nem rejtünk el.
  A felhasználó konkrét korábbi RPP/LOCAL állományai nem voltak natívan vizsgálva;
  az új táblázatból ellenőrizhető a további figyelmeztetés valódi oka.
- Jelentés: másodpercenként frissül. Recheck és Apply defaults gomb nincs benne.
  Indításkor nincs automatikus defaults-javítás. A nem-SE show explicit átalakítása
  a Show setup oldalra került; a jelentés önmagában nem alakít át projektet.
- Health: elfogadás/visszavonás gombok a checkbox helyén. Elfogadott sor zöld
  szöveget és zöld hátteret kap, kikerül az aktív hibaszámból. Az RPP-metaadat
  visszaolvasása ellenőrzi a mentést. Releváns változás újra hibát eredményez.
- Destination IP/port preview visszaállítva: 127.0.0.1 / 8001 / 8000 mezőhint.
- OSC CMD és variable feloldás: a markernevek meglévő Zárolva/Feloldva gombmintája,
  lent, a két tábla után. Nincs új checkbox a címsorban.
- Beépített SE komponensek aktuális/zöld állapotúak, nem szürke ismeretlenek.
  Ez a csomagba épített komponensekre vonatkozik, nem külső frissítési bizonyíték.
- About: Health balra és Help jobbra, a verziópanel rácsához igazítva.
  Külön SE mappa gomb. A LOCAL mentési/import részek átkerültek a Profilok fülre.
- Profilok az About előtt: fájlokból olvasott táblázat profilnév / setup infó /
  mentési dátum / Betöltés oszlopokkal. Név és infó mezők, Profil mentése és Import.
  Automatikus dátum; minden mentés új fájl, azonos profilnevek nem írják felül egymást.
  A Betöltés csak LOCAL mezőket tölt draftba; az Alkalmaz/Mentés aktiválja.
  A korábbi setup.se-setup is betölthető a listából. Hibás fájl nem aktiválható.
- SE adatgyökér: REAPER resource / Data / ShowEngine. Profiles: profilfájlok;
  Setlists: alap SE-setlist exportkönyvtár; Exports: más alap exportok.
  A meglévő explicit user exportútvonalak változatlanok. A show aktív setlist
  könyvtárának RPP-metaadatai továbbra is az RPP-ben maradnak; nem költöztetjük át.
- GrandMA3 Off elrejti a GMA3 mute oszlopot és a Control MA3 object/number/key
  mezőit, a globális MA3 mezőkkel együtt. Az elmentett trackadatok nem törlődnek.
- OSC-figyelmeztetés a még nem alkalmazott draftot is ellenőrzi: master On + mindkét
  irány Off, hibás IP/port, illetve működési hiba. Csak fejléc és tooltip, nincs
  új OSC Health-sor. A tooltip a letiltott irányokat és a hibás mezőket külön megnevezi.
- A korábbi egyeztetés szerinti $songseqenceinfo változónév megmarad; a 0861-ben
  engedély nélkül kijavított helyesírás nem válik új plugin-szerződéssé.

## Korábbi tervek ellenőrzése és megmaradó feladatok

Átnézett helyi dokumentumok: aktuális átadás (0851/0860/0861), Setup fejlesztési
base, 0817 funkcióaudit, Health könyvjelző, a jelen beszélgetés későbbi döntései.
Régebbi 084x tervet a későbbi LOCAL/SHOW és egyablakos startup döntés felülírja.
A most felsorolt 13 pont javítását nem keverjük össze az összes SE-funkció készültségével.

- A saját MA3 plugin és kétirányú automatikus Create/Edit/Delete/Version továbbra
  sincs kész. A táblában szereplő alap pluginhívás nem telepített MA3 plugin.
- A szabályos, de elérhetetlen/rossz destination IP nem felismerhető pusztán a
  helyi UDP-socket állapotából. Valós MA3 heartbeat/ACK még megírandó a pluginhoz.
  A fejléc ikon hiánya nem jelenti azt, hogy az MA3 válaszolt.
- A Control globális MA3 number-from/step és a Pyro batch elemei továbbra is
  előkészített/korlátozott mezők; nem teljes kész globális végrehajtás.
- MA3 Timecode/MIDI/OSC exportok natív importja, külön gépes OSC-próba és tartós
  dal-ID / MA3 sorrendkövetés még ellenőrzendő/megírandó.
- Speciális import/export, MIDI-item beszúrás, végleges nyelv, későbbi új GUI,
  dokumentáció/telepítő és többtermékes terjesztés megmaradó külön csomagok.

## Ellenőrzések

Lua 5.4 szintaxis; 21 megtartott működési regresszió; 16 tárolási/startup próba;
9 megtartott OSC/alapérték próba; 7 új célzott visszajelzési próba, valódi profilfájl-
mentéssel/visszatöltéssel. 78 Dear ImGui előnézet (13 nézet × 3 nyelv × normál/kis
font16), master MA3 On/Off, draft OSC warning, zöld elfogadás, startup diff és profiltábla.
Ez automatizált/szimulált ellenőrzés; natív REAPER + MA3 próba nem történt.
