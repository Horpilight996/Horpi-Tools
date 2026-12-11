# ShowEngine 0.8.7.21 – Songs elrendezés és generált Live ikon

Alap: 0.8.7.20 hash-ellenőrzött másolata. A .20 nem elfogadott: a normál gombközökre összehúzott szakaszok, fél dalsor, natív sáv mögé klippelt jobb oszlop és kézzel húzható ablak nem felelt meg. Az új kör a felhasználó sárgával jelölt határait követi; sárga vonalak nem kerültek a programba.

## Elrendezés

Egy tiszta song_home_geometry gazda számolja a playback magasságát a meglévő song_context_geometry alapján, az egész dalsorokból álló gridet és az öt egyforma szakaszközt. A közök legalább 12 alapképpontosak, a sorokra igazítás maradék helye egyenlően oszlik meg közöttük. Standard módban a modell 9 teljes sort ad, nem egy kilencedik sor felét; képernyőkorlát esetén kevesebb teljes sor marad. Live-ban a meglévő skálázás és elhagyott szerkesztőgombok szerint 3 szakaszköz van. Egy világos elválasztóvonal marad a playback és dalsorok között; a többi határ üres sáv. A fejléc meglévő vonala megmarad.

A közös ablakmagasság 936 px; ez a .20-hoz képest további egy 48 px-es sor helyét biztosítja az egész sorokhoz és visszaállított szakaszközökhöz. Minden főnézet és Setup ugyanazt a közös magasságot használja, a képernyőkorlát és fullscreen megmarad. A normál és Live-visszaállási ágak NoResize jelzőt kapnak: a szél kézi húzása nem állít elő a tartalomtól eltérő ablakot. Live-ból visszatérve sem áll vissza egy régi kézzel széthúzott szélesség/magasság. A nézetváltó sor egyetlen közös alsó pozícióhoz igazodik.

## Görgető

Nem a natív sáv mögé nyúló, klippelt gombszélesség maradt meg. A song_grid natív görgetőcsíkja ki van kapcsolva; a natív görgetési állapot és egérgörgő működése marad. Új közös ui_overlay_scrollbar vezérlő rajzol és kezel egy vékony, háttér nélküli, a gombokra ráúszó fogantyút. Jelenleg csak a normál Songs rács használja. Nem foglal külön oszlopszélességet. A fogantyú saját területén vagy húzása közben a dalsáv-gombok nem kaphatják meg ugyanazt a kattintást; a megjelenésük ettől nem halványodik. A setlist-edit saját natív belső görgetése változatlan.

## Live ikon

A felhasználó a generált képet választotta a közben készült vektoros próba helyett. A kiválasztott generált forrás változatlanul megőrizve a fejlesztői work/se08721/assets alatt. Csak a teljesen külső átlátszó margók levágása és arányos kis export történt; az ábra nincs nyújtva vagy utólag újratervezve. A beépített PNG 136x104, 5699 byte, megjelenési helye továbbra is 34x26 Standardban és a meglévő 1.5-ös Live skála szerint. Egyetlen asset_draw hívás; nincs mellé rajzolt második keret és nincs a régi négyzetes ikonból kivágott keretrész. Fehér az alap, Live-ban a meglévő piros tint változatlan.

A generálás a beépített képgenerátorral történt; a végső prompt és exportleírás: work/se08721/assets/LIVE_PROMPT.md. A raster eredeti: live-generated-source.png; kis export: live-toolbar.png. Mind a J projektben van; a release egyetlen Lua-ja tartalmazza az ikont, külső fájl nem kell a futáshoz.

## Ellenőrzés és megmaradt rész

Offline a valódi Lua főnézet/Songs renderer modellezett natív geometrián: 60 dal, 9 teljes látható sor, öt közös szakaszköz, alsó gombok pontos helye; overlay klikk/húzás kezdeti ugrás nélkül és a natív scroll állapot megőrzése; minden főnézet/Setup közös magassága és NoResize; Live utáni régi ablakméret kizárása; assetméret és egyetlen keretrajzolási út. Sikeres. Ez nem natív REAPER-próba; a tényleges görgető-egérkezelés és raszter megjelenése Horpinál ellenőrizendő.

Öt meglévő függvény, két hiányzó közös layout/vezérlő-gazda, központi dimenzióadatok és egy kis asset változott. Nem készült párhuzamos létező scrollbar-sablon: korábban ilyen ráúszó vezérlő nem volt. Az óra komponens byte-azonos a .20-cal, nincs új óracsere; színek, nyelvi feliratok, profil- és üzleti logikák nem változtak.

A korábbi kódrendezési és GUI-polish listák további részei megmaradnak. REAPER nem indult, felhasználói fájl/projekt/profil nem módosult, Hub/GitHub feltöltés nem történt. Candidate/release azonos; korábbi release változatlan.
