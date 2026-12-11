# ShowEngine 0.8.7.30 — Roles és kapcsolódó funkciók

Alap: 0.8.7.29 ellenőrzött másolata. Fejlesztői tesztkiadás, natív REAPER-próbára.

- Track Roles: a ténylegesen kihasználatlan scrollbar-hely a Role oszlopé; szükséges függőleges görgetésnél annak helye megmarad. A közös Roles-címrajzoló a Name/Role balra igazítását megtartva középre igazítja a kapcsoló-/listaoszlopok címeit, a csoportcímeket és elválasztókat megtartja.
- Marker Roles három oldal: Basic = Color / Active / Export; REAPER = Add marker / Select type; ShowCaller = meglévő Cue mode / Time base. A kilenc típus új választó hotkeyt kaphat, All-hoz nincs ilyen. A régi hozzáadó és global Add marker action megmarad. Az új típusválasztó csak az aktív típust váltja, markert nem helyez el. Új billentyűt nem választunk a felhasználó helyett.
- A Default names lock a Name bal széléhez igazodik, fél névoszlop széles.
- Control Roles alsó mezői a felső Status/Channel méretét használják. Auto name sor: névbox + számozás I/O, ugyanazzal a meglévő From/To tartománnyal és Apply-jal. Nincs új kiválasztási vagy mentési rendszer.
- Az Auto name a felhasználói REAPER_Auto_Number_Selected_Tracks.lua referencia szabályait használja: záró szám, vezető nullák, opcionális thru/+ végződés; számozás nélkül pontosan a beírt név. A névterv az eddigi visszaállítható track-tranzakcióba kerül; hiba esetén az érintett trackek korábbi állapota áll vissza.

Korlát: a hotkeyek tényleges kiosztása továbbra is a REAPER natív Actions rendszerében van. A meglévő profil-szövegmezők nem állítanak automatikusan vissza natív billentyűkiosztást; ezt a tervben külön nyitott pontként rögzítettük. A Version Save default különválasztása is nyitott, ebben a körben változatlan.

Ellenőrzés: elkülönített valódi ImGui-keretekben Track 3, Marker 3 és Control oldalak, méretezés és Auto name I/O; memóriában Auto name parse/range/Apply/rollback, kilenc natív action regisztrációs terve és queue-feldolgozása (új type nem hoz létre markert, régi Add igen). Natív REAPER nem indult, valódi Actions/projekt/profil nem módosult. Óra, Songs-görgető, songformok, startup, profilmentés és SWS-viselkedés változatlan.
