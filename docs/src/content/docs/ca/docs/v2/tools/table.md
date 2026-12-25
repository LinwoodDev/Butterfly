---
title: Taula
---

Fes servir l’eina Taula per afegir una quadrícula de cel·les al llenç. Afegeix-la des d’**Afegeix → Superfícies**, selecciona-la i toca un punt buit o fes-hi clic per crear una taula. La taula predeterminada té tres files i tres columnes. La mida inicial depèn del nombre de files i columnes, tret que estableixis una amplada o alçada fixa a les propietats de l’eina.

## Configura l’eina

Torna a seleccionar l’eina Taula per obrir-ne les propietats. Pots definir el nombre de files i columnes, l’amplada i l’alçada, el color de les vores, el gruix i l’estil del traç, el color de farciment i si l’aspecte depèn del zoom. Fes servir el [selector de colors](../../colors/) per triar els colors de les vores i del farciment. Aquests ajustos s’apliquen a les taules que creïs amb aquesta eina.

## Edita una taula existent

- Selecciona una cel·la amb l’eina Taula. Arrossega per sobre de diverses cel·les per seleccionar un interval.
- Obre el menú contextual d’una cel·la per inserir una fila a sobre o a sota, inserir una columna abans o després, o suprimir la fila o la columna de la cel·la. La taula ha de conservar almenys una fila i una columna.
- Obre **Propietats** al menú contextual per canviar el farciment, les vores, l’alçada de la fila o l’amplada de la columna de la cel·la seleccionada. Els canvis en l’alçada de la fila i l’amplada de la columna afecten tota la fila o columna corresponent.
- Selecciona una línia de vora per editar-la sencera. Torna a seleccionar la mateixa línia per editar un sol segment de la vora. Obre **Propietats** per canviar-ne el color, el gruix o l’estil del traç.
- Arrossega una vora interior per canviar la mida de les files o columnes adjacents.

Per modificar tota la taula, selecciona l’element de taula i obre’n les propietats per canviar el nombre de files i columnes, les vores i el farciment. Fes servir l’[eina Selecciona](../select/) per moure la taula o ordenar-la respecte d’altres elements del llenç.

L’eina Taula crea una quadrícula visual. No admet fórmules de full de càlcul ni l’edició de text dins les cel·les. Si necessites text sobre una taula, afegeix-hi [etiquetes](../label/) per separat.

## Configuració

Aquests ajustos s’apliquen a les taules noves. Selecciona una taula existent per editar-ne les propietats.

| Propietat         | Per defecte             | Descripció                                                                                                                                                                   |
| ----------------- | ----------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Files             | 3                       | Nombre inicial de files.                                                                                                                                     |
| Columnes          | 3                       | Nombre inicial de columnes.                                                                                                                                  |
| Amplada           | 0                       | Amplada fixa de la taula. Amb `0` es fa servir l’amplada predeterminada segons les columnes.                                                 |
| Alçada            | 0                       | Alçada fixa de la taula. Amb `0` es fa servir l’alçada predeterminada segons les files.                                                      |
| Vora              | Negre, continu, gruix 1 | Color, gruix i estil del traç de les vores de la taula. Els estils discontinus també permeten ajustar la longitud dels guions i dels espais. |
| Farciment         | Transparent             | Color de fons i valor alfa de la taula.                                                                                                                      |
| Depenent del zoom | Desactivat              | Canvia la mida de les taules en crear-les en funció del zoom.                                                                                                |
