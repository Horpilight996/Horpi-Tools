# ShowEngine 0.7.7 – Export pontosítás és Health Check

2026-10-03. Új külön kiadás; a 0.7.6 kiadott kód változatlan.

## Export

Setlist Note és Timecode start editálható, egymástól függetlenül ki/be kapcsolható. Timecode end / Time start / Time end továbbra sem Setlist mező. A Note/TC start kapcsoló a tényleges exportmodellből is elhagyja/visszateszi az adott oszlopot. Minden fájlformátumban ugyanaz a szerkeszthetőség.

Nem alkalmazható mezők szürke Off kijelzést kapnak, beleértve a Setlist markerfiltereket és rendezést, Marker Spacereket, Control dokumentummezőket. Kötelező No. Setlist/Markers esetén szürke On, Controlnál Off. A kijelzés nem törli a másik típus mentett On értékeit. Inaktív listák/beviteli mezők is Off-ot mutatnak. Fix táblázat és teljes útvonalmező megmarad.

Export blokk címe az elválasztó UTÁN került, a Type/Format/Browse fölé. A hiba nélküli üres jelzéssor az Export parancs elől eltávolítva. Hibánál valódi jelzésnek marad hely.

## MIDI FX

FX nevét nem olvassuk felismeréshez. Output/out note/channel címkék mellett a sima note, channel, ch, MIDI note/channel, note number/MIDI note number is felismerhető; Input/In és velocity vezérlők nem outputok. Konténerek levelei továbbra is vizsgálva. Érték normalizált paraméternél is olvasható, ha az FX formázott értéke egyértelmű egész szám. Nem állítjuk, hogy minden létező plugin tetszőleges paraméterneve/semantikája automatikusan felismerhető.

Csak note vezérlőnél a NOTE ÉRTÉKE MEGMARAD, a channel oszlop üres, hiba: Output channel control missing. Csak channelnél fordítva, Output note control missing. Egyik sem: No output note/channel FX. Mindkettőnél számértékek; érvénytelen érték/bypass/offline/többértelmű mapper külön ok. Érvénytelen egyik érték nem tünteti el a másik érvényeset. FX átnevezése nincs hatással.

## Health Check

Korábbi placeholder Audio device, MIDI device és teljes Setup sor helyett tényleges olvasás:
- GetAudioDeviceInfo: jelenleg megnyitott audioeszköz mód/kimenet/sample rate; nincs nyitott eszköz → warning.
- MIDI-kimeneti slotok neve és API szerinti jelenléte; hiányzó eszközre mutató track hardware output → warning és MIDI control hibasor. Ez nem MIDI visszaigazolás vagy fizikai jelút-teszt.
- Projekt timebase ténylegesen olvasva; FORCE_TIMEBASE mellett beats → warning, Tracks részletben is. Projektet öröklő sáv timebase-e a projekt értékével értékelve. A sor neve Project timebase, nem állítjuk, hogy minden jövőbeli Setup-beállítás teljes auditja kész.
- Updates összegzés ellenőrzés előtt a konkrét verzióadat-hiányt jelzi, nem általános „majd készül”. Az online verzióellenőrzést továbbra is el kell indítani az Updates nézetben.

API referencia: https://www.reaper.fm/sdk/reascript/reascripthelp.html . Minden lekérdezés read-only; eszközbeállítást és projekt timebase-et a Health Check nem ír át.

## Teszt

Lua 5.4 szintaxis és 21 korábbi alapteszt; 10 célzott core regresszió, konténer/átnevezett FX, mindkét base JSFX (régi részleges verzió új pontos hiányzó-channel okkal). Új tesztek: tiltott Off/mandatory On tárolt állapot megőrzésével; sima/átnevezett/normalizált MIDI paraméterek, részleges note/channel megtartása; read-only audio/MIDI/projecttimebase. Setlist modell Note off + TC start on esetén valóban csak TC start oszlop kerül be az időmezőkből. Actual Dear ImGui mouse press/release mind a 11 formátum/típus kombinációban, új Note/TC starttal is. Háromnyelvű 45 nézet és 30 tényleges exportfájl/próba átment.

Natív REAPER/hangkártya és saját külső FX próba itt nem történt; elsőként a képen szereplő saját note-only FX-et nézd meg: note szám látszik, channel hiánya külön szöveggel. Utána nevezd át, a találat maradjon meg. Ellenőrizd a saját MIDI eszköz, audioeszköz és projekt timebase eredményt. RPP mentése szükséges a beállítások megtartásához.
