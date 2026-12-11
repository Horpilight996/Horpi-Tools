# 0.8.3.3 – rövid ellenőrzés

1. Track roles → MIDI Control Type MIDI → Output kiválasztás → Apply. A Control csoport összes gyermeksávja, a mélyebben lévők is, ugyanazt a MIDI-eszközt kapja. A MIDI-csatornaszám, FX és gyermeksáv egyéb route-jai maradjanak. Csoporton kívüli sáv változatlan.
2. Ugyanaz az Output + Apply az utólag eltérő/új gyermeksávot is egységesíti. Off + Apply minden érintett gyermeksáv MIDI-outputját kikapcsolja. REAPER Undo visszaállítja a teljes előző állapotot. Nincs folyamatos háttérpatch; külön Control Global Apply után a következő Setup Apply újból a közös kimenetet érvényesíti.
3. Marker szerepszínek a 0832 feedback kép bal oldala szerint: Red, Cyan, Turq, Orange, Yellow, Purple, Blue, Green, Black. A régi alapértékek első betöltéskor átkerülnek; Apply/Save + RPP-mentés rögzíti. Más egyedi szín megmarad.
4. Picker Purple = RGB 220,0,255; Magenta = 255,0,255. Külön Violet nincs. Hotkey és Control elrendezés továbbra a már jónak visszajelzett 0832 szerint.

Belső regressziók API-helyettesítéssel sikeresek; az új routing natív ellenőrzése még szükséges.
