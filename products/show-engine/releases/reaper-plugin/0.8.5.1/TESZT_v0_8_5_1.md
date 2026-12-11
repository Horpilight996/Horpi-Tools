# 0.8.5.1 – rövid javítási próba

A SHOW-mentést és a report hibafelismerését már elfogadtad; nem kell az egész
korábbi tesztkört megismételni. Egyszerre egy SE példány fusson.

1. Induláskor csak egy indulási ablak legyen. Mentett LOCAL nélkül az eltérés
   SHOW ↔ DEFAULT SETTINGS, mentett LOCAL mellett LOCAL ↔ SHOW. Egyezéskor
   nincs választókérdés. Választás után ugyanott jelenjen meg a report.
2. A report Setup gombja ugyanebben az ablakban nyissa a szükséges beállítást.
   Save/Cancel után vissza a reporthoz; a fő SE csak ShowEngine indítása után.
3. Show setupban ne legyen report/választó/tárolási gombsor. Aboutban
   LOCAL Setup alatt csak Save és Import legyen, külön Export nélkül.
4. LOCAL módosítás → Apply → About LOCAL Save. A fájl a REAPER resource
   Data/ShowEngine/setup.se-setup alatt legyen. Újraindításkor már LOCAL
   legyen az összehasonlítás másik forrása.
5. LOCAL fájl Importja draftot töltsön; Cancel ne módosítsa az alkalmazott
   állapotot. Ismételt Import + Apply fogadja el. A SHOW saját adatai maradjanak.
6. A megszokott régiómozgatás változatlan; nincs új háttér-marker-követés.
   Nem-SE átalakítást külön tesztmásolaton próbálhatsz: külön gombbal
   start marker a régióelejére, média/tempo/meglévő cue megtartásával.

LOCAL Save a már alkalmazott LOCAL értékeket menti. SHOW tartós mentése Ctrl+S.
Natív REAPER 7.82 próba az asszisztens oldalán nem történt.
