# ShowEngine 0.5.12 – célzott ütemmutató-javítás

A 0.5.11 alapján, új funkciók nélkül. Régi fájl változatlan.

## Javítás

- A Create / Edit / Version egy közös ütemmutató-ellenőrzést használ. Szóközöket és nem törő szóközöket elfogad a számok körül.
- Érvénytelen vagy félkész bevitel piros mezőt és helyben olvasható jelzést kap. A mentő/létrehozó művelet nem fut le, amíg nem érvényes az érték. Az Exit/Cancel elérhető marad.
- Hibás ütemmutató nem menthető Create alapértékként. Nincs csendes 4/4-re visszaállítás.
- A meglévő támogatott tartomány maradt: számláló 1–64, nevező 1, 2, 4, 8, 16, 32, 64. A 2/6 ezért továbbra sem támogatott, de most előre látható a korlát.

## Fontos bizonytalanság

A tisztán beírt 1/8 hibáját helyben nem sikerült reprodukálni. A szóközös változat elutasítását igen; ez javítva. A helyi teszt szimulált REAPER API-t használ, nem bizonyítja a natív gépelés és projekt viselkedését.

## Teszt

1. Projektmásolatban Create: külön számlálómezőbe 1, külön nevezőmezőbe 8. Create + Next működjön, a létrejött tempo marker 1/8 legyen.
2. Edit: 1 és 8 beírása után Apply. Ellenőrizd a tényleges tempo markert is.
3. Ugyanez szóközökkel, például ` 1 ` és ` 8 `: működjön.
4. Create: 2 és 6 legyen előre hibásként jelölve. Ne hozzon létre részleges dalt, ne mentse el alapértéknek. A nevezőt 8-ra javítva ismét működjön.
5. Üres mező szerkesztés közben ne álljon át magától 4-re. Érvényesre javítva a gombok legyenek újra használhatók.
6. Version saját ütemmutató: ugyanezek a szabályok. A többi működés maradjon változatlan.

Ha az 1/8 továbbra is hibás: a teljes Create/Edit ablakról készíts képet a két mezővel és az alattuk megjelenő pontos hibás értékkel. Ne csak a korábbi hibadobozt fotózd.

## Ellenőrzés

Szintaxis és duplikált függvény/szövegkulcs ellenőrzés, korábbi regressziós tesztek, Edit mezőszerkesztés → Apply, Create hibás érték → javítás → létrehozás tesztje átment. Create/Edit/Version nézet helyi ImGui renderrel ellenőrizve. Átfogó kódtakarítás nem történt; az ütemmutató duplikált ellenőrzéseit vontam össze.
