---
title: Strumento «Area»
---

Lo strumento Area consente di creare, modificare e rimuovere aree.

Per una panoramica del funzionamento delle aree, consulta [Aree](../../areas).

## Azioni

| Mouse                                     | Tocco                           | Azione                                  |
| :---------------------------------------- | :------------------------------ | :-------------------------------------- |
| Trascina da uno spazio vuoto              | Trascina da uno spazio vuoto    | Crea una nuova area                     |
| Trascina all’interno di un’area           | Trascina all’interno di un’area | Sposta l’area e il suo contenuto        |
| Fai clic su un’area                       | Tocca un’area                   | Mostra le maniglie di ridimensionamento |
| Trascina una maniglia                     | Trascina una maniglia           | Ridimensiona l’area                     |
| Trascina con il pulsante centrale premuto | Due dita                        | Sposta la tela                          |
| **Ctrl** + trascinamento                  | Tieni premuto e trascina        | Crea un’area all’interno di un’altra    |
| Clic destro                               | Tieni premuto e rilascia        | Modifica l’area                         |

## Impostazioni {#configuration}

|           Proprietà |  Predefinito  | Descrizione                                                                                                                                                                                                                                                                                                                                                                                                                      |
| ------------------: | :-----------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|         Chiedi nome |     false     | Indica se viene richiesto un nome prima della creazione.                                                                                                                                                                                                                                                                                                                                                         |
|              Colore | Non impostato | Colore facoltativo dell’area.                                                                                                                                                                                                                                                                                                                                                                                    |
|         Predefiniti |    Nessuno    | Preimpostazioni di dimensioni e proporzioni nei controlli dell’area.                                                                                                                                                                                                                                                                                                                                             |
|           Larghezza |      `0`      | Larghezza fissa delle nuove aree. Con il valore `0` l’impostazione viene ignorata.                                                                                                                                                                                                                                                                                                               |
|             Altezza |      `0`      | Altezza fissa delle nuove aree. Con il valore `0` l’impostazione viene ignorata.                                                                                                                                                                                                                                                                                                                 |
| Rapporto dimensioni |      `0`      | Proporzioni fisse delle nuove aree. Scegli una preimpostazione nel selettore o inserisci un valore personalizzato. Il rapporto tra larghezza e altezza determina le proporzioni. Con un valore inferiore a `1` l’area è più alta che larga, con un valore superiore a `1` è più larga che alta. Con il valore `0` l’impostazione viene ignorata. |

Ci sono tre preimpostazioni del rapporto di aspetto:

- Quadrato (1:1)
- Verticale (1/sqrt(2)) corrisponde alle proporzioni di un foglio A4 verticale.
- Orizzontale (sqrt(2)) corrisponde alle proporzioni di un foglio A4 orizzontale.
