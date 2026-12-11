# ShowEngine 0.8.7.33

Alap: a 0.8.7.32 ellenőrzött másolata; célzott Customization-kör és a Playback Song end érthető megjelenítése.

- Nyelvválasztó: közös vezérlőmagasság, olvasható nyelvnév és kis zászló. English mellett USA-zászló; nincs teljes mezőre feszített zászló vagy rárajzolt árnyékos felirat. A színpaletta választója változatlan.
- Song display: Standard és Live külön listája, mellette egyetlen, a kiválasztott típust mutató előnézet. A lista a hely kétharmada, az előnézet egyharmada. Az előnézet a Songs meglévő song_context_geometry függvényét használja; nem külön elrendezésszabály.
- Songs grid size: a százalékos méretarány szerepét megnevező közös felirat; a meglévő rampás vezérlő megmarad. Hide inactive songs a kért listás választó, a korábbi értékek megőrzésével. A Standard/Live címsor középre igazított; a csak Live-ra vonatkozó dummy helyek üresek.
- Tooltips: kikerült a Customization táblából, a System Help alá került egysoros húzható választóként. A meglévő SE System-fájlban mentődik, nem profilban; a System Save nem alkalmazza a többi setupoldal függő módosításait. A System-fájl közös írója megőrzi az autostart beállítását és a Tooltips értékét is. A Cancel visszavonja az el nem mentett választást.
- Playback Song end: a rejtjelszerű <<< / >X< / >>> feliratok helyett a kiválasztott művelet neve látszik: Back to start / Stay here / Next song. Húzás közben a felirat az aktuális állást követi. A teljes jelentés a közös nyelvi kulcsokból jön; német és magyar feliratok is bekerültek. Song change továbbra is Stop playback / Keep playing, rövid magyar és német megfelelőkkel.
- A meglévő közös ui_step_choice kapta a háromállású, körfogós kijelzést; nincs párhuzamos slider-implementáció. A többi használó korábbi ágát nem cseréltük új stílusra.

Ellenőrzés: izolált valódi Dear ImGui-keret a felület tényleges cella-/mezőpaddingjével; listák, előnézeti geometria, Standard/Live függetlenség, profile mezők helye; három Song end állapot és húzás/elengedés, német/magyar feliratok; memóriabeli System Save–újraolvasás–Cancel, autostart-megőrzés, profil-/projektírás nélkül. Natív REAPER-próba nem történt; Horpi ellenőrzi.

Elfogadott Control/Marker/Track Roles, óra és Songs-görgető változatlan. A profil mentés/betöltés műveletei, Create/Edit/Version, routing és a delay motorja változatlan. A profilból mostantól kizárólag a Systemre áthelyezett Tooltips marad ki. Nincs valódi REAPER-/Actions-/projektmódosítás tesztcélból, nincs GitHub/Hub Update vagy feltöltés.

Hátra: System/Help/autosave és Start the Engine teljes köre; hotkey-kiosztás profilhordozhatósága; Version külön default; a meglévő további nézet-/funkciólista. A nyelvi központosítás és Excel a végén, modern GUI külön 0.9-es szakasz.
