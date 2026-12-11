# 0.8.6.6 — célzott REAPER-próba

A korábbi verzió helyett a 02 - Code új Luáját töltsd be. A kód nem lett
natív REAPER-ben végigtesztelve; az alábbi körrel ellenőrizhetők a javítások.
A régi kiadás és eredeti feedback megmaradt.

1. **Fejléc:** alap, Live és hibás állapot. O1/H2/S2, szellem és négyzetes Live;
   a cím/ikonméret állandó, a Live képe változtat színt. Saját kijelzőn láthatók-e?
2. **Save/nézetek:** módosítás → Save, a Setup nyitva marad. Újabb mentetlen
   módosítás → Cancel. Újranyitás fő GUI-ból Show setup, Manager/Exportból Folders.
3. **Roles/Control:** kért sorrend és Stem név. Lent Pyro I/O; csak a kijelölt
   tartomány változzon Apply-ra. A MIDI-item hossza/hotkey a globális eszközök alatt.
   Kijelölt Control sávon lejátszás közben minden hosszra egy note-os item jöjjön létre.
4. **Playback/Show/MA3/Customization:** kompakt vezérlők; HD Split olvasható lista;
   BPM `120`, `120.5`, `120.75`; Variables irány nélkül, OSC-hiba alul; csoportcímek.
5. **Profiles és dátum:** egész sor kijelölése, Load, majd szükség szerint Save.
   Hosszú név/info ne fedje egymást; dátum/idő két sor. Minden naptárnál próbáld:
   év, év+hó, hó, hó+nap és teljes dátum. Február 29., április 31. ne keveredjen.
6. **Health:** normál idle, lejátszás, majd hangkártya kihúzása. Öt másodperc
   után mi jelenik meg? Visszadugás után stabil helyreállás kell, villogás nélkül.
7. **About:** SE hotkey beállítása és futtatás. Autostart On → Save → REAPER
   bezárás/újraindítás. Egyetlen SE induljon. Off → Save → újraindítás: ne induljon.
   A meglévő más startup-műveletek működése maradjon meg.
8. **Update:** Check update után csak ténylegesen új komponens legyen frissíthető.
   ReaImGui → ReaPack; REAPER/SWS → valódi telepítő. Telepítés előtt mentsd a show-t.
   SE-frissítés most helyi release-katalógussal használható, távoli katalógus még nincs.

Az indulási jelentést és a nem érintett dal-/setlist-/OSC-működést nem terveztük újra.
Új hibánál képpel és a műveletsorral lehet különválasztani a felületet a működéstől.
