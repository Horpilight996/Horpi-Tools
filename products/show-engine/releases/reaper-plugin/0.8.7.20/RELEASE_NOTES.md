# ShowEngine 0.8.7.20 – Songs és közös óraméret

Alap: 0.8.7.19 ellenőrzött másolata. Három meglévő függvény, központi méretek és verzió módosult; nincs új helper vagy nyelvi felirat.

## Közös GUI-magasság

A felhasználó megerősítette: a teljes GUI legyen egy dalsorral magasabb, és minden nézet tartsa ezt a közös méretet. A meglévő UI_METRICS.page_height 840-ről 888-ra nőtt (42 px dalsor + 6 px térköz). Ugyanaz a méretgazda vezérli Songs, Setlist manager, Export, Record, MIDI és Setup magasságát. A már létező Live-skálázás és képernyőhatár megmarad, a fullscreen a képernyő méretét használja. A külön párbeszédablakok nem lettek mellékesen átméretezve.

## Songs

- Kilenc soros felső referencia a korábbi nyolc helyett; a ténylegesen látható sorokat a képernyő és a meglévő gombméret korlátozza. A rács a pontosan megmaradó függőleges helyet kapja, az alsó vezérlők előzetes helyfoglalásával.
- A túlzó, kétszeresen beszámolt szakasztérközök kikerültek a rács/mute és mute/song-management határról. Ezek a többi szakasz és alsó nézetváltó meglévő közös térközét használják. Az egyetlen Songs-vonal továbbra is az elfogadott playback-elválasztás; új vonalak nem kerültek be.
- Normál Songs módban a függőleges görgetősáv nem számolja újra az oszlopok szélességét; a gombsor a többi négyoszlopos vezérlősor rácsát használja. A sáv háttere áttetsző. A natív görgetőterület saját klippelése megmarad, a sávnál levő jobb szélt a natív vezérlő takarja. Nem került be új egyedi scrollbar-mechanizmus.
- A meglévő közös btn / ui_button_lines kezeli a hosszú címek sortördelését, ezen nem változtattunk. A rács BeginChild/EndChild párosa akkor is lezárul, ha a tartalom épp nem látható.
- Dalváltás, mute, marker, setlist-edit és import/export logikák nem változtak. Az edit-setlist belső táblák méretezése megmaradt; nem kezdődött Create/Edit/Version-polish.

## Óra

A .19 kis digitális méretét nem tartjuk meg alapnak. A közös cél nagyobb: alapnézetben kb. 20, Live-ban kb. 30 px betűméret, a rendelkezésre álló hely szerint. A normál idő saját rajzolásában szabályozottan szorosabb karakterközt használ, így a nagyobb számjegyek a meglévő 120 px-es óraterület és változatlan FPS/Mute-hely mellett elférnek. A méretet a fix teljes TC-minta határozza meg; nem a pillanatnyi számjegyek, TC/System mód, Mute vagy FPS jelenléte.

A digitális látható célmagasság ugyanezen betűméret .72-szerese; a normál/digitális optikai egyezést Arial és Segoe UI metrikával offline összevetettük. A .19 helyes irányú egyszeri konvex szegmenskitöltése megmarad, nem került vissza a háromszöges AA-hiba. A normál óra meglévő szín- és háttérszabályai megmaradnak. Az FPS/Mute/OSC ikonok és kattintások ebben a kiadásban nem változtak.

## Ellenőrzés és nyitott részek

Célzott offline próba: két Windows-betűmetrika mellett nagyobb, állandó óraméret, TC/System és Standard/Live, négy órastílus, opcionális nil API-visszatérés; a közös ablakmagasság minden főnézetben és Setupban; valódi Songs-függvény modellezett natív felületen 60 dallal, görgetősáv jelenlétével és nélküle, alsó vezérlők és térközök, sortördelés és nem látható child lezárása. Sikeres. Ez nem natív REAPER-tanúsítás: a betűk tényleges optikai mérete és a GUI a felhasználói próbán dől el.

Candidate és kiadott Lua egyezik, alapkiadás változatlan. REAPER nem indult, felhasználói projekt/profil/fájl nem változott, feltöltés nem történt.

Nyitott: Live ikon korábban jelzett megjelenése, további fejléc-optika a friss natív visszajelzés alapján; Create/Edit/Version és további nézet-polish; Local Auto save életciklusa; teljes funkció/routing/startup ellenőrzés; nyelvi kör és külső telepítőfrissítés véglegesítése.
