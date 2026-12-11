# 0.8.6.5 – a 0.8.6.4 visszajelzéseinek célzott javítása

## Health: azonosított szoftveres ok és korlátok

A binárisan megnyitott Windows reaper.ini sorain a Lua meghagyja a sorvégi CR-t.
Az eddigi teljes sorra illesztett minta emiatt nem ismerte fel az
audiocloseinactive=1 beállítást. A helyi konfigurációban ez CRLF sorvéggel szerepel.
Egy várt audioeszköz-bezárás ezért figyelmeztetésnek minősülhetett. A negatív
beállítás-eredményt ráadásul a program a teljes futásra gyorsítótárazta.

- A parser levágja a sorvégi whitespace-t, és két másodpercenként frissíthető.
- A leállított lejátszásnál várt eszközbezárás nem hiba, és nem fogyasztja el a
  lejátszás megkezdése utáni öt másodperces türelmi időt.
- A tartós aktív eszközhiány továbbra is figyelmeztetés. Egyetlen sikeres mérés
  nem oltja ki rögtön: három másodperc stabil helyreállás szükséges; az időközi
  állapot külön szöveget kap. Ez nem rejt el tartós hibát, és nem vezérli a drivert.
- A Health megnyitása nem törli újraméréssel a kattintás előtti jelzést.
  A megnyitáskori okok külön, korlátozottan görgethető blokkban maradnak;
  alattuk az élő állapot tovább frissül. A megnyitáskori ok nem aktív hibaszámláló.

Ez konkrét szoftverhibát igazol, nem bizonyítja, hogy a gép/driverek minden
állapotban hibátlanok. A REAPER GetAudioDeviceInfo sikertelensége nyitott eszköz
hiányát is jelentheti; önmagában nem bizonyít hardverhibát.
API: https://www.reaper.fm/sdk/reascript/reascripthelp.html#GetAudioDeviceInfo

## Indulás és mentés

- Hibamentes első indulás továbbra is átugorja a jelentést.
- Ha egy hibához megnyitott Setupot mentünk, visszakapjuk a jelentést, akkor is,
  ha ez volt az utolsó hiba. A fő SE-be az explicit Start ShowEngine léptet tovább.
- Az indulási Setup második láblécgombja „Vissza a jelentéshez”; a szokásos
  Cancel műveletet végzi, tehát elveti a még nem mentett szerkesztést.
  A normál Setupban továbbra is Save/Cancel van.
- A tracknév draftjának átírása nem változtatja meg az alkalmazott tracket és
  nem szürkíti ki az addig működő sor többi vezérlőjét. Save validál és alkalmaz.
  Ténylegesen hiányzó, alkalmazott tracknél a függő mezők tiltása megmarad.

## Mute-presetek

Az üres preset nem jelent automatikusan minden sáv némítását. A nem megadott
mezők kijelzése a Setup megnyitásakor rögzített aktuális állapotból indul.
Az első módosítás ugyanazokkal az értékekkel tölti ki a többi mezőt, amelyeket
előtte láttunk; nem vált át egy másik, élő állapotból képzett presetnézetre.
A már tárolt presetértékek és a SONG/LIVE kölcsönös kizárása megmaradnak.
MA3 Off/On továbbra sem törli a rejtett adatokat. A változások mentésig draftok.

## Elfogadott grafika és a kért elérhetőség

- Live: az eredeti beágyazott 100×52-es kép, eredeti színekkel; nincs újrarajzolva.
  42 px széles gombban fér el az eredeti kép aránya. Aktívan a korábbi piros háttér.
- OSC: a felhasználó által jóváhagyott olvasható OSC felirat, a meglévő stílusban.
  Kattintásra továbbra is a GrandMA3 Setup nyílik, ott a konkrét diagnózissal.
- Setup: a korábban használt ⚙ gomb visszaállítva; nincs új fogaskerékrajz.
- Clean: az előző körben visszaállított szellem marad. A logó eltűnése hibajelzések
  mellett megmarad; nincs új About-képablak vagy más általános redesign.
- Add MIDI Item: a Control szerepek elején látható a rácshossz és a natív hotkey
  beállítása; a változó hosszúságú tracklista nem tolja le a funkciót.
- Az SE indító hotkeyje az About alján állítható. A valódi futtatott Lua main-section
  REAPER-akcióját használja, nem egy már futó SE-t igénylő üzenetküldő segédet.
  A shortcut a REAPER saját ablakában állítható; a regisztrációs hiba látható szöveg.
- Profilok: három oszlop, megosztott név/info hellyel. A dátum külön dátum- és idősor,
  nem négy apró tördelés. A sor elején kijelölés, közös Load a Save profile mellett.
  LOCAL és SHOW forrássorok, tárolási formátum és Save/Cancel működés megmaradnak.

## Friss egyeztetés szerinti sorrendek

Az exportnál a jelenlegi rács marad, csak a mezők sorrendje módosul:
Info két cellája, sorszám, note, TC in, TC out, time in, time out, hossz, pyro.
A setlistkezelő műveletei: Save new → Copy actual → Import file → Delete.
Források: Export GUI - Jegyzet - new 261002.pdf; Show Engine notes - GUI polish -
v1 - 261010.pdf. A régi exportkép nem szolgált elrendezési mintaként.

## Ellenőrzés és megmaradó korlátok

Lua 5.4 fordítás; alapműködés és storage; CRLF/idle/aktív audiohiba és ingadozó
mérések; megnyitáskori Health-ok; preset első kattintás; draft/saved szétválasztás;
indulási visszaút; eredeti asset használat; hotkey-regisztráció; MIDI item művelet;
profilbetöltés. Az aktuális Lua nézetei Dear ImGui alatt, 1280×720 munkaterülettel,
angol/német/magyar nyelven is futottak. Néhány ellenőrző kép a work/fixes0865-ben.
A tesztfont nem tartalmaz minden emoji/ikon glyph-et; ez nem natív REAPER-kép.

Natív REAPER/MA3 és fizikai audio/OSC-próba nem történt. Az eredmények nem jelentik,
hogy az egész szoftvert vagy az összes rendszerállapotot végigteszteltük.
A Tools updater és a webes tesztelőbelépés külön nyitott feladat; ez a kiadás nem
állítja, hogy azokat javította. Nem indult feltöltés, nem módosult REAPER user config.
