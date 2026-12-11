# ShowEngine 0.8.7.37

2026-11-24 · Helyi tesztkiadás · Alapverzió 0.8.7.36.

- A Profilok törlése a megerősítésben megmutatja a célfájlt. Siker után ellenőrzi az eltűnését, és frissíti a profilválasztókat. A betöltött profil eltávolításához előbb válts a SHOW-ra vagy másik profilra. A kézzel törölt Auto save háttérmentéskor kihagyásra kerül. Kifejezett mentéssel visszahozható.
- A Live Songs teljes felső sora, dalrácsa, alsó vezérlői és navigációja az aktuális ablak hasznos méretéből számol teljes képernyőn és átméretezhető ablakban is.
- A Create song, Edit song és Create song version közül egyszerre egy nyitható meg. Az Editen belüli előző/következő dal használható marad.

Helyi Lua-próbában négy azonos nevű tesztprofil fájlja törlődött, a megszakított és sikertelen törlés megőrizte a fájlt. Az Auto save újraolvasás és háttérmentés után is hiányzott, kifejezett mentéssel visszajött. A Live méretszámítása és a dalszerkesztők nyitási sorrendje szimulált környezetben futott. A .36-ban tapasztalt profil-visszatérés eredeti oka és a .37 natív REAPER-viselkedése további próbát igényel.
