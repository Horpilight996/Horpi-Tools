# A 0.8.6.14 ellenőrzése

A működő projekted másolatát használd. Az új fájlt az Actions → New action → Load ReaScript útvonalon töltsd be; a régi kiadást nem kell törölni.

1. **Indulás:** látszanak-e a LOCAL profilok és a SHOW/LOCAL eltérések? Profilválasztás ne nyissa meg a Setupot. A Setup célzott oldalra vigyen, Back vissza a jelentéshez. Választásra várva ne induljon el magától az SE.
2. **Tárolás:** LOCAL profil betöltése ne cserélje a zenekart, helyszínt, dátumot vagy a show-sávneveket. Show-mentés után legyen LOCAL; egy korábbi névvel mentett profil maradjon változatlan. Save maradjon a Setupban; Cancel csak a nem mentett értékeket vonja vissza.
3. **Fejléc és oldalak:** ellenőrizd normál és Live módban az órát, FPS/mute jelzést, színeket és kattintási helyeket. Record/MIDI váltáskor maradjon a teljes ablakméret. Hosszú dalcímek tördelődjenek. A bal menü a keskeny sávnál nyíljon ki.
4. **Roles:** Track 3, Marker 2, Control 3 oszlopcsoport. A görgetősáv lépjen csoportokra; a fejléc és a bal oszlopok maradjanak a helyükön. Controlban ellenőrizd a Fix/Fix all, Apply, MIDI-item-hossz és hotkey mezőket is.
5. **Dal/verzió:** New, Edit és Version esetén legyen HD Split félkör és olvasható állásfelirat. Egy teszt stereo HD/TC fájllal ellenőrizd az Edit importját is. Versionban a marker/MIDI kijelölések önmagukban határozzák meg a másolást.
6. **Setlist/Manager:** sok aktív és passzív dal mellett mindkét lista legyen elérhető. Managerben legyen látható az alsó mentési űrlap; gépelhető dátum, működő naptár-Cancel, közös zenekar/helyszínlista.
7. **Customization/export:** profilkijelölés, Update/Save/Load, kijelölés törlése; paletta a mezőben és a listában. Exportkörök, formátumok, kis exportgomb, sikeres export utáni alaphelyzet. A ShowCaller fájl továbbra is későbbi formátum, nem kész export.
8. **Playback/Health/kilépés:** a delay csak bekapcsolva változtasson, törölt egyéni értékkel Auto legyen, kikapcsolva állítsa vissza az eredeti track-eltolást. Mindkét OSC-irány Off mellett ne legyen OSC-hiba. Végül zárd be az SE-t, és ellenőrizd, hogy a REAPER kezelhető marad-e.

A hibát elég a pont számával, az adott oldallal és a tapasztalt működéssel jelezni; az előző teljes jegyzetet nem kell újraírnod.

Az indulási fagyás vizsgálatakor a gép meglévő SE-autostartját ideiglenesen kikapcsoltuk. Ez nem a .14 automatikus telepítése: az indulást csak a későbbi teszted után állítsuk vissza.
