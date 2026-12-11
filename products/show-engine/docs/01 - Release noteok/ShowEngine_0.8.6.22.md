# ShowEngine 0.8.6.22 – 1. kör: adatkezelés és startup

2026-11-01 · Fejlesztői tesztkiadás · Alap: 0.8.6.21

- Egyetlen Show/Local összehasonlítási szabály. A tartós exportbeállítások és az SE hotkeyek részei; az átmeneti exportmezők és a show saját adatai nem keverednek bele. A megjelenített Show érték ugyanabból a függvényből jön, mint az alkalmazott érték. Régebbi showból hiányzó közös mező az alapértéket használja, nem a másik gép helyi értékét.
- A startupban a választott Local profil előnézete nem írja át rögtön a mentett Local adatokat. Indításkor a választás életbe lép. Az alap Local a legutóbbi helyi értékekből indul; a show zenekara és számadatai nem töltődnek profilból.
- Ellenőrzés alatt kis töltési ablak. Utána tartalomhoz igazodó magasság, rövid infosáv, csak szükséges update-sorok, összehasonlítás és csoportosított setupnyitó gombok. Nincs teljes Health Summary-felsorolás. Nem SE shownál nincs Show/Local összehasonlítás és hiányzó SE-sávok felsorolása.
- A Local/Show választó a bal oszlopban marad, kör alakú fogantyúval és az álláshoz tartozó felirattal. A startup indítócsúszka a tartalomszélesség 60%-a, középen; balról jobbra húzás és elengedés indít. A végére kattintás nem indít.
- A 30 másodperces számláló az egér ablak fölötti jelenlétekor szünetel, nem áll vissza folyamatosan 30-ra. Setup/Health megnyitása alatt is szünetel. Az Audio/MIDI gomb a REAPER Preferences ablakát nyitja; a startupban Back gombbal folytatható. Region bounds a Health megfelelő oldalát nyitja.
- A hiányzó beépített mapperfájlt automatikusan telepíti; a meglévő ismert régi változat frissítését megtartja. Ez nem cserél FX-láncokat a sávokon. A marker actionok regisztrációja az első startup-ellenőrzés elé került; hiba esetén van jelzés.

Az export utáni visszaállító művelet, a többi nézet és a közös oldalszintű vezérlők nem módosultak. A digitális/háttér nélküli óra, a közös mute/FPS hely, a további GUI-javítások és a végső kódrendezés a következő körök részei.

Ellenőrzés: Lua fordítás/inicializálás, hat célzott adatkezelési és indítási próbacsoport, korábbi kilenc ablakkezelési regresszió, változtatási kör összevetése, két CPU-s startup-előnézet. 16 meglévő függvény módosult, 5 segédfüggvény került be, 604 változatlan. Natív REAPER-próba nem történt; a kiadás felhasználói tesztre vár. Nem történt Hub/GitHub feltöltés.
