# Rövid R2-próba – 0.8.7.2

Ez adatkezelési rendezés. A kinézet az R1-ével egyezzen; a meglévő startup-/sliderhibákat most nem kell újra felsorolnod.

A szokásos tesztprojekt másolatában, egyetlen futó SE-verzióval:

1. Ellenőrizd egy Local-beállítás mentését és az SE újraindítása utáni visszatérését.
2. Egy tesztprofil mentése/visszatöltése után ellenőrizd a Local-beállításokat, és hogy a show zenekara, helyszíne és dátuma nem cserélődött a profiléval. Meglévő fontos profilt nem kell felülírni ehhez.
3. Egy eddig működő exportnál változtass egy adatkapcsolón és egy spaceren/markerfilteren. Sikeres export után a tartós adatválasztás maradjon, az átmeneti érték álljon vissza az eddigi szabály szerint. A sikertelen export ne nullázzon.

Ha új eltérés vagy Lua-hiba van, elég az odavezető lépés és a teljes hiba/sorszám. A teljes funkció-/exportteszt későbbi feladat; R3 a visszajelzésed után indul.
