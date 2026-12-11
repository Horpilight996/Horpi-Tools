# ShowEngine 0.8.2.1 – célzott saját show próba

A kiadott kód: `02 - Code/ShowEngine_by_Horpi_v0_8_2_1.lua`. About: 0.8.2.1. A 0.8.2.0 megmaradt.

1. **Régióvég:** Standard és Live külön. Mindhárom beállítás állítsa le a lejátszást: Stop a régió végén; Stop + dal eleje; Stop + következő aktív dal eleje. Utolsó dalnál a Next maradjon a régió végén.
2. **Auto clock:** mindkét módban OFF. Kézzel válassz rendszerórát, indíts TC-t tartalmazó dalt: ne váltson TC-re magától. Kézzel továbbra válthass, ha a Live Safety ezt engedi. Auto ON esetén újra automatikus váltás legyen. A Live kattintási Safety és az Auto külön beállítás.
3. **Fullscreen:** kapcsold be a Live fullscreen opciót, lépj Live-ba, majd ki. A jelenlegi monitor munkaterületét töltse ki; utána az eredeti hely/méret jöjjön vissza. Ha van másik monitor/DPI, azon is próba.
4. **TC-szín:** aktív, nem némított TC zöldje legyen azonos Standard/Live-ban akkor is, ha Live-ban a Clock Safety OFF. OFF-nál a kattintás maradjon tiltott. Némított TC továbbra sárga/zöld villogás + mute ikon.
5. **Hotkey:** Marker roles és a global marker shortcut gombjára kattints. Nyíljon REAPER shortcut dialog, adj billentyűt; visszatérve látszódjon. Későbbi kattintás az első meglévő kötést szerkessze. A SE Setupból kilépve, a REAPER főablakára fókuszálva, dalrégión belül próbáld a marker hozzáadást. Ha a regisztráció nem sikerül, kattintáskor látható hiba kell; annak szövegét küldd el. A kötés REAPER-gépi beállítás, Setup Cancel nem vonja vissza.

A működő színpalettát és elfogadott elrendezést nem kell újra végigtesztelni, csak ha regresszió látszik. Setup után az RPP-t is mentsd. Feedback és képek: `04 - User feedback`.

Automatikus ellenőrzések átmentek REAPER API helyettesítéssel. Natív fullscreen/shortcut és saját show próbát nem tudtam elvégezni.
