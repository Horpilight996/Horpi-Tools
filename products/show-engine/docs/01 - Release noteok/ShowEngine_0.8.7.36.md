# ShowEngine 0.8.7.36

2026-11-24 · Helyi tesztkiadás · Alap: 0.8.7.35.

- A feliratok és hibaüzenetek a nyelvi táblába, az áthelyezett színek és méretek a STYLE-részbe kerültek. A közös vezérlők és az érintett JSFX/ReaPack segédműveletek a saját komponensükben, illetve integrációjukban vannak.
- A profilnézet külön színt használ a betöltött, a kijelölt és a mindkét feltételnek megfelelő sorhoz.
- Az audio Health jelzése megerősített, tartós állapotváltást követ. A rövid kiesés és a bizonytalan minta nem vált azonnal hibajelzésre.
- A Live Songs nézet felső része, dalrácsa, vezérlői és navigációja közös tartalomszélességből számol.

A .36-on belüli rendrakás ellenőrzése mind a 662 meglévő függvényt megtalálta. Az indulási beállítások, a téma értékei, a naptár szövege és a generált REAPER-segédszkriptek egyeztek a rendrakás előtti .36-tal. A profil-, audio- és Live-próbák szimulált környezetben futottak. A natív REAPER-próba és a felhasználói elfogadás még hátravan.
