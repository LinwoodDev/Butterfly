---
title: Preguntes freqüents
---

Aquí tens algunes de les preguntes més freqüents.

## Web

### Com instal·lo la versió web?

Pots instal·lar la versió web fent clic al botó d’instal·lació de la barra de títol.
Després podràs fer servir l’aplicació sense connexió.

### Butterfly no es carrega al Brave

Si fas servir Brave i has triat el mode «Agressiu» per al bloqueig de l’empremta digital als escuts, canvia’l a «Estàndard» o activa només el bloqueig de l’empremta digital.
Fes clic a la icona de l’escut de la barra d’adreces per canviar aquesta opció.
Prova d’actualitzar el navegador a la darrera versió.

## Mòbil

### No es reconeix l’S Pen

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Consulta [Compatibilitat amb llapis digitals](/docs/v2/stylus-support/) per saber com funciona actualment i quines solucions provisionals hi ha.

Faig servir el sistema d’entrada que proporciona Flutter.
Pots seguir la incidència a [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly va lent

Amb cada actualització optimitzem Butterfly, però de vegades el problema pot venir del dispositiu.

1. Primer, desactiva el mode d’estalvi d’energia del dispositiu.
2. A continuació, tria la freqüència d’actualització de pantalla més alta disponible, si el dispositiu ho permet

Així, Butterfly pot actualitzar la pantalla més de pressa i respondre amb més agilitat.

Si aquests passos no et serveixen, comunica’ns el problema a Matrix (recomanat), Discord o GitHub.

### Butterfly es reinicia en segon pla

Desactiva l’optimització de la bateria per a Butterfly.  
Per estalviar energia, l’optimització de la bateria impedeix que les aplicacions funcionin amb normalitat en segon pla.

Samsung, entre altres marques, sol restringir molt el consum de bateria de les aplicacions que fallen sovint o sobreescalfen el dispositiu.

Si no saps com desactivar l’optimització de la bateria per a Butterfly, aquest lloc web et pot ajudar: [Dont kill my app!](https://dontkillmyapp.com/)

### Compatibilitat amb iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterfly està disponible en versió preliminar per a iOS. Fes clic [aquí](https://butterfly.linwood.dev/downloads/ios) per baixar-la. Consulta [aquí](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878) per què no està disponible a l’App Store.

## Escriptori

### No es reconeix el llapis digital

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

A [Compatibilitat amb llapis digitals](/docs/v2/stylus-support/) trobaràs el funcionament actual, la configuració i els enllaços a les incidències.

Faig servir el sistema d’entrada que proporciona Flutter.
Ja hi ha incidències obertes per fer-ne el seguiment:
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Aquestes incidències ja fa temps que estan obertes. De moment, la versió web hauria de funcionar bé.
