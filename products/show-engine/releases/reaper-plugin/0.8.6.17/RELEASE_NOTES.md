# ShowEngine 0.8.6.17

Kizárólag a .16 oldalmenü érzékelésének javítása.

A menü a gyermekablak tényleges, kirajzolt határain belül marad nyitva. A szülőablak hover-állapota és a szülő kurzorpozíciója nem zárja be. A teljes kinyitott sáv tartja nyitva, a gombközökben és oldalkattintás közben is. A sáv elhagyása csukja vissza; újranyitás a megmaradt keskeny szélen.

Ellenőrizve REAPER nélküli Lua 5.4 teszttel: a teljes téglalap és szélei, gombközök, több képkockán át tartó nyitás/zárás, oldalkattintás, hamis szülő-hover és a valós gyermekablak-határok használata. A .16 többi javítása megmaradt. Natív REAPER-próba a felhasználónál.
