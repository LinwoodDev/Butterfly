---
title: Area
---

Met die gebiedsgereedskap kan jy gebiede skep, redigeer en verwyder.

Sien [Gebiede](../../areas) vir ’n oorsig van hoe gebiede werk.

## Aksies

| Muis                                         | Raak                    | Aksie                                          |
| :------------------------------------------- | :---------------------- | :--------------------------------------------- |
| Sleep vanaf ’n leë plek                      | Sleep vanaf ’n leë plek | Skep ’n nuwe gebied                            |
| Sleep binne ’n gebied                        | Sleep binne ’n gebied   | Skuif die gebied en sy inhoud                  |
| Klik op ’n gebied                            | Tik op ’n gebied        | Wys die handvatsels om die grootte te verander |
| Sleep ’n handvatsel                          | Sleep ’n handvatsel     | Verander die grootte van die gebied            |
| Sleep met die middelste muisknoppie ingedruk | Twee vingers            | Skuif die doek                                 |
| **Ctrl** + sleep                             | Druk lank en sleep      | Skep ’n gebied binne ’n ander gebied           |
| Regsklik                                     | Druk lank en laat los   | Redigeer die gebied                            |

## Instellings {#configuration}

|          Eienskap |     Verstek    | Beskrywing                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| ----------------: | :------------: | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|      Vra vir naam |      false     | Of jy voor die skepping om ’n naam gevra word.                                                                                                                                                                                                                                                                                                                                                                                                                    |
|             Kleur | Nie gestel nie | Opsionele kleur waarin die gebied vertoon word.                                                                                                                                                                                                                                                                                                                                                                                                                   |
| Voorafinstellings |      geen      | Voorafinstellings vir grootte en aspekverhouding by die kontroles vir gebiedsgrootte.                                                                                                                                                                                                                                                                                                                                                                             |
|             Wydte |       `0`      | Die vaste wydte van nuwe gebiede. As die waarde `0` is, word hierdie instelling geïgnoreer.                                                                                                                                                                                                                                                                                                                                                       |
|            Hoogte |       `0`      | Die vaste hoogte van nuwe gebiede. As die waarde `0` is, word hierdie instelling geïgnoreer.                                                                                                                                                                                                                                                                                                                                                      |
|   Aspekverhouding |       `0`      | Die vaste aspekverhouding van nuwe gebiede. Kies ’n voorafinstelling uit die groep knoppies of voer ’n pasgemaakte waarde in die invoerveld in. Die aspekverhouding is die wydte gedeel deur die hoogte. By waardes kleiner as `1` is die gebied hoër as wat dit breed is, en by waardes groter as `1` is dit breër as wat dit hoog is. As die waarde `0` is, word hierdie instelling geïgnoreer. |

Daar is drie vooraf ingestelde aspekverhoudings:

- Vierkant (1:1)
- Portretformaat (1/sqrt(2)) - Die verstekaspekverhouding van ’n A4-bladsy in portretformaat.
- Landskapformaat (sqrt(2)) - Die verstekaspekverhouding van ’n A4-bladsy in landskapformaat.
