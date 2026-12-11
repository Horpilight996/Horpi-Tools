# ShowEngine 0.8.7.24 – független HD Split és megfogható, alkalmazkodó fogantyú

Alap: 0.8.7.23 ellenőrzött másolata. Új funkció/sablon/óra/elrendezési rendszer nem készült.

## HD Split

A közös SONG_FORM.split skalár érték miatt az egymás mellett nyitott Create és Edit ugyanazt az értéket mutatta/módosította. Most a meglévő állapotgazda három független mezőt tárol: split.ns / split.es / split.version. A közös GUI-rajzolás megmarad, kizárólag a megfelelő ablak értékét olvassa/írja.

Ez az importválasztásra, alaphelyzetbe állításra, timecode-felismerésre és tényleges alkalmazásra is érvényes. A song_effective_import_selection a split módot explicit paraméterként kapja, nincs rejtett globális fallback. Create inicializálás csak ns-t, Edit csak es-t, új Version csak version-t állítja alapra. HD-fájl kiválasztásakor a CREATE_SPLIT_MODE default is csak az import célablakát inicializálja. A kapcsolt HD/TC import állapotát és tooltipjét Create és Edit egyaránt saját választásából képezi. A Version nagy táblái nem lettek újratervezve; csak saját split értékükre kötődnek.

## Görgető

A régi rajz húzás közben az új célpozíciót már ugyanabban a frame-ben mutatta, miközben az InvisibleButton még a korábbi helyen volt. Natív egéreseményes ImGui-próbában 30 pixel rajz/hit eltérés reprodukálható. Most a fogantyú grafikája közvetlenül az InvisibleButton tényleges GetItemRectMin/Max téglalapjából készül. A scroll cél beállítása nem rajzol előre másik helyre; a következő natív frame-ben együtt mozog a fogási terület és az ábra.

A felhasználó pontosította: „egy sor” = egy további, rejtett dalsor, nem összesen egy dalsor a listában. Ezért a fogantyú útja a tényleges rejtett pixelhossz és a viewportban elérhető út kisebbike. Egy sor rejtett tartalomnál az út rövid; sok tartalomnál legfeljebb a viewport útját használja. A kis fogantyú mérete, a főablak, a látható dalsorok, a szakaszközök és az egérgörgő saját natív működése változatlan. A Dummy extent-fix megmarad.

## Ellenőrzés

Célzott izolált valódi ImGui-próbák, backend/OS-ablak/GPU/REAPER nélkül:
- Create és Edit valódi rendererei három frame-ben: közös rács/lábléc és inputmagasság továbbra is rendben.
- Tényleges közös song_header_fields callbackek külön ns/es/version értékekkel; másik ablak állása változatlan. Külön Edit/Version megnyitás és HD-import alaphelyzet csak a célértéket módosítja.
- Importképzés három explicit móddal; a tényleges Edit Apply út a saját módot kapja a preflightig, ahol a teszt módosítás nélkül megáll.
- Valós ImGui egér-kattintás/húzás egy és sok rejtett tartalom mellett: a .23 eltérése reprodukált; .24-ben a rajz és a natív fogási téglalap minden vizsgált frame-ben egyezik, a látható fogantyúra kattintás aktiválja a húzást, a natív tartalom görgetődik. A rövid rejtett tartalom rövid utat kap.

A REAPER saját beépülőjében a próbát Horpi végzi; a fenti eredmény nem teljes REAPER-tanúsítás. Az „egyszerre csak egy Create/Edit/Version ablak” szabály továbbra sincs bekapcsolva, csak mindhárom felület későbbi elfogadása után jöhet. Óra, Live ikon, közös ablakméret, profilok és egyéb setupok változatlanok. REAPER nem indult, felhasználói projekt/profil nem módosult, Hub/feltöltés nem történt. Candidate és kiadott Lua azonos, .23 változatlan.
