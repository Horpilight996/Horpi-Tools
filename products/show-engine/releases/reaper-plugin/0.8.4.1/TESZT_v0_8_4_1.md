# 0.8.4.1 – rövid REAPER-teszt

A `02 - Code/ShowEngine_by_Horpi_v0_8_4_1.lua` fájlt indítsd. Az Aboutban 0.8.4.1
legyen. A régi kiadásokat megőriztük; a kódot nem kell soronként ellenőrizned.

1. **Indítás és mentés:** a meglévő show-n nyisd meg a Setupot. A korábbi neveket,
   outputokat és színeket tartsa meg; egy működő beállítás Apply/Save és RPP-mentés
   után újranyitva is maradjon meg. A főablak és a külön dialógusok összecsukása,
   visszanyitása se dobjon ImGui-hibát.
2. **About / Health Updates:** az induláskori háttérellenőrzés után ugyanazok az
   update-sorok és kompakt gombok jelenjenek meg. Csak újabb verzió esetén legyen
   aktív Update; ellenőrzés közben tiltott. GrandMA3 Remote egy sor. Check update
   kattintás és újranyitás után se legyen stack-hiba. Update most még oldalt nyit.
3. **GUI:** fejléc, Load/Update képek, fullscreen óra és mute-jel; Create gombsorrend;
   Version felső mezők/táblacímek. Controlban és MA3ban a táblázat görgessen,
   az alsó setup maradjon látható. A Control új Number/Pyro batch mezők és az új
   Customization mezők szürkék, egyelőre előkészítések.
4. **Export:** Info position nyilai; spacer lista például `1, 2, 4`, `1-2-4`,
   `1.2.4` vagy `1;2;4;`. A számok az aktív dalok számát ne lépjék túl.
   Rövid/hosszú output útvonal mellett is azonos méretű Export gomb; hover teljes útvonal.
5. **Meglévő működés:** MIDI Control közös routing, marker hotkey, Control note/channel
   módosítás és Fix; egy próba dal/verzió, illetve setlist Load/Update. Idő kijelzés
   `hh:mm:ss`, timecode `hh:mm:ss.ff`; régi kettőspontos TC és `mm:ss` hossz is elfogadott.

Belső ellenőrzés: megőrzési, működési és GUI-próbák; 84 háromnyelvű Dear ImGui nézet.
Ez nem natív REAPER-teszt. Visszajelzés a `04 - User feedback` mappába.
