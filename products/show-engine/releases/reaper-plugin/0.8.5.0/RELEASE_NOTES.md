# 0.8.5.0 – 2026-10-11

- A showadatok és gépi Setup egyértelmű tárolási tulajdonost kaptak. Gépi Setup
  hordozható másolata az RPP-ben; eltéréskor gépi/show választás, később újraválasztható.
- Show setup: Gépi Setup mentése, Setup import/export, indulási jelentés,
  Setup választása. Mentés/export az alkalmazott értékeket használja; import
  előnézeti draft, Cancel eldobja, Save/Apply véglegesíti.
- Új projektváltáskor a show defaultjai külön töltődnek, a Create/Edit mentett
  TC/BPM/Click beállításai is a showhoz tartoznak.
- Indulási jelentés: szerepnevek, routing/Control, timebase/autostretch,
  mappák és start-marker kapcsolatok, közvetlen Setup-hivatkozások.
- Nem-SE régiózott projekt csak külön Átalakítás SE-showvá gombbal alakítható.
  Média és tempó megtartása, ütközésmentes start markerek, Undo és hibavisszaállítás.
- Track/item Time default és autostretch kezelése; SWS-en át projekt Time alap.
  A start marker SE futása alatt követi a régiót. Meglévő item lock megmarad.
- About: Health balra, Help jobbra ugyanabban a sorban.
- MA3 IP megadható és gépi Setupként menthető, OSC kapcsolat továbbra előkészítés.

Showadat tartós mentése továbbra REAPER Ctrl+S. Külön Setup-fájl nem tartalmaz
dalokat, setlistet vagy médiát. Hiányzó SWS, idegen eszközkimenet és tartós
natív marker-lock korlátjai a README-ben és a tesztguide-ban szerepelnek.
