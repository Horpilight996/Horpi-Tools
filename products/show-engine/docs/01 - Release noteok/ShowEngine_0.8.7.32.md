# ShowEngine 0.8.7.32

Alap: a 0.8.7.31 ellenőrzött másolata. Célzott Playback-kör a legutóbbi Roles-rácspontosítással.

- Marker: a Global Add marker hotkey változatlan szélességgel a két hotkey-oszlop közepére került.
- Control: az alsó második mező a felső Status alatt kezdődik; az első azonos szélességgel egy oszloppal balrább. A MIDI Length és Hotkey ugyanilyen széles, címük középre igazított, az Add MIDI item balra marad.
- Playback: a Setlist / navigáció / mutes hozzáférések ismét listák. A Song change egysoros húzható vezérlő; Song end 1,5 sor magas, sorrendje <<< / >X< / >>>. Mindkettő a meglévő közös vezérlőt használja.
- Delay: aktív/passzív gomb és a meglévő közös számításból származó ms-érték. Beírt érték Custom; a mező törlése Auto módra áll vissza. A késleltetés motorja és a mentési szabályok változatlanok.
- A közös vezérlő teljes cellaszélességét a tényleges kirajzolt méretből számolja a felirat illesztéséhez.

Ellenőrzés: izolált, valódi Dear ImGui-keretben mért mezőszélek/közepek/méretek, Playback-vezérlők és delay mezőbekötés rendben. Natív REAPER-próba nem történt; azt Horpi végzi. Az offline 20 ms-os tesztadat nem a felhasználó eszközének mérése.

Változatlan: startup, profilok és tárolás, óra, Songs-görgető, Track Roles, Create/Edit/Version, SWS-függőségek. Nincs Hub/GitHub feltöltés vagy Update.

Nyitott marad: Version külön default; a három songform kizárólagossága továbbra is halasztott; a további setup/funkció-polish a meglévő terv szerint folytatódik. Nyelvi központosítás a végén, modern GUI külön 0.9-es szakasz.
