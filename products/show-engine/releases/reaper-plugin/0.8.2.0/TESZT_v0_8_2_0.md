# ShowEngine 0.8.2.0 – saját show teszt

Kód: `02 - Code/ShowEngine_by_Horpi_v0_8_2_0.lua`. Először a show másolatán tesztelj; módosítások után az RPP-t is mentsd. About: 0.8.2.0. Az elrendezés a jóváhagyott 0.8.1.7-é.

1. **Playback:** Standard és Live beállításokat külön változtasd, Save, újranyitás. Prev/Next STOP/KEEP; régióvég Continue/Restart/Next. Live alap Next álljon le és ugorjon a következő dalra; Standard automatikus Next folytassa a lejátszást akkor is, ha a kézi Prev/Next STOP.
2. **Live fullscreen:** kapcsold be, lépj Live-ba, majd ki. A jelenlegi monitor munkaterületét töltse ki, utána az eredeti ablakhely/méret jöjjön vissza. Másik monitoron is próba. Mute/Safety visszaállítás megmaradjon.
3. **Paletta:** külön UI- és Export-palettát válassz. A színes Setlist/Markers export az Export-palettát használja; a GUI/REAPER timeline színe nem változik emiatt. Cancel ne mentse a választást.
4. **Kimenetek:** egy létező, engedélyezett role-on válassz elérhető audio párt vagy névvel jelzett MIDI eszközt, Apply. REAPER routingban ellenőrizd. Master On/Off külön is működjön. Az adott sáv hardware outputjai lecserélődnek a választottra, a normál sendek megmaradnak. Újabb, unrelated Apply ne írja újra a route-ot. Undo és Cancel próbája. RPP-mentés/újranyitás után a választott Master On megmaradjon.
5. **Name:** adj más keresőnevet. Semmit ne nevezzen át; csak a megfelelő nevű sávot keresse. Dupla névnél route módosítás ne fusson le találomra. Hiányzó kimenetnél ne végezzen részleges módosítást.
6. **Marker:** oldd fel az alapneveket, nevezz át egy típust, Apply/Cancel. A típusazonosító és meglévő markerek saját felirata maradjon. Hotkeymezőre kattintva a REAPER saját shortcut ablakában rendelj billentyűt; visszatérve jelenjen meg. Állítsd a kurzort dalrégióba és a REAPER főablakából is próbáld ki. Global add az aktuális típust adja hozzá. A SE-nek futnia kell. A shortcut gépi REAPER-beállítás: Setup Cancel nem vonja vissza; másik gépen most újra hozzárendelendő.
7. **Folders:** input és normál export Browse; projekten belüli útvonal relatív maradjon, exportnál teljes feloldott cél. Projektszomszéd-mappa ne legyen tévesen relatív. MA3 export továbbra Coming soon.
8. **OSC polish:** hat kért változónév, mentés/Cancel és üres hint. A parancsok/hálózat aktív működését még ne teszteld; ez későbbi kör.

Automatikusan ellenőrzött: szintaxis, megtartott/új működési és rollback próbák, indulás és főciklus, háromnyelvű Dear ImGui render 13/16 px-en. REAPER API helyettesítéssel; natív kimenet/shortcut/fullscreen teszt még kell. Részletek: Sources/BEKOTESEK_0820.md.

Feedback: `04 - User feedback`, notes és képek együtt.
