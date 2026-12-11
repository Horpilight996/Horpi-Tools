# 0.8.6.8

- Live: keretes, fehér; Live állapotban a keret és a jel piros, a gomb háttere marad kék.
- Health: a jóváhagyott pajzs/sztetoszkóp motívum keret nélkül, a jel sárga/piros
  az eredeti status_level szabály szerint. A hibajelzés gombháttere nem vált pirosra.
- Setup: külön keret nélküli fogaskerék; fehér, nyitott Setupban türkizkék.
- A három motívum natív, egyszínű vonalrajz. A korábbi képekbe égetett türkiz
  szín és négyzetkeret nem kerül kirajzolásra. Nincs új képgenerálás, új függőség
  vagy nagy képfájl. A Clean szellem és az OSC-kép megmaradt.
- Meglévő fejlécgombméret (26×26), térköz (6 px) és kattintási működés megmaradt.
- Control: a MA3 Object/Number/Key oszlopok és globális mezők nem tűnnek el,
  ha a GrandMA3 ki van kapcsolva; ilyenkor szürkített, nem szerkeszthető mezők.
  A széles csatornatáblában a jobb oldali oszlopokat vízszintes görgetéssel lehet elérni.
  A csatornasori Pyro kitölti saját celláját. A patch/global/MIDI-rész megmaradt.
- MA3 Variables: első oszlop a felső rács egy oszlopa, második két oszlopnyi;
  saját függőleges görgetés. Magassága egész mezősorokhoz igazított.
- MA3 lock: a felső kapcsolók háromoszlopos rácsának gombmérete. Commands/Variables
  oszlopcím alatt rövid Lock/Unlock; nincs fél oldalszélességű vagy kétsoros gomb.
- About: egy közös Start ShowEngine blokkban, egymás mellett a Hotkey és a
  With REAPER kapcsoló, a meglévő háromoszlopos rácson.

Ellenőrzés: Lua 5.4 szintaxis; célzott Dear ImGui nézetek 13/16 px betűvel,
16 px mellett angol/német/magyar; valódi ImGui egér down/up események a fejlécen;
állapotszínek és gombhátterek függetlensége; Control-mezők elérhetősége MA3 nélkül;
About közös vezérlősor és MA3-gombméretek. A kirajzolt képeket is megvizsgáltuk.

Natív REAPER-próba nem történt. A belső próba helyettesített REAPER-függvényekkel
futott; a valós gépen látható eredmény és a korábbi fagyás megszűnése nincs igazolva.
Ez a kör nem módosítja a kilépési, SWS-, autostart- vagy updater-működést.
