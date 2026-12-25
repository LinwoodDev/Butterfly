---
title: Compatibilitat amb llapis digitals
---

Aquesta pàgina descriu el funcionament actual de l’entrada amb llapis digital a Butterfly.

## Plataformes compatibles

- **Android i dispositius mòbils:** és on funciona millor el llapis digital i on actualment té més suport.
- **Escriptori (Linux):** les funcions del llapis digital estan limitades actualment per la compatibilitat de Flutter amb aquest tipus d’entrada.
- **Web:** sovint és una bona alternativa si el llapis digital funciona de manera irregular a l’escriptori.

## Configuració del llapis digital

Trobaràs les opcions del llapis digital a **Configuració → Entrada → Llapis digital**:

Consulta [Configuració](../settings/#inputs-and-view) per conèixer els altres controls d’entrada i de visualització.

- **Entrada només amb llapis digital** (modificada a la versió 2.5): ajuda a evitar que dibuixis accidentalment amb els dits o en tocar la pantalla mentre fas servir el llapis.
- **Commutador de mode només amb llapis en detectar un llapis digital:** quan es detecta un llapis digital, s’activa un commutador ràpid per a aquest mode. Pots desactivar-lo a **Configuració → Entrada → Llapis digital**.
- **Ignora la pressió:** útil quan les dades de pressió no són fiables. Aquesta opció ajuda quan el Firefox indica una pressió incorrecta en el primer contacte.
- **Prova d’entrada:** permet comprovar quins esdeveniments del punter o del llapis comunica el dispositiu en aquell moment.

## Dreceres del llapis digital i prova del punter

Butterfly admet dreceres del llapis digital. Les assignacions dels botons poden variar segons el dispositiu i el sistema operatiu. Si les dreceres no funcionen com esperes, obre primer **Prova d’entrada** i comprova els valors dels botons:

Pots assignar els botons als [activadors d’eines i a les accions del document](../shortcuts/#tool-activators).

- El **botó principal** sol aparèixer com a `10` (`2`)
- El **botó secundari** sol aparèixer com a `100` (`4`) o `100000` (`32`)

Aquests valors corresponen als bits dels indicadors dels botons del punter.

## Limitacions conegudes de l’entorn de desenvolupament

Alguns problemes amb el llapis digital provenen de la gestió de les entrades de Flutter i no directament de Butterfly.

- Problema de seguiment del S Pen a l’Android: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problema amb el llapis digital al Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Si t’afecta algun d’aquests problemes, informa’n igualment a les incidències de Butterfly i indica la plataforma, el model del dispositiu i la versió de l’aplicació.
