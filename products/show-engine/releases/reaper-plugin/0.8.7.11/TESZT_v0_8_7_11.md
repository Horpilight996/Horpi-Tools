# Célzott próba – 0.8.7.11

1. Profiles: a SHOW legyen ott legfelül rögtön. Load egy eltérő Local-profilt, majd külön Save nélkül nézd meg például a Customization, Playback és Folders értékeit: már át kell állniuk. System és a Show zenekaradatai maradjanak külön.
2. Ha a profilban nincs most elérhető MIDI-kimenet, a Load/Save a többi adatot mentse és alkalmazza. A figyelmeztetés írja, hogy a mentés megtörtént; a hiányzó kimeneti routingot ne változtassa. Egy utána végzett puszta palettaváltás/Save ne dobjon újra MIDI hibát.
3. A külön Update gomb nincs. A szokásos közös setup Save a betöltött Localt frissíti; a Save profile új profilt készít. Load után Cancel a későbbi szerkesztést vonja vissza, nem az alkalmazott profilváltást.

Ehhez most nem kell minden setupot külön Save-olni vagy teljes funkciótesztet végezni. Hiba esetén melyik profil/művelet és a pontos üzenet kell.

Natív státusz átadáskor: Horpi próbájára vár. A célzott offline próba tényleges routingtervezőkkel, memóriabeli API/IO határon sikeres.
