# ShowEngine 0.8.6.14

A .13 javításának folytatása; az előző kiadás változatlan maradt.

- SHOW/LOCAL szétválasztás az adattárolási jegyzet szerint. A profilokba nem kerül zenekar, helyszín vagy dátum; a régi profilok betöltése is szűrt. Show-mentéskor név nélküli LOCAL pillanatkép készül, a névvel mentett profilok felülírása nélkül.
- Új indulási összehasonlítás és közvetlen profilválasztás, közös Health/Update ellenőrzések, visszalépés a Setupból. A tiszta indulási jelentés is nyitva marad; megoldott választás és ellenőrzések után 15 másodperc inaktivitással indulhat az SE.
- Rögzített főablakméret, teljes Record/MIDI üres oldalak, tördelhető gombfeliratok, középre igazított és Live-ban arányosan nagyított óra. FPS és mute közös helyen az órában.
- A szerepkör-táblák vízszintes görgetősávjai teljes oszlopcsoportokra lépnek. Közös fejléc- és mezőméretezés; Controlban azonos szélességű Status/Ch/Note cellák, külön alsó szerkesztőrács, elérhető MIDI-item-mezők.
- A HD Split félkörös vezérlő a New/Edit/Version ablakokban is elérhető. A verzióelőtag a mezőn belüli, nem szerkeszthető szöveg. Marker-copy 3×3 csoportokkal, külön fölösleges engedélyezőkapcsolók nélkül.
- Szerkesztéskor az aktív és passzív dalok külön görgethető területen látszanak. A Manager alsó űrlapja helyet kap; a nézetváltó a lista alatt van. A dátum gépelhető, a naptár külön Cancel gombot kapott.
- A Customization és Profiles közös oldal. A palettaválasztó mezői és listaelemei maguk mutatják a színeket; a profilnév és infó egy sorban van. Kijelölt profilnál Update, kijelölés nélkül Save profile.
- Export: kis négyzetes exportgomb; bal oldalon nyitott körvezérlők 12/2/4/6 órás állásokkal; feliratozott beállítások és a listába épített paletta.
- A két kikapcsolt OSC-irány nem hiba. Az Audio/MIDI delay a Playback oldalra került. Az Auto érték a REAPER jelentett audio-kimeneti késleltetése, nem a teljes külső jelút mérése; az egyéni érték törlése visszaállítja az Auto működést.

Ellenőrzés: Lua fordítás, tárolási és működési regressziók, tényleges PDF/XLSX/DOCX kimenetek, hat LTC-sebesség és három nyelv kirajzolt nézetei. A natív REAPER-próbát a felhasználó végzi; ez a kiadás nem kapott natív jóváhagyást. A gépen jelentett REAPER-fagyás oka nincs megállapítva.

SWS megmaradt. A későbbi teljes nyelvi/GUI-átalakítás, a Record/MIDI működése és az ART Receive követés nem része ennek a javításnak. A Hubhoz, weboldalhoz és online kiadásokhoz ez a csomag nem nyúl.
