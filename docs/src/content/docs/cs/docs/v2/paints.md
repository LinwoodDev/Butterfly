---
title: Barvy tahů a výplní
---

Nastavení barvy určuje vzhled tahu nebo výplně. U nástrojů [Pero](../tools/pen/), [Tvar](../tools/shape/) a [Polygon](../tools/polygon/) můžete nastavit barvu tahu a případně i výplně. Otevřete vlastnosti nástroje a v nastavení barvy zvolte Jednolitá barva, Přechod, Obrázek nebo SVG.

## Plná barva {#solid-color}

Použije jednu barvu na celý tah nebo výplň. Vyberte ji pomocí [výběru barvy](../colors/). Nástroje, které mohou uzavřít oblast, mají jako počáteční výplň průhlednou jednolitou barvu.

| Majetek    | Výchozí                              | Popis                                                                                                                     |
| ---------- | ------------------------------------ | ------------------------------------------------------------------------------------------------------------------------- |
| Barva      | Černá pro tahy, průhledná pro výplně | Barva vykreslené oblasti.                                                                                 |
| Alfa       | Pro tahy 255, pro výplně 0           | Krytí od zcela průhledné (`0`) po zcela neprůhlednou barvu (`255`). |
| Rozostření | 0                                    | Zjemní okraj vykreslené oblasti.                                                                          |

## Přechod

Vytvoří plynulý přechod mezi barevnými body v lineárním nebo radiálním uspořádání. Když přepnete na přechod, první bod převezme aktuální barvu a hodnotu alfa. Společný posuvník **Alfa** mění hodnotu alfa všech bodů. Jednotlivé body můžete upravit i samostatně.

| Majetek          | Výchozí                                                        | Popis                                                                                                        |
| ---------------- | -------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| Barevné zastávky | Černá v poloze `0`, bílá v poloze `1`                          | Každý bod má posun, barvu a hodnotu alfa. Posun určuje, kde se barva objeví. |
| Alfa             | Pro nový neprůhledný tah 255, při převodu z průhledné výplně 0 | Mění krytí všech bodů v rozsahu od `0` do `255`.                                             |
| Rozostření       | `0`                                                            | Zjemní vykreslený okraj.                                                                     |

### Lineární přechod

Počáteční a koncový bod určují osu přechodu. Souřadnice se vztahují k vykreslovanému prvku. `(0, 0)` je jeho levý horní roh a `(1, 1)` pravý dolní roh.

| Majetek | Výchozí  | Popis                                 |
| ------- | -------- | ------------------------------------- |
| Začít   | `(0, 0)` | Začátek osy přechodu. |
| Ukončit | `(1, 0)` | Konec osy přechodu.   |

### Radiální přechod

Radiální přechod se šíří z vnitřního bodu k vnější kružnici. Polohy se vztahují k vykreslovanému prvku, poloměry k polovině úhlopříčky jeho ohraničujícího obdélníku.

| Majetek         | Výchozí                   | Popis                                                                      |
| --------------- | ------------------------- | -------------------------------------------------------------------------- |
| Uprostřed       | `(0.5, 0.5)`              | Střed vnější kružnice vzhledem k hranicím prvku.           |
| Radius          | `0.5`                     | Poloměr vnější kružnice.                                   |
| Fokální bod     | Vypnuto, použije se střed | Zapnutím můžete vnitřní počáteční bod posunout mimo střed. |
| Poloměr ohniska | `0`                       | Poloměr vnitřní kružnice při zapnutém ohnisku.             |

## Použití obrázků a SVG

Jako zdroj pro vykreslování použijte importovaný rastrový obrázek nebo SVG. Vyberte **Obrázek** nebo **SVG** a poté pomocí možnosti **Import** v nastavení barvy vyberte soubor. Zdroj se uloží s dokumentem.

| Majetek    | Výchozí | Popis                                                                                                |
| ---------- | ------- | ---------------------------------------------------------------------------------------------------- |
| Zdroj      | Nic     | Obrázek nebo SVG pro vykreslenou oblast.                                             |
| Odstín     | Bílá    | Barevný filtr. Bílá s maximální hodnotou alfa zachová původní barvy. |
| Alfa       | 255     | Krytí tónovaného zdroje v rozsahu od `0` do `255`.                                   |
| Měřítko    | `0.25`  | Velikost zdrojového vzoru ve vykreslené oblasti.                                     |
| Rozostření | `0`     | Zjemní vykreslený okraj.                                                             |

Postup vložení obrázku nebo SVG jako samostatného prvku plátna najdete v části [Import](../importing/). Chcete-li obdélníkovou oblast pokrýt linkami nebo tečkami, použijte [nástroj Textura](../tools/texture/). Vzory pro celou stránku se nastavují v části [Pozadí](../background/).
