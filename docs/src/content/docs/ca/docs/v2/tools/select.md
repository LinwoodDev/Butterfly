---
title: Seleccioneu l'eina
---

Amb l’eina Selecciona, tria un o més elements del llenç per moure’ls, canviar-ne la mida o obrir-ne el [menú contextual](../../context_menu). Tria el mode **Rectangle** per arrossegar una selecció rectangular o el mode **Llaç** per resseguir un contorn irregular.

Després de seleccionar un element, obre’n les propietats per editar valors com ara la posició i la rotació. El menú contextual ofereix accions del porta-retalls, d’ordenació, de capes, de col·leccions i d’exportació. Si mantens premut un punt buit del llenç, hi podràs enganxar el contingut del porta-retalls.

## Configuració

| Propietat                     |     Per defecte     | Descripció                                                                                                                         |
| ----------------------------- | :-----------------: | ---------------------------------------------------------------------------------------------------------------------------------- |
| Mode                          |      Rectangle      | Mode de selecció. Pots triar Rectangle o Llaç                                                                      |
| Mode de detecció              | Toca qualsevol punt | [Mode de selecció de formes](#hit-mode)                                                                                            |
| Redimensionament proporcional |          —          | Desplega aquesta secció per triar quines parts dels elements seleccionats han de canviar de mida proporcionalment. |

La secció **Canvi de mida proporcional** conté dues opcions independents:

| Opció                       | Per defecte | Descripció                                                                                                                                                                                 |
| --------------------------- | :---------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Mantén la relació d’aspecte |  Desactivat | Conserva les proporcions dels elements seleccionats en canviar-ne la mida. Si està desactivada, mantén premuda la tecla Maj per conservar les proporcions. |
| Escala el gruix dels traços |  Desactivat | Ajusta proporcionalment el gruix dels traços dels elements en canviar-ne la mida.                                                                                          |

El cadenat del contorn de selecció només limita el moviment. No afecta la conservació de les proporcions.

### Mode de detecció {#hit-mode}

Determina quina part d’un element cal tocar per seleccionar-lo.

Tingues en compte que les opcions Toca les vores i Toca qualsevol punt només s’apliquen a les [formes](../shape)
i als [polígons](../polygon).

|                               Mode | Descripció                                                                                    |
| ---------------------------------: | :-------------------------------------------------------------------------------------------- |
|                  Selecció completa | La regió seleccionada ha d’incloure tot l’element.                            |
|        Selecciona en tocar la vora | La forma se selecciona quan la regió seleccionada talla alguna de les vores.  |
| Selecciona en tocar qualsevol punt | La forma se selecciona si qualsevol part queda dins de la regió seleccionada. |
