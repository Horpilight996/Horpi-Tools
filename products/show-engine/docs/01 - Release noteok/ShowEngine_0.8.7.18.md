# ShowEngine 0.8.7.18 – fejléc: digitális óra és jelzések

Alap: 0.8.7.17, másolás előtt ellenőrzött release/candidate egyezéssel.

- A digitális óra kitöltött, levágott végű hét szegmensből áll, kis hézagokkal, a felhasználó friss referenciái alapján. Nincs új kép vagy betűkészlet beágyazva.
- A normál/digitális óra látható számjegymagasságát közös optikai arányhoz igazítja, a normál szöveg függőleges helyzete korrigálva. TC és System ugyanazt a méretezést használja; Live arányosan nagyobb. A tényleges natív betűmetrika felhasználói próbára vár.
- FPS: a már létező ui_glyph('fps') bekötve a korábbi puszta szám helyett. Meglévő keret, érték és fps felirat, olvashatóbb belső kiosztással; tört érték külön sorban. Mute ugyanott, ilyenkor az FPS nem látszik.
- OSC: a meglévő ikon felirata nagyobb/vastagabb és optikailag középre igazított. A meglévő hibaállapot-logika megmarad, mindkét irány OFF állapota nem OSC-hiba.
- A ShowEngine felirat fix mérete megmarad; az összes jelző együttes megjelenésekor néhány pixel levágódást a központi fejléc-hézag 1-ről 0.4 alapképpontra szűkítése szüntet meg. Az ikonok mérete, sorrendje és kattintási célja változatlan.

Öt meglévő függvény, központi dimenzióadatok és verzió változott. Nincs új helper, párhuzamos ikon- vagy órarajzoló. Más oldalak/profil/tárolás/Hub nem módosult.

Célzott offline ellenőrzés: a valódi Lua-rajzolás FPS/Mute, egész/tört FPS, négy órastílus, TC/System és Standard/Live módban; korábbi többértékes/nil API-visszatérés; fix piros megállt TC; a draw_header összes feltételes ikonállapota főablak/setup és két skála mellett. A fix felirat elfér, a gombok egy sorban maradnak. A szegmensekből és szövegből készült vizuális minta ellenőrizve, közelítő Windows-betűmetrikával. Ez nem igazolt natív REAPER-működés. Natív próbát Horpi végez. REAPER nem indult, felhasználói fájl/profil nem változott; feltöltés nem történt.

Következő kör csak visszajelzés után. Songs és további nézet-polish, Local Auto save életciklusa, teljes funkció/routing/startup ellenőrzése, nyelvi kör és külső telepítőfrissítés véglegesítése megmarad.
