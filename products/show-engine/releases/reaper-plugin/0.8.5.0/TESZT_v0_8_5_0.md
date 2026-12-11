# 0.8.5.0 – mit nézz meg REAPERben?

Az új Lua-t indítsd, egyszerre egy ShowEngine példánnyal. Az átalakítást a
show egy másolatán próbáld; az elfogadott 0.8.4.3 kód megmaradt.

1. **Indulás és választás:** a régi show nyíljon meg. Ha a gépi és showban
   mentett Setup eltér, választhass közöttük. Show választás ne írja át a
   gépi Setupot. Show setup → Setup választása gombbal újra is kipróbálható.
2. **Show és gépi adatok:** két RPP között váltva a band/venue, szerepnevek,
   marker-színek és dal-defaultok saját showhoz tartozzanak. Gépi választással
   a mappák, GUI/playback és konkrét kimenetek a gépről töltődjenek.
3. **Mentés:** Setup módosítás → Apply vagy Save, majd REAPER Ctrl+S és
   újranyitás. Create/Edit mentett TC/BPM/Click defaultok is maradjanak meg.
   Show setup → Gépi Setup mentése az alkalmazott gépi értékeket menti
   a REAPER resource mappa Data/ShowEngine/setup.se-setup fájljába;
   második mentéskor a korábbi .previous fájlban megmarad.
4. **Setup import/export:** alkalmazott Setup exportálása, mező módosítása,
   import → a régi érték a draftban látszik. Cancel után maradjon a korábbi
   alkalmazott állapot. Újbóli import és Apply/Save után váljon érvényessé;
   a show tartós mentéséhez Ctrl+S. Ez kizárólag Setup, nem média/setlist-export.
5. **Indulási jelentés:** meglévő show/egyéb projekt kapjon jelentést;
   a Setup gombok a megfelelő oldalra vigyenek. Üres projekt ne alakítson
   át semmit magától. Show setupból a jelentés ismét megnyitható.
6. **Átalakítás:** egy nem-SE, névvel ellátott és nem átfedő régiózott projekt
   csak a külön gombbal alakuljon át. Médiahely/hossz, régió és tempó maradjon;
   a meglévő cue markerek ne tűnjenek el. Lejátszás közben tiltott.
   Utána ellenőrizhető a REAPER Undo is. Mentéshez Ctrl+S.
7. **Defaultok/start-marker:** SE projekten az engedélyezett safety Time
   alapot/autostretch értéket kezeljen. Leállítva régiómozgatás után a hozzá
   kapcsolt start marker kövesse; más cue ne mozduljon. Ez SE futása alatti
   kapcsolat, bezárt SE mellett nem natív REAPER-lock. SWS nélkül a projekt
   timebase javítási igénye maradjon látható. Meglévő item lock megmarad.
8. **Apró polish:** Aboutban Health balra, Help jobbra, azonos sorban.

Másik gépen a mentett output azonosítókat nem lehet biztosan megfeleltetni:
a jelentés után Track rolesban válaszd az ottani eszközt és Apply.
OSC még nincs bekötve. Belső ellenőrzések sikeresek, natív REAPER 7.82 próba
nem történt; itt a saját showval tapasztalt működés a lényeg.
