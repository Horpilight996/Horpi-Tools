# ShowEngine 0.8.7.17 – FPS rajzolási hiba

Alap: a 0.8.7.16 változatlan másolata, célzott hibajavítással.

A draw_clock_status_badge szövegmérésének több visszatérési értéke közvetlenül bekerült a math.max hívásba. Egy további nil érték miatt az FPS rajzolása megszakadt (attempt to compare number with nil). A szélességet most egyszer, külön helyi változó veszi át; csak ez a szám kerül a méretezésbe. Ez a rajzolás megszakadásából következő Missing End hibát is megelőzi ezen a hívási úton.

Egy meglévő függvény és a verziószám módosult; minden más kódrész byte-azonos a .16-tal. Nincs új helper vagy általános hibát elnyelő kerülőút. A .16 óralátványai és többi fejlécikonja változatlan.

Offline a .16 azonos nil hibája reprodukálva, a javított változat egész/tört FPS, Standard/Live, négy órastílus és Mute mellett lefutott. A korábbi próba nem modellezte a további opcionális visszatérési értéket; a célzott ellenőrzés most ezt is tartalmazza. Natív REAPER-próbát Horpi végzi; a fejlesztés nem indított REAPER-t és nem írt felhasználói adatot.
