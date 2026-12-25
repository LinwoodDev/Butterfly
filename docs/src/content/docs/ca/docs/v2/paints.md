---
title: Pintures
---

La pintura determina l’aspecte d’un traç o farciment. Les eines [Bolígraf](../tools/pen/), [Forma](../tools/shape/) i [Polígon](../tools/polygon/) ofereixen ajustos de pintura per al traç i, si escau, per al farciment. Obre les propietats de l’eina i tria Color llis, Degradat, Imatge o SVG al control de pintura.

## Color uniforme {#solid-color}

Fes servir un sol color per a tot el traç o farciment. Tria’l amb el [selector de colors](../colors/). El farciment inicial de les eines que permeten tancar una àrea és un color llis transparent.

| Propietat     | Per defecte                                           | Descripció                                                                                                   |
| ------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| Color         | Negre per als traços i transparent per als farciments | Color de la regió pintada.                                                                   |
| Alfa          | 255 per als traços i 0 per als farciments             | Opacitat des de transparent (`0`) fins a opac (`255`). |
| Desenfocament | 0                                                     | Suavitza la vora de la regió pintada.                                                        |

## Degradat

Combina els colors de les parades amb una disposició lineal o radial. Quan canvies una pintura existent per un degradat, la primera parada adopta el color i el valor alfa actuals. El control lliscant general **Alfa** canvia el valor alfa de totes les parades. També pots editar cada parada per separat.

| Propietat      | Per defecte                                                          | Descripció                                                                                                                               |
| -------------- | -------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------- |
| Punts de color | Negre a `0` i blanc a `1`                                            | Cada parada té un desplaçament, un color i un valor alfa. El desplaçament determina on apareix el color. |
| Alfa           | 255 per a un traç opac nou i 0 en convertir un farciment transparent | Canvia l’opacitat de totes les parades, de `0` a `255`.                                                                  |
| Desenfocament  | `0`                                                                  | Suavitza la vora pintada.                                                                                                |

### Degradat lineal

Les posicions inicial i final defineixen l’eix del degradat. Les coordenades són relatives a l’element pintat: `(0, 0)` és la cantonada superior esquerra i `(1, 1)` la inferior dreta.

| Propietat | Per defecte | Descripció                                   |
| --------- | ----------- | -------------------------------------------- |
| Inicia    | `(0, 0)`    | Inici de l’eix del degradat. |
| Final     | `(1, 0)`    | Final de l’eix del degradat. |

### Degradat radial

Un degradat radial s’estén des d’un punt interior cap a un cercle exterior. Les posicions són relatives a l’element pintat i els radis a la meitat de la diagonal del rectangle que el delimita.

| Propietat  | Per defecte                        | Descripció                                                                             |
| ---------- | ---------------------------------- | -------------------------------------------------------------------------------------- |
| Centre     | `(0.5, 0.5)`                       | Centre del cercle exterior respecte dels límits de l’element.          |
| Radi       | `0.5`                              | Radi del cercle exterior.                                              |
| Punt focal | Desactivat, es fa servir el centre | Activa aquesta opció per allunyar del centre el punt d’inici interior. |
| Radi focal | `0`                                | Radi del cercle interior quan el punt focal està activat.              |

## Pintura amb imatges i SVG

Fes servir una imatge de mapa de bits o un SVG importat com a font de pintura. Selecciona **Imatge** o **SVG** i fes servir **Importa** als controls de pintura per triar un fitxer. La font es desa amb el document.

| Propietat     | Per defecte | Descripció                                                                                                       |
| ------------- | ----------- | ---------------------------------------------------------------------------------------------------------------- |
| Font          | Cap         | Imatge o SVG que es farà servir a la regió pintada.                                              |
| Tonalitat     | Blanc       | Filtre de color. El blanc amb el valor alfa màxim conserva els colors originals. |
| Alfa          | 255         | Opacitat de la font tenyida, de `0` a `255`.                                                     |
| Escala        | `0.25`      | Mida del patró d’origen a la regió pintada.                                                      |
| Desenfocament | `0`         | Suavitza la vora pintada.                                                                        |

Per col·locar una imatge o un SVG com a element independent del llenç, consulta [Importació](../importing/). Per cobrir una regió rectangular amb un patró de línies o punts, fes servir l’[eina Textura](../tools/texture/). Els patrons de tota la pàgina es configuren a [Fons](../background/).
