# ShowEngine 0.8.6.19

A .18 feedback alapján készített fejlesztői tesztkiadás.

- Setup error: a szövegcseréből származó második visszatérési érték nem jut át az ImGui_Text hívásába. Az Export az utolsó kurzorpozícióját is lezárja a child bezárása előtt.
- Az SE a nyilvános updates/versions.json verziójegyzékből ellenőriz. Ehhez nem kell a tulajdonos GitHub-belépése, CLI-je vagy Hub-kulcsa. A jegyzék a feltöltött kiadások legnagyobb verziószámát közli, besorolástól függetlenül. A verziójegyzék nem kódletöltési jogosultság és nem állít helyben lévő, fel nem töltött fájlt online kiadásnak.
- Startup: mentett SHOW esetén az az alapválasztás; az összehasonlítás a tartós Export-beállításokat is tartalmazza. A profilválasztó a LOCAL oszlop fejlécében van, a LOCAL/SHOW választó a két oszlop alatt, csak valódi választás esetén. Ellenőrzés közben nincs Updates címsor. A hibaösszevonás megmarad, a Details/Hide gombok helyett tömör sorok és darabszámok vannak; részletek a súgóbuborékban. Az összegzés a közös Health scan eredményét használja.
- Egy közös tartalomterület és egy közös alsó navigáció tartozik az öt főnézethez. Record/MIDI továbbra is teljes méretű üres oldalak.
- Create/Edit visszaállt 520 px-re; Version maradt 560 px. A Create/Edit érték- és importtábláiból kikerült az üres első oszlop.
- A közös slider vastagabb SE-színű sávot és fogantyút használ; a rövid kétállású választón a felirat együtt mozog a fogantyúval. A HD Split laposabb ívet használ, a meglévő állásokkal és funkcióval. A forgatott Export-ív vastagsága is ehhez igazodik. Új képfájl nem készült.
- A középre igazított óra nagyobb helyet használ a szöveghez, egész pixeles, vastagabb rajzolással. Az óraháttér színei változatlanok. A Health ikon nagyobb részt tölt ki a saját mezőjéből.

## Ellenőrzés
Lua 5.4 fordítás, egyedi függvény- és felirathivatkozások; a két konkrét .18 error visszaidézése szigorított API-helyettesítővel, majd ugyanazon próbák sikeres futása a javított kódon; startup/profil, navigáció, metrikák, sliderhúzás, FPS és menü regressziós tesztek; beágyazott PowerShell-szintaxis. A nyilvános verziólink belépés nélküli olvasása sikeres volt.

Natív REAPER-megjelenést és hardveres működést nem teszteltem. Ezek felhasználói ellenőrzésre várnak. SWS-függetlenítés nem történt. A régi kiadások érintetlenek.
