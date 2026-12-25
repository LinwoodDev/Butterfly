---
title: Støtte for digital penn
---

Her finner du en oversikt over hvordan digitale penner fungerer i Butterfly i dag.

## Støttede plattformer

- **Android / mobil:** Her fungerer digital penn best og har mest støtte i dag.
- **Skrivebord (Linux):** Bruk av digital penn begrenses foreløpig av inndatastøtten i Flutter.
- **Nett:** Ofte et godt alternativ når den digitale pennen fungerer ustabilt i skrivebordsappen.

## Innstillinger for digital penn

Du finner valgene for digital penn under **Innstillinger → Inndata → Digital penn**:

Se [Innstillinger](../settings/#inputs-and-view) for de andre kontrollene for inndata og visning.

- **Bare digital penn** (endret i 2.5): Bidrar til å unngå at du tegner med fingrene ved et uhell når du bruker digital penn.
- **Bryter for bare digital penn ved registrering av penn:** Når en digital penn registreres, aktiveres en hurtigbryter for bare digital penn. Du kan fortsatt deaktivere den under **Innstillinger → Inndata → Digital penn**.
- **Ignorer trykk:** Nyttig når trykkdataene er upålitelige. Dette hjelper i tilfeller der Firefox rapporterer feil trykk ved første berøring.
- **Inndatatest:** Lar deg kontrollere hvilke peker- og pennehendelser enheten rapporterer nå.

## Pennesnarveier og pekertest

Butterfly støtter snarveier for digitale penner. Knappetilordningene kan variere med enhet og operativsystem. Hvis snarveiene ikke virker som forventet, åpner du først **Inndatatest** og sjekker knappeverdiene:

Du kan knytte knappene til [verktøyaktivering og dokumenthandlinger](../shortcuts/#tool-activators).

- **Hovedknappen** vises vanligvis som `10` (`2`)
- **Den andre knappen** vises vanligvis som `100` (`4`) eller `100000` (`32`)

Disse verdiene er bitmønstre fra flaggene for pekerknapper.

## Kjente begrensninger i rammeverket

Enkelte problemer med digital penn skyldes hvordan Flutter håndterer inndata, og oppstår utenfor selve Butterfly.

- Problem med sporing av S Pen på Android: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problem med digital penn på Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Hvis dette gjelder deg, ber vi deg likevel melde fra i sakssystemet til Butterfly med plattform, enhetsmodell og appversjon.
