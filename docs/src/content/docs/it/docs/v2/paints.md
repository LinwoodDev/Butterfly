---
title: Tratti e riempimenti
---

Le impostazioni di pittura determinano l’aspetto di un tratto o di un riempimento. Gli strumenti [Penna](../tools/pen/), [Forma](../tools/shape/) e [Poligono](../tools/polygon/) offrono impostazioni di pittura per il tratto e, quando previsto, per il riempimento. Apri le proprietà dello strumento e scegli Colore uniforme, Sfumatura, Immagine o SVG nel controllo di pittura.

## Colore uniforme {#solid-color}

Usa un solo colore per l’intero tratto o riempimento. Sceglilo con il [selettore dei colori](../colors/). Per gli strumenti che possono racchiudere un’area, il riempimento iniziale è un colore uniforme trasparente.

| Proprietà | Predefinito                                      | Descrizione                                                                                         |
| --------- | ------------------------------------------------ | --------------------------------------------------------------------------------------------------- |
| Colore    | Nero per i tratti, trasparente per i riempimenti | Colore della zona dipinta.                                                          |
| Alfa      | 255 per i tratti, 0 per i riempimenti            | Opacità da trasparente (`0`) a opaco (`255`). |
| Sfocatura | 0                                                | Ammorbidisce il bordo della zona dipinta.                                           |

## Gradiente

Sfuma i colori tra i punti di arresto con una disposizione lineare o radiale. Quando passi a una sfumatura, il primo punto di arresto eredita il colore e il valore alfa correnti. Il cursore generale **Alfa** cambia il valore alfa di tutti i punti di arresto. Puoi regolarli anche singolarmente.

| Proprietà      | Predefinito                                                                        | Descrizione                                                                                                                                         |
| -------------- | ---------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| Arresto colore | Nero a `0`, bianco a `1`                                                           | Ogni punto di arresto ha una posizione, un colore e un valore alfa. La posizione stabilisce dove compare il colore. |
| Alfa           | 255 per un nuovo tratto opaco, 0 dopo la conversione di un riempimento trasparente | Modifica l’opacità di tutti i punti di arresto da `0` a `255`.                                                                      |
| Sfocatura      | `0`                                                                                | Ammorbidisce il bordo dipinto.                                                                                                      |

### Sfumatura lineare

Le posizioni iniziale e finale definiscono l’asse della sfumatura. Le coordinate sono relative all’elemento dipinto. `(0, 0)` indica l’angolo superiore sinistro e `(1, 1)` quello inferiore destro.

| Proprietà | Predefinito | Descrizione                                       |
| --------- | ----------- | ------------------------------------------------- |
| Inizia    | `(0, 0)`    | Inizio dell’asse della sfumatura. |
| Fine      | `(1, 0)`    | Fine dell’asse della sfumatura.   |

### Sfumatura radiale

Una sfumatura radiale si estende da un punto interno verso un cerchio esterno. Le posizioni sono relative all’elemento dipinto e i raggi a metà della diagonale del suo riquadro di delimitazione.

| Proprietà     | Predefinito                   | Descrizione                                                                                         |
| ------------- | ----------------------------- | --------------------------------------------------------------------------------------------------- |
| Centro        | `(0.5, 0.5)`                  | Centro del cerchio esterno rispetto ai limiti dell’elemento.                        |
| Radius        | `0.5`                         | Raggio del cerchio esterno.                                                         |
| Punto focale  | Disattivato, si usa il centro | Attiva questa opzione per spostare il punto di partenza interno rispetto al centro. |
| Raggio focale | `0`                           | Raggio del cerchio interno quando il punto focale è attivo.                         |

## Immagini e SVG come sorgenti di pittura

Usa un’immagine raster o un SVG importato come sorgente di pittura. Scegli **Immagine** o **SVG**, quindi usa **Importa** nei controlli di pittura per selezionare un file. La sorgente viene salvata insieme al documento.

| Proprietà | Predefinito | Descrizione                                                                                                   |
| --------- | ----------- | ------------------------------------------------------------------------------------------------------------- |
| Fonte     | Nessuno     | Immagine o SVG da usare nella zona dipinta.                                                   |
| Tinta     | Bianco      | Filtro colore. Il bianco con valore alfa massimo conserva i colori originali. |
| Alfa      | 255         | Opacità della sorgente colorata, da `0` a `255`.                                              |
| Scala     | `0.25`      | Dimensioni del motivo di origine nella zona dipinta.                                          |
| Sfocatura | `0`         | Ammorbidisce il bordo dipinto.                                                                |

Per posizionare un’immagine o un SVG come elemento separato sulla tela, consulta [Importazione](../importing/). Per coprire un’area rettangolare con righe o punti, usa lo [strumento Texture](../tools/texture/). I motivi che coprono l’intera pagina si configurano in [Sfondo](../background/).
