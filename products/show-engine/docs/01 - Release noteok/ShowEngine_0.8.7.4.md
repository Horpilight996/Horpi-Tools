# ShowEngine 0.8.7.4 – startup: csak létező setupok

Alap: a 0.8.7.3 ellenőrzött másolata. Célzott R2-visszajelzés javítás, nem R3.

- Összehasonlítás és Local/Show választó csak akkor van, ha legalább egy érvényes Local profilfájl és mentett Show setup is létezik. Egyező értékeknél is látszik a valódi összehasonlítás.
- Csak Local esetén az töltődik; csak Show esetén az; egyik hiányában nincs kitalált profil vagy alapértékekkel helyettesített ellenfél.
- Az érvényes, névvel mentett Local profil is számít. Először a meglévő LOCAL.se-setup, ennek hiányában az első érvényes név szerinti profil lesz az induló Local. Hibás fájl nem számít betölthető setupnak.
- A LOCAL UNSAVED sor megszűnt. Hiányzó Local/Show forrás nem kerül választható elemként a profillistába.
- Ha egyik setup sincs, a program belső alapértékekkel működhet, de ez nem mentett Local/Show setup. Az indulás ilyenkor nem gyárt automatikus Local fájlt. A felhasználó későbbi normál mentése továbbra is létrehozhat ilyet.
- A Show setup létét a mentett SE-beállítások jelzik; nem a sávok vagy régiók száma. Ezért üres projektben tárolt valódi Show setup is figyelembe vehető.

A kijelölés Load utáni megszűnése, a fájlos Local tárolás és a .7.3 számlálójavítása változatlan. A teljes startup-elrendezés és a nyers összehasonlító sorok további polish-feladata nincs késznek jelölve.

Ellenőrzés: Lua 5.4 fordítás; 9 célzottan változott és 625 változatlan korábbi függvény utasításainak összevetése; egy setup-létvizsgáló segéd került be. Memóriabeli esetek: egyik setup sincs, csak Local, csak Show, mindkettő eltérően/egyezően, csak névvel mentett Local, hibás Local + Show, üres projektben mentett Show és mindkét setup. Ellenőrzött az automatikus forrásválasztás, a betöltött érték, az összehasonlítás láthatósága és a fantomfájl hiánya. Natív REAPER-próba és valódi felhasználói fájlmódosítás nem történt.
