# ShowEngine 0.8.6.23 – startup visszajelzés javítása

Alap: változatlan 0.8.6.22. Fejlesztői tesztkiadás; natív REAPER-próba nem történt.

- Startup: fedő, sötét háttér; kezdeti középre helyezés után szabad mozgatás. Alaphelyzetben a nem topmost ablakok fölött jelenik meg; a belőle nyitott Health/native beállításnál ezt elengedi.
- A számláló interakciónál újra teljes 30 másodpercet ad. Az ablak fölött tartott egér, aktív mező, beállító vagy Health ablak, illetve másik ablak fókusza nem fogyasztja az időt. Az egér natív képernyőpozícióját ReaImGui-koordinátára alakítja át, hogy a DPI/fókuszhelyzet ne csak a GUI egéradatától függjön.
- Az összehasonlítás mezőköre tételes setupcsoportokra szűkült: Custom mute 1/2, track output, SE hotkey, Playback, Folders, Remote IP és Customization; exportból a tartós választások. A MIDI-item-hossz és az általános gépi/technikai opciók nem részei.
- Ha van eltérés, az összehasonlítás az egyező sorokat is megmutatja: zöld az egyezés, sárga az eltérés; szürke jelzi, ha a Showban nincs mentett érték és alapérték érvényesül. Teljes egyezésnél továbbra is rejtett az üres szakasz.
- Az infosáv három rövid sorra tagolódik. A Local/Show választó legfeljebb egy normál oszlop széles; a két startupcsúszka teljesebb, vastag sávot kapott. Az indító továbbra is 60% széles és középen van.

11 meglévő függvény változott, 614 változatlan. A többi nézet/közös vezérlő és az export utáni művelet nem módosult. Offline ellenőrzés: hat célzott startup próbacsoport, kilenc ablakkezelési regresszió, körhatár összevetése, két CPU-előnézet. Ezek nem igazolják a natív ablakfókusz/topmost/DPI viselkedést; azt a felhasználói próba ellenőrzi.

API-referencia: https://cfillion.ca/reaper_imgui_doc.html (PointConvertNative, WindowFlags_TopMost, SetNextWindowBgAlpha).
