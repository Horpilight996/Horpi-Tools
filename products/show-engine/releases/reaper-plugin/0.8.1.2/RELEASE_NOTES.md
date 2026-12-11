# ShowEngine 0.8.1.2 – kompakt Setup

2026-10-05. Forrás: a korábbi 0.8.1, most 0.8.1.1 kiadás feedbackjében lévő **Show engine notes 081.pdf** mind a nyolc oldala és tíz screenshot. A felhasználó által választott kategórianév: **Show setup**. Nem 0.8.2: a Setup fejlesztése 0.8.x.y lépésekben folytatódik.

- A Setup tartalmi szélessége legfeljebb 480, oldalsávja 135 képpont; a korábbi 860 + 145 helyett körülbelül 640 képpontos teljes GUI a tesztrenderben. A fejléc és a mentési gombsor ugyanahhoz a szélességhez igazodik. Home/Live/Manager méretezése megmaradt.
- A közös begin_table opcionális fix oszlopos, vízszintesen görgethető módot kapott. Track, Marker, Control és OSC ezt használja; az oszlopok nem zsugorodnak olvashatatlanul. A középre igazított I/O fejléc is betartja a táblázat vágási keretét.
- Track: role címke után Used / Name / Live / Custom 1 / Custom 2 / Pin / MIDI / Master / Out. Kompakt kapcsolók és outputlista.
- Marker: No. után Active / Export / Name / Color / Hotkey / Cue mode / Time base. Global add szerkeszthető mező a Custom alatt, a Hotkey oszlopban; szövege show-konfigurációban menthető. A globális billentyűparancs és a base névkapcsoló működési bekötése továbbra is későbbi feladat.
- Control: minden MIDI Control gyermek továbbra is látható. Type / Pyro megcserélve; a tényleges FX-hiba sárga/piros váltakozó jelzést és teljes szöveges tooltipet kap. Channel / Note egész szám. Soronkénti Fix JSFX hely, alatta Auto Patch és globális Fix JSFX; ezek még tiltott helyőrzők, nem javítanak FX-et.
- Playback: kis Auto clock I/O mindkét nézetben; az eddigi Standard/Live váz és Safety megmaradt.
- Show setup: Band külön sor; Venue + Date közös sor, a meglévő részleges dátumos naptárral. Create/Edit típusú háromoszlopos alapértéktábla, HD mode alul. Idő: hh:mm:ss; timecode: hh:mm:ss.ff; BPM legfeljebb négy egész számjegy és három tizedes. A hibás szöveg pirossal jelezve megállítja az egész Save/Apply műveletet. A tárolt percalapú és kettőspontos TC-adatok kompatibilisek maradtak; érintetlen időérték nem kerekedik át mentéskor.
- GrandMA3: kompakt Enable, kapcsolatmezők, külön Send/Receive; közös Function / Active / Direction / Command / Variable-data tábla. Az iránylistában nincs Off: az Active külön mező. Csak Export setup → GrandMA3 gombhely, Import nincs. A kapcsolat/protokoll továbbra sincs működően bekötve; a hálózati cím/port minták nem kiosztott alapértékek.
- Customization: nyelv fent, két paletta egymás mellett saját preview-val, Grid / Hide egy sorban, Live fullscreen lent. Az exportpaletta és fullscreen továbbra is helyőrző.
- About: a V4 ikonlap B2 részlete a meglévő assetrajzolóval; mellette név és leírás, ismételt verziócím nélkül. Közös Health frissítési sorok; a ShowEngine alatt pontosan SE Core, Marker Engine, MIDI note force function, GrandMA3 Remote. A gyermeksorok nem növelik a Health ellenőrzésszámát. Check / Update all / Health kisebb gombok. Az Update all az ismerten újabb verziók hivatalos letöltési oldalait nyitja; nem automatikus telepítő.
- A helyi verzióellenőrzés már a három- és négyrészes release-neveket is felismeri; üres tervmappát nem tekint kész kiadásnak.

A modern GUI-ra szóló ötletek külön könyvjelzőben vannak; nem keveredtek ebbe a jelenlegi designba. MA3-változók és irányok: OSC_MA3_EGYEZTETES_0812.md. Natív REAPER-futás még felhasználói tesztet igényel; az elvégzett ellenőrzések és határok az egyetlen tesztútmutatóban.

Az előző kiadás a felhasználó kérésére 0.8.1.1. Csak számozási metaadat változott, a működés nem. Az eredeti 0.8.1 Lua teljes, byteazonos példánya a fejlesztői work/setup082/ShowEngine_by_Horpi_v0_8_1_issued_original.lua fájlban megmaradt. A korábbi kiadási kódok és a felhasználói feedback fájlok ellenőrzőösszege egyezik.
