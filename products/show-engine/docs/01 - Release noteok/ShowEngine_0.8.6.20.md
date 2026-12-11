# ShowEngine 0.8.6.20 – célzott stabilitási javítás

2026-10-30 · Fejlesztői tesztkiadás

A rendezett forrásból induló, kis javítási kör. A ReaImGui automatikusan lezárja a nem látható ablakot vagy panelt, amikor a Begin/BeginChild false eredményt ad. Több felületrész ezt a kódból ismét lezárta, ami hibás panelkezelést okozhatott takarás, görgetés és nézetváltás közben.

Javítva az érintett setup-panelekben, főnézetekben, setlist managerben, startupban, setup-értesítésben és Create/Edit/Version ablakokban. A lezárás most csak a sikeresen megnyitott, látható elemhez tartozik.

10 érintett függvény változott; 609 változatlan. A beállítások, profiladatok, nyelvi készlet, méretek, színek és ikonok változatlanok. A startup tartalma, a profilválasztás, az órák és a sliderek további javítása nem része ennek a körnek.

Ellenőrzés: Lua 5.4 fordítás; változtatási kör ellenőrzése; 9 célzott offline próbasor. Mindegyik előbb reprodukálta a hibát a korábbi szerkezeti munkapéldányon, majd sikeres volt a javított kóddal. Ezek nem natív REAPER-próbák. A valódi felület tesztelése még szükséges.

Technikai referencia: [ReaImGui ablak- és panelkezelés](https://raw.githubusercontent.com/cfillion/reaimgui/master/api/window.cpp).
