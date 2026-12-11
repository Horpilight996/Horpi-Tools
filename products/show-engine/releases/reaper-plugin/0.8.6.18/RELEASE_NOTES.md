# ShowEngine 0.8.6.18

A .14/.15/.17 felhasználói feedback közös javítási köre. A .16/.17 profil-séma, fix setupmagasság és menüjavítás megmaradt.

## Startup
- Azonos kiváltó okok összevonása: a hiányzó MIDI-eszköz nem hoz létre sávonként külön Setup gombot. Csoportonként darabszám, beállítási cél és kibontott részletek.
- A profil-összehasonlítás mentett SHOW értékeket használ, a hiányzó mentést jelzi, a változatlan alapértékek hiányából nem gyárt eltéréseket. Olvasható elrendezésnevek és beállításnevek; belső séma és átmeneti exportállapot továbbra sem profiladat.
- Színezett állapotjelzés a startup címsoraiban. A kikapcsolt opcionális REAPER-autostart önmagában nem figyelmeztetés.
- 30 másodperces számláló; az SE-n belüli görgetés/kezelés és nyitott profilválasztó megtartja a jelentést. Más képernyőn történő puszta egérmozgás nem indítja újra a számlálót.
- A GitHub-ellenőrző megtalálja a Tools saját CLI-jét, és meglévő, ezen a Windowson érvényes Hub-belépést is tud használni. A kiadásletöltés ugyanazt a két elérési módot kezeli, ellenőrzőösszeggel. Nem kér Supabase-kezelési kulcsot. A teszt-/fejlesztői kiadások nincsenek kiszűrve. A kapcsolati hiba nem jelenik meg OK-ként, nincs developer access szöveg.
- Érvényes régi Health-elfogadások használata megmarad; új layout-elfogadás a releváns időzítéshez kötött, nem útvonal-/névváltozáshoz. A régi mentésből már elveszett vagy eltérő tartalmú elfogadásokat nem találja ki újra.

## Roles és setup
- Roles fejlécek fix, egysoros helyfoglalása; a Custom 1/2 szöveg nem növeli meg a fejlécet. A Control három változó oszlopa egyenlően keskenyebb, a Name szélesebb. Az alsó Pyro állása érthető, alapból nem; a típuslista üres állása Control type.
- Playback: feliratos, húzható lépcsős vezérlők, több hely a feliratoknak. System delay cím és vastag érték box nélkül, alatta Active és szerkeszthető Delay. Az Auto a REAPER által jelentett audiókimeneti késést használja, nem teljes fizikai körkésésmérés.
- Show setupban csak a projekt zenekarneve marad a Show data részen. A Setlist Managerben ez nem átírható lista. A helyszín és dátum továbbra is a setlisteknél kezelhető. Az alap HD Split egyenes vezérlő a bal oldalon.
- Remote: az alsó felesleges szürke fejléc megszűnt; a zárolók a parancsok/változók szerkesztését nevezik meg.
- Customization: képfájl nélküli zászlós nyelvválasztó, Song display slider a nézetek piktogramjaival; a külön Grid columns/Grid size helyett Scale vezérlő; Live kontrasztkapcsoló; a meglévő súgóbuborékok közös ki/be kapcsolása. Az elfogadott palettaválasztó megmaradt.
- System: Update oszlop a három alsó gomb rácsához igazítva; kompakt REAPER-autostart/hotkey rész.

## Fejléc, dalablakok, Export
- Az alsó nézetváltó sor az oldal megmaradt alsó helyéhez igazodik. Songs elválasztóvonalak helyett térközök. Record/MIDI teljes méretű üres oldalak maradtak.
- Vastagabb X és Health ikon; szélesebb Live keret az eredeti, nem széthúzott betűrajzzal. Mute balra, FPS jobbra; mute esetén FPS nem jelenik meg. Nincs apró fps keret/felirat a számon. Tört FPS és jelzőbit nélküli/CRLF LTC-chunk felismerése javítva.
- Create/Edit/Version közös 560 px-es ablak-/oszloprács: az ImGui nem hozza vissza a régi táblázatszélességeket. Régióhossz egyedi mezőjén Custom/hh:mm:ss hint. Egységes, szigorú BPM-ellenőrzés: 1–4 számjegy, legfeljebb két tizedes, pozitív érték; nem fogad el többszörös pontot vagy exponenciális szöveget.
- A HD Split előre kiválasztható, a tényleges szétválasztás továbbra is kiválasztott HD-fájlt igényel. Kisebb, középre helyezett, feliratos íves vezérlő. A húzás közös, aktív teljes vezérlőfelületen működik.
- Version: szín csak a markercímben, normál I/O-színek; a MIDI másolási lista ismét checkbox/név + CH/note alakú. All/none húzható. Kisebb alsó műveleti gombok, a hosszú tartalom külön görgethető, az alsó műveletek láthatók maradnak.
- Export: azonos szélességű bal oldali sliderek, egymáshoz igazított címek/mezők; Browse feljebb, útvonal a korábbi helyén; az Export gomb normál vezérlőmagasságú. A köríves vezérlők is a közös vékonyabb, kék rajzolást használják.

## Ellenőrzés és határok
Lua 5.4 fordítás, egyedi függvények/felirathivatkozások; célzott tesztek a startup, profil, FPS, BPM, sliderhúzás, elfogadások, tooltip, navigáció, gyermekablak-párosítás és közös dalrács útvonalaira; setupoldalak renderútja külső folyamat és natív művelet nélkül. Az oldalmenü .17 regressziós tesztje és a PowerShell-szintaxis is ellenőrizve.

Ezek helyettesített REAPER API-val végzett ellenőrzések. Natív REAPER-megjelenés, valódi hang-/MIDI-eszközök és a helyi GitHub-belépés utáni élő frissítéspróba felhasználói ellenőrzést igényelnek. SWS megmaradt; Hub-kód, adatbázis és online kiadások nem módosultak. Új kép-/ikoncsomag nem készült.
