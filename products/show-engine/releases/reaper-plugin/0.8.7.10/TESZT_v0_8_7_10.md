# Célzott próba – 0.8.7.10

A profilfrissítés javítását két eltérő Local-profillal érdemes ellenőrizni, tesztshow-n.

1. Profiles → Load A, majd Save vagy Update. Módosíts egy közös setupértéket. A táblában csak jelöld ki B-t (ne Load), majd Update: A változzon, B maradjon érintetlen. A profillista/fájlszám ne nőjön Update miatt.
2. Válassz Show setupot és ments egy közös változtatást. Csak a LOCAL - Auto save frissüljön, a névvel mentett profilok ne. Új profilhoz a Save profile gombot használd: ez külön, olvasható nevű pillanatkép.
3. System oldalon Save: az ottani Start with REAPER beállítás maradjon meg, profilváltás ne állítsa át. Ez a beállítás a REAPER következő indulására vonatkozik; a valódi kilépés/újraindítás próbáját akkor végezd, amikor kényelmes.

Load → Cancel ne váltson aktív profilt. Új indításkor a valódi Localok legyenek láthatók; a .previous mentések ne jelenjenek meg profilként. Minden érték egyezésekor az összehasonlítás korábbi szabály szerint kimarad.

A régi GUID-fájlok és régi .previous példányok fizikailag megmaradtak. Az új mentések Backups/Profiles alá teszik a biztonsági másolatot. A slideralakok és más korábbi GUI-polish még nem változtak.

Natív státusz átadáskor: Horpi próbájára vár. A célzott offline tárolási/hiba-/startup/System próbák sikeresek.
