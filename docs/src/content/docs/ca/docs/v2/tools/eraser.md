---
title: Eina «Esborrador»
---

Amb aquesta eina pots esborrar els elements del paper.

## Configuració

|                 Propietat |     Per defecte     | Descripció                                                                                                                                                                 |
| ------------------------: | :-----------------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|                      Mode |         Traç        | `Stroke` retalla les parts dels traços que toques i en conserva els fragments restants. `Path` elimina tot el traçat o element que toques. |
|          Amplada del traç |          5          | Amplada del traç                                                                                                                                                           |
|        Esborra les formes | Toca qualsevol punt | [Mode d’esborrament de formes](#erase-shapes-mode)                                                                                                                         |
| Esborra tots els elements |        false        | Permet esborrar tots els elements, com ara imatges i codis de barres, llevat dels que es descriuen a l’apartat d’esborrament de formes.                    |

### Mode d’esborrament de formes {#erase-shapes-mode}

Determina quina part d’una [forma](../shape) o d’un [polígon](../polygon) cal tocar per
esborrar-lo.

|                            Mode | Descripció                                                                                       |
| ------------------------------: | :----------------------------------------------------------------------------------------------- |
|          No esborris les formes | L’esborrador no afecta les formes.                                               |
|        Esborra en tocar la vora | La forma s’esborra quan l’esborrador en toca qualsevol vora.                     |
| Esborra en tocar qualsevol punt | La forma s’esborra quan fas servir l’esborrador en qualsevol punt de l’interior. |
