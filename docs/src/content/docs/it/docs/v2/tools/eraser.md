---
title: Strumento «Gomma»
---

Con questo strumento puoi cancellare gli elementi sul foglio.

## Configurazione

|                   Proprietà |  Predefinito  | Descrizione                                                                                                                                                               |
| --------------------------: | :-----------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
|                    Modalità |     Tratto    | `Tratto` cancella le parti toccate dei tratti e conserva i frammenti restanti. `Tracciato` elimina l’intero tracciato o elemento toccato. |
|             Spessore tratto |       5       | Lo spessore del tratto                                                                                                                                                    |
|              Cancella forme | Tocca ovunque | [Modalità di cancellazione delle forme](#erase-shapes-mode)                                                                                                               |
| Cancella tutti gli elementi |     false     | Permette di cancellare tutti gli elementi, ad esempio immagini e codici a barre, tranne quelli gestiti da Cancella forme.                                 |

### Modalità di cancellazione delle forme {#erase-shapes-mode}

Definisce quale parte di una [forma](../shape) o di un [poligono](../polygon) bisogna toccare per cancellarli.

|                           Modalità | Descrizione                                                                  |
| ---------------------------------: | :--------------------------------------------------------------------------- |
|               Non cancellare forme | La gomma lascia intatte le forme.                            |
| Cancella quando si toccano i bordi | La gomma cancella la forma quando ne tocca un bordo.         |
|   Cancella quando si tocca ovunque | La gomma cancella la forma quando ne tocca un punto interno. |
