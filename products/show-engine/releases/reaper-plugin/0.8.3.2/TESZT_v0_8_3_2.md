# 0.8.3.2 – célzott visszaellenőrzés

A korábbi kód változatlan; az új Lua a 02 - Code mappában. A négy jelzett hibát javítja, a többi felület elrendezése megmaradt.

1. **Control belépés:** maradjon kezelhető az ablak. Az FX-ek első olvasása néhány képkockára Reading FX jelzést adhat; több sávnál fokozatosan telik meg. Note/Channel egész számok, meglévő adatok megtartva. Natív FX-módosítás/Undo után fokozatos frissülés. Függő szerkesztések megmaradnak. Fix és batch működés az előző guide szerint; FX scan limit esetén nincs automatikus lánctörlés.
2. **Track MIDI:** az engedélyezett MIDI-kimenet jelenjen meg a listában. Az új REAPER Preferences állapot legfeljebb körülbelül egy másodperc alatt frissül. Tiltott/hiányzó eszköz továbbra nem választás.
3. **Hotkey:** Set key nyissa meg a REAPER saját hozzárendelő ablakát; a meglévő Scripts mappa miatt ne álljon le. Beállított billentyű Setup bezárása után a megfelelő markert szúrja be, másik projektet ne érintsen.
4. **Marker default:** új show/érintett alapértékek esetén a 0831 feedback képe szerinti kilenc picker-szín legyen az alap. Már mentett egyedi színeket nem állít át.

Belső ellenőrzések helyettesített API-val sikeresek. A natív Control-fagyás megszűnését és a fizikai MIDI/hotkey működést még nem állítjuk igazoltnak.
