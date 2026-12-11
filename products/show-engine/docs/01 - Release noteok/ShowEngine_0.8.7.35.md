# ShowEngine 0.8.7.35

Dátum: 2026-11-24. Alap: a kiadott 0.8.7.34 byte-ra azonos fejlesztői másolata. REAPER-ben még felhasználói próbára vár.

## Változások

- Audio health: külön, 0,1 másodperces mintavétel. Legalább 1 másodpercig fennálló, megerősített eszközkiesés szükséges a figyelmeztetéshez. A rövidebb kiugrás megtartja a korábbi kijelzett állapotot. A visszatérés is szűrt; a köztes „confirming stable recovery” üzenet nem villog. A hiányzó lekérdezés önmagában nem zárt eszköz. Sikeres eszközadat, futó audio-engine vagy haladó lejátszás pozitív jel. Hosszabb GUI-szünet nem számít folyamatosan megfigyelt hibának. A check nem nyitja és nem zárja az eszközt.
- Profilok: csak a lista belseje görgethető; az alsó név/info mezőknek, műveleteknek és az opcionális Auto save tájékoztatásnak külön hely marad. A lista fejléce rögzített, a teljes Customization oldal görgetése kikapcsolva.
- Profilbetöltés: megszűnt az indítóképernyő régi profiljelöltjének külön elsőbbsége. A Local értékek közös forrása a ténylegesen aktív profil, indulás közben és utána is. A választó SHOW mellett nem jelenít meg aktívként Local nevet.
- LIVE ikon: a .20 korábbi keret- és feliratrajzolása visszakerült a margós kép helyett. A többi fejlécméret nem változott.
- Live méretezés: a fejléc és a belső vezérlők az aktuális képkocka tényleges tartalomszélességét használják, miután az ablak átméretezése/fullscreen váltása érvényesült. A Live dalsáv helyigénye a tényleges tartalomhoz és oszlopszámhoz igazodik; a szakaszközök nem nyúlnak szét. A Standard sorfoglalása változatlan.

## Ellenőrzés és korlátok

- A módosítás előtti fejlesztői build SHA256-értéke megegyezett a kiadott .34 Lua-val.
- A teljes új önálló Lua szintaktikai elemzése sikeres.
- Az eredeti Lua-függvények elkülönített futtatásával ellenőrizve: rövid és ismétlődő audio-kiugrás, tartós kiesés, helyreállás, ismeretlen lekérdezés, eszköz/lejátszási pozitív jel, szünetelő GUI és szándékos idle állapot; Local/SHOW/pending profil mentési cél; régi indítási jelölt és aktív profil konfliktusa; Live rács és aktuális tartalomszélesség különböző ablakméreteknél és visszaváltáskor.
- Ezek offline próbák, nem igazolt natív REAPER-megjelenés vagy hangkártyateszt. A belső profilgörgetés és a Live vizuális arányai felhasználói ellenőrzésre várnak.
- A header óra, Songs görgő, Control Roles és kontraszt/téma gazdafájljai változatlanok.
- A kontraszt véglegesítése a felhasználó kérésére nyitva marad az új GUI-ig. Hub- és frissítési rendszerhez ez a kiadás nem nyúl.
