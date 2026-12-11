# ShowEngine 0.6.4 – javítás és próba

Alap: 0.6.3, korábbi kiadások változatlanok. 2026-10-02.

## Elkészült

Load végrehajtása a mezők feldolgozása után történik. A régi aktív szövegmező nem írhatja vissza a korábbi adatokat a frissen betöltött listába ugyanabban a képkockában. Betöltés, sikeres mentés és külső újratöltés új szerkesztőazonosítót kap; a normál gépelés azonosítója változatlan. A Save/Update kattintáskor rögzített cél kerül feldolgozásra, hibakezeléssel.

Kijelölés csak előnézet. Load a kijelölt listát betölti. Update mindig a betöltött lista rekordját frissíti (Horpi ezt külön megerősítette). Save New új rekordot készít az aktuális összeállításból és alsó mezőkből, majd azt teszi betöltött céllá. Egy másik lista kijelölése önmagában nem vált Update-célt.

Üres Info előnézete: No info / Keine Info / Nincs infó. Clean fejlécikon csak akkor látható, ha a projekt pinállapota eltér a Clean által helyreállított állapottól. A már elfogadott Clean művelet változatlan; a Health ikon továbbra is mindig látható.

## Elsődleges REAPER-próba

A 0.6.4 teljes Lua-t külön mentett teszt-RPP-ben futtasd; két ShowEngine-példány ne fusson ugyanarra a projektre. A korábbi mentett setlisteket olvassa, nincs adatátalakítás.

1. Legyen A, B, C mentett lista külön névvel és Infóval. Load A, majd kattints C-re Load nélkül. Fent C, lent A és az Update célja A maradjon.
2. A nevének/Infójának módosítása után Update. Csak A változzon. C-re kattintás ne állítsa vissza az alsó adatokat. Load A ismét ugyanazt a módosított adatot adja.
3. A névmezőbe gépelés után közvetlenül Load B. A régi szerkesztett név ne írja felül B betöltött nevét sem ebben, sem a következő képkockában. Ismételd meg Info, helyszín és dátum mezőből.
4. Az alsó nevet írd át D-re, Save New: négy lista legyen, D legyen betöltve. C kijelölése után D Infóját Update: D frissüljön, C maradjon változatlan. RPP mentés és újranyitás után is ez az állapot látszódjon.
5. Üres vagy hibás név/helyszín/dátum piros jelzést kapjon, ne módosítsa a mentett rekordot. Üres Info menthető és a felső előnézetben Nincs infó legyen.
6. Clean után ikonja tűnjön el. A pinállapot szándékos eltérítése után jelenjen meg; kattintás állítsa vissza és rejtse el. Health ikon mindkét állapotban látható maradjon.
7. Próbáld a korábban elfogadott Songs / Edit Setlist / Clean működést és a három nyelvet. Az elrendezés maradjon az elfogadott 0.6.3-é.

## Ellenőrzések és korlátok

Lua szintaxis és kulcsellenőrzés; hét Manager/Health, huszonegy korábbi regressziós, hat 0.6.3 és négy új 0.6.4 próbacsoportra sikeres szimuláció. A régi aktív mezőből Load közbeni visszaírást modellező új próba 0.6.3-on elbukik, 0.6.4-en átmegy. Háromlistás műveletsor, szerkesztőazonosítók és Clean feltétel külön tesztelve. Manager és főnézet három nyelven Dear ImGui-val renderelve; magyar képek megtekintve.

A felhasználó pontos kattintássora és RPP-je nem áll rendelkezésre. A reprodukált kockázat javítva, de nem bizonyított, hogy az eredeti jelenség minden oka ugyanaz volt. Natív REAPER-futtatás és valódi RPP újranyitás nem történt; a fenti próba szükséges.

A régióhatár-Health és Load-ikon öt változata következő tervezési feladat, nincs kész új diagnosztika vagy beillesztett új ikon ebben a kiadásban.
