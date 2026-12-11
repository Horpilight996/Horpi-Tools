# ShowEngine 0.8.7.27 — Version finomítás és Auto save profil

Alap: 0.8.7.26 ellenőrzött másolata. Fejlesztői tesztkiadás.

- A Copy markers rács a bal szélre került, az elfogadott 80 px cellákkal, keretes/színes nevekkel és név+I/O párok közti térközzel. A felszabadult 96 px a MIDI-listáé.
- Copy MIDI: jelölőnégyzet, név, Ch és Note külön oszlopokban; Roles szerinti halvány sávszínezés és rögzített fejléc, saját listagörgetés.
- A Version All/None karcsúbb: 22 px vezérlőmagasság, 14 px körfogantyú és vékony sín. Húzás közben folyamatos pozíciót mutat, az érték elengedéskor rögzül.
- Create/Edit/Version HD Split: az íven folyamatos egérkövetés, elengedéskor háromállású értékrögzítés. A három ablaknak külön értéke és külön húzási állapota van. Más sliderfajták nem változtak.
- Betöltött LOCAL - Auto save esetén közös nyelvi szöveg jelzi a startupban és a Profiloknál, hogyan alakítható saját névre az Update segítségével.
- A kijelölt Auto save sor saját névre történő Update-je valóban saját profillá alakítja a fájlt, a régi Auto save fájl csak az új visszaolvasása után szűnik meg. A betöltött cél az új saját fájl lesz. A későbbi közös Save és kilépés ezt frissíti; saját Local használatakor külön Auto save nem készül mellé. Névütközés nem ír felül más profilt. Show/default biztonsági automentés marad.

Az elfogadott óra és Songs-görgető változatlan. Az egyablakos szabály még nem aktív. A startup egyéb elrendezése és összehasonlítási rendszere nem része ennek a körnek.

Ellenőrzés: elkülönített valódi ImGui-keretekben rácsegyezés, bal szél, MIDI oszlopok/sávszín, marker és All/None kattintás, folyamatos drag köztes pozíciói és elengedéskori rögzítés. Memóriabeli profilfájlrendszerben Auto save átalakítás, aktív cél követése, ismételt Save, Show biztonsági mentés és névütközés. REAPER-próba nem történt, a natív ellenőrzést Horpi végzi.
