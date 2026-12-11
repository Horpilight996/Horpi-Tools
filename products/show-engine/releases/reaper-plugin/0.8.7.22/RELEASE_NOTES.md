# ShowEngine 0.8.7.22 – ImGui indítási/rajzolási hibablokkoló

Alap: 0.8.7.21 hash-ellenőrzött másolata. Kizárólag két meglévő függvény és verzió változott; a teljes többi Lua-kód, elrendezés, ikon és óra változatlan.

A felhasználói hiba az ui_theme_end/ImGui_PopStyleColor során már érvénytelen contextet jelzett. Ez a takarítás hibája elfedte az előző application_tick eredeti hibáját. A loop ezután előbb továbbadja az eredeti hibát; csak sikeres keret után oldja vissza a színeket. Nem nyeli el a hibát és nem helyettesít néma pcall-lal egy sikertelen rajzolást.

A .21 új ui_overlay_scrollbar függvénye visszaállította a kurzort a dalsorok vége utáni helyre, majd elembeküldés nélkül lezárta a gyermeket. A natív ImGui ezt programozási hibának tekinti: SetCursorPos/SetCursorScreenPos nem növelheti önmagában a tartalmi határt; Dummy szükséges. A visszaállítás után most egy nulla méretű Dummy validálja ezt a határt. A fogantyú mérete, helye és bemeneti szabálya nem változott.

Bizonyíték: a .21 tényleges Lua ui_overlay_scrollbar függvényét egy izolált valódi Dear ImGui 1.92.9 motorhoz kötve, platformablak/GPU/REAPER nélkül, a második keret EndChild hívásakor reprodukálható a SetCursorPos-extent assert. Ugyanez a Lua-út .22-ben két kereten át hibamentesen lezárult. Külön próbán a .21 loop elfedte az eredeti hibát a cleanup-hibával, a .22 loop az eredeti tracebacket tartotta meg. A forrásblokk-diff kizárólag loop, ui_overlay_scrollbar és verzió.

Ez erősebb ellenőrzés a korábbi geometriai modellnél, de nem a REAPER saját ReaImGui-bővítményének natív tanúsítása. A valódi indítást és megjelenést Horpi ellenőrzi. REAPER nem indult, projekt/profil/felhasználói fájl nem módosult, feltöltés nem történt. Korábbi release változatlan, candidate és kiadott Lua azonos.
