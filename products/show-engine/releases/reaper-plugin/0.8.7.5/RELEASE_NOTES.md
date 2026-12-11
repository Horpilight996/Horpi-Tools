# ShowEngine 0.8.7.5 – startup és a sima Local mentési életciklusa

Alap: a 0.8.7.4 ellenőrzött másolata. Az R2 pontosított mentési/ellenőrzési szabályának javítása, nem R3 és nem általános GUI-polish.

## Indulási döntés

- Nincs Local és Show: a belső defaultok töltődnek.
- Csak Show: a Show töltődik.
- Csak egy Local: az töltődik.
- Több Local és Show nélkül: csak profilválasztó lista látszik. Választás előtt nincs automatikus továbblépés vagy mentés; a kiválasztott profil töltődik.
- Local és Show együtt: a Show minden érvényes Locallal összehasonlítódik. Ha bármelyik eltér, látszik az összehasonlítás és a választás; akkor is, ha az első Local éppen egyezik. Ha mind egyezik, a Show automatikusan használható, nincs fölösleges összehasonlító rész.

A startup eredeti profilválasztékát a döntés előtt olvassa be; a későbbi automentés nem írja át visszamenőleg a döntést. A további elrendezési polish nincs késznek minősítve.

## Mentési események

- Az indulás lezárásakor előbb a kiválasztott/default setup alkalmazódik, utána ebből készül a sima Profiles/LOCAL.se-setup.
- Közös setup mentésekor és kilépéskor ugyanaz az aktuális beállításokat használó mentési út frissíti a sima Localt. Show használata nem ok arra, hogy a régi Local adatait mentse vissza.
- A named profilfájlok nem íródnak felül az automatikus Local-mentéssel. A Load utáni kijelöléstelenítés változatlanul szándékos.
- A Local tartós forrása továbbra is az SE Profiles mappája; nincs visszaolvasás a régi REAPER Local-bejegyzésekből. A Show setup a projekt saját adata marad, a zenekar/helyszín/dátum nem kerül Local profilba.
- Sikertelen tartós beállításírás nem állítja át az aktív CONFIG értéket, és a kapcsolódó RPP-mező visszaáll. Még ki nem választott, függő startup esetén a kilépés nem ment döntés nélküli alapértékeket a korábbi Local helyére.

## Talált összehasonlítási hibák

A típusnak megfelelő közös normalizálás összehasonlításkor azonosnak tekinti például a 4 és 4.0 számot, illetve az azonos mute-értékeket eltérő sorrendben/1.0 írásmóddal. A valódi értékkülönbség továbbra is eltérés. A fájlok tartalmát a normalizálás nem írja át.

## Ellenőrzés és körhatár

13 korábbi függvény változott, 622 korábbi függvény utasításai változatlanok; két közös segéd került be (aktív Local-adatok és összehasonlítási normalizálás). A nem-startup setupképernyők GUI-ja, méretei, közös vizuális vezérlői, nyelve és képei változatlanok az alapkiadáshoz képest.

Offline ellenőrzés: Lua 5.4 fordítás és függvényhatár-összevetés; a fenti döntési esetek, az első egyező/második eltérő Local esete; teljes alkalmazás–mentés–új indulás memóriabeli fájlrendszerrel; Show mellett történő közös mentés; kilépési mentés és egyszeri leállítás; írási hiba visszaállítása; valódi és írásmódbeli eltérések megkülönböztetése. A régi, hibás működéshez való egyezés helyett a felhasználó pontosított szabálya az elvárt eredmény.

Valódi felhasználói fájlmódosítás, REAPER-vezérlés vagy feltöltés nem történt. Natív felhasználói próba még szükséges. R3 továbbra is a visszajelzés után következik.
