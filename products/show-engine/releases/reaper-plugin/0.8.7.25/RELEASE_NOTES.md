# ShowEngine 0.8.7.25 — Create Version és Songs görgető

Alap: 0.8.7.24 ellenőrzött másolata. Fejlesztői, felhasználói REAPER-próbára átadott kiadás.

- Songs: fix méretű, szélesebb fogantyú; a rejtett tartalommal növekvő, a látható dalsorok mellett függőlegesen középre helyezett út. A lista elején a fogantyú az út tetején van.
- A fogantyú képernyőpozícióján történő egérkezelés elkülönül a görgetett dalszámgomboktól. Húzás közben nem választ számot.
- Create Version: a két fő másolási tábla közös oszlopszélességgel és cellatérközzel készül; a marker-másolás valódi 3×3 név/I/O rács, az ismeretlen típus szükség esetén további cella.
- A MIDI-másolás a közös I/O-gombokat használó oszlopos lista; a neve és a channel/note külön oszlopban van. Az All/None vezérlők egy adat-oszlop szélesek. A Create/Cancel normál szélességű, a két fél közepére igazított gomb marad.
- A Version gyermekablakai a nem látható állapotban is kiegyensúlyozottan záródnak.

Az elfogadott fejléc/óra, a külön HD Split állapotok, a Create/Edit és az üzleti műveletek változatlanok. Az egyszerre egy songform szabály továbbra is halasztott, mindhárom felület felhasználói elfogadásáig.

Ellenőrzés: elkülönített valódi ImGui-keretekben rövid/hosszú görgetési út, a látható fogantyútól végig történő egérhúzás és a mögöttes dalszám-kattintás kizárása; Version táblageometria, marker I/O és All/None kattintások; módosítási kör és kiadási egyezés. REAPER nem indult, projekt/Actions/profil nem módosult. Natív REAPER-működés még nem igazolt.
