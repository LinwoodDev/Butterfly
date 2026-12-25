---
title: Toll
---

Ezzel az eszközzel vonásokat rajzolhat a végtelen vászonra!

A vonások a tollal rajzolt vonalak.

Az eszköz tulajdonságainál válasszon egyszínű festést, színátmenetet, képet vagy SVG-t a körvonalhoz és a kitöltéshez. Az egyes típusok beállításait a [Festés](../../paints/) részben találja.

A Toll eszköznek számos tulajdonsága van, így akár szövegkiemelőt is készíthet belőle!

## A ~~toll~~ szövegkiemelő használata

Igény szerint a Toll eszközt szövegkiemelőként is használhatja!

### Kövesse a lépéseket, vagy nézze meg az alábbi videót

Először adjon hozzá egy új Toll eszközt az eszköztárhoz

1. Nyomja meg a + gombot az eszköztáron!
2. Adjon hozzá egy tollat
3. Az új toll áthelyezéséhez tartsa nyomva az ikonját
   - Megjegyzés: eszköz áthelyezésekor módosítsa a Viselkedés lap beállításait, hogy
     minden bevitelnél a megfelelő eszköz váljon aktívvá

Ezután módosítsa az új tollat

1. Az új toll ismételt megnyomásával nyissa meg a tulajdonságpanelt
2. A toll átnevezéséhez koppintson duplán az eszköz nevére.
3. Miután átnevezte a tollat szövegkiemelőre, nyomja meg az ikont, és cserélje le
   a szövegkiemelő ikonjára

Ezzel elkészült az eszköz megjelenésének módosítása. Most következhetnek a tulajdonságok!

1. Állítsa a vonalvastagságot nagy értékre, például 50-re.
   Elvégre a szövegkiemelő vastag vonalakat húz
2. Állítsa a vékonyítást 0-ra.  
   A szövegkiemelő vonalvastagsága állandó.
3. A simítást is állítsa 0-ra.  
   A szövegkiemelők nem simítják a vonásokat.
4. Állítsa a vonalvezetés stabilizálását a legnagyobb értékre (1),  
   hogy a szövegkiemelő egyenesebb vonalakat húzzon :]
5. Állítsa a [festés alfaértékét](../../paints/#solid-color) 50-re vagy hasonló értékre.
   így láthatók maradnak a kiemelés alatti vonások.

### A videó a fenti lépéseket mutatja be

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  A böngészője nem támogatja a videócímkét.
</video>

**Gratulálunk, elkészült a szövegkiemelője!**

## Beállítások

|       Tulajdonság |                        Alapértelmezett                        | Leírás                                                                                                                                       |
| ----------------: | :-----------------------------------------------------------: | :------------------------------------------------------------------------------------------------------------------------------------------- |
|     Nagyításfüggő |                             false                             | A nagyítás mértékétől függően módosítja a vonalvastagságot.                                                                  |
| Görbék egyesítése |                             false                             | Az összes érintett vonást egyetlen útvonalba egyesíti                                                                                        |
| Alakzatfelismerés | false (késleltetés: 0,5 s) | Rajzolás közben megpróbálja felismerni az alakzatokat. Felismeréskor a rajzot a megfelelő alakzatra cseréli. |
|         Vastagság |                               5                               | Vastagság                                                                                                                                    |
|        Vékonyítás |                      0.4                      | A nyomás hatása a vonalvastagságra                                                                                                           |
|           Simítás |                      0.5                      | Kisimítja a vonás széleit.                                                                                                   |
| Vonalstabilizálás |                      0.3                      | Milyen szorosan kövesse a toll az egér mozgását.                                                                             |
|         Tollvonás |              Egyszínű (fekete)             | A toll útvonala mentén alkalmazott [festés](../../paints/).                                                                  |
|          Kitöltés |             Egyszínű (átlátszó)            | A zárt útvonalon belül alkalmazott [festés](../../paints/).                                                                  |
