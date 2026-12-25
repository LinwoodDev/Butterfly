---
title: Samarbeid
---

:::caution[🧪 Eksperiment]

Denne funksjonen må aktiveres under eksperimenter. Les mer [her](/community/nightly#experiments).
Alt i denne delen kan bli endret.

:::

## Introduksjon

Butterfly har støttet samarbeid siden betaversjonen av 2.0. Det betyr at flere personer kan redigere samme fil samtidig. Dette er nyttig når dere vil jobbe sammen på et dokument.

## Alternativer for samarbeid

Åpne **Alternativer for samarbeid** under **Innstillinger → Atferd**, eller bruk tannhjulknappen når du starter, blir med i eller viser en samarbeidsøkt. Velg **Lagre som standard** for å bruke valgene i fremtidige økter, eller **Lagre for denne sesjonen** for å overstyre dem for gjeldende tilkobling.

- **Synkroniser verktøylinje** deler endringer på verktøylinjen. Dette er av som standard.
- **Synkroniser gjeldende side** følger sidebytter. Dette er av som standard, slik at deltakerne kan jobbe på ulike sider. Endringer oppdateres fortsatt på siden der de ble gjort.
- **Synkroniser gjeldende område** følger områdebytter når **Synkroniser gjeldende side** er på. Dette er av som standard.
- **Vis andres markører** og **Vis forhåndsvisninger i sanntid** styrer hvor mye du ser av andres aktivitet på gjeldende side. Begge er på som standard. Å skjule forhåndsvisninger i sanntid kan gi bedre ytelse på tregere enheter.

Synkronisering av verktøylinje, side og område krever at både avsender og mottaker slår på det aktuelle alternativet. Overstyringer for økten opphører når du kobler fra.

## Swamp

Swamp er en protokoll som lar deg dele dokumentet med andre via en ekstern server. Dette er nyttig når den andre personen er på et annet nettverk enn deg. Serveren formidler bare tilkoblingen og kan ikke lese dataene, siden alt er ende-til-ende-kryptert.

### Sett opp Swamp

Opprett en Swamp-server ved å gå til [nettstedet til Swamp](https://swamp.linwood.dev).
Skriv nå inn serverens URL i samarbeidsvisningen. URL-en bør se slik ut: `wss://example.com` eller `ws://example.com`. Merk at nettversjonen bare tillater sikre tilkoblinger. Sjekk også at serveren kan nås fra internett.

Nå kan du klikke på `Start` for å starte serveren. Bruk lenken du får, til å dele dokumentet med andre. De trenger bare å skrive inn lenken i dialogboksen for tilkobling og klikke på `Connect`. Da kobles de til serveren og kan redigere dokumentet.

Butterfly prøver å koble til som gjest når du klikker på **Koble til** eller åpner en invitasjonslenke. Hvis serveren krever autentisering, åpner Butterfly en dialogboks der du kan angi tilgangstokenet.

For å være vert kan du trenge et token med tillatelse til å opprette rom. For å kreve token av verten og tillate gjester må du konfigurere en autentiseringskilde og angi `SWAMP_AUTH_REQUIRE_CONNECTION=false` og `SWAMP_AUTH_REQUIRE_CREATE=true`. Se [autentiseringsinnstillingene for Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Velg **Husk token for denne serveren** for å lagre et token sikkert etter en vellykket tilkobling. Butterfly husker separate tokener for å være vert og for å bli med. Fjern avmerkingen neste gang du kobler til med et token, for å glemme det. Invitasjonslenker inneholder ikke tilgangstokener.

## WebSocket

Butterfly bruker en WebSocket-server som kjører på datamaskinen din. Serveren må være tilgjengelig fra internett eller lokalnettverket. Klienten kobler seg til denne serveren. Serveren synkroniserer alle endringer og hendelser med alle klienter.

### Sett opp serveren

:::note

Serverfunksjonen er ikke tilgjengelig i nettversjonen.

:::

Aktiver først samarbeid under eksperimenter i innstillingene. Åpne deretter dokumentet du vil dele. Klikk så på deleknappen øverst til venstre, til høyre for tittelen. Da åpnes en dialogboks. Klikk på `Start server`.

Som standard lytter serveren på port `28005` på alle nettverksgrensesnitt. Du kan endre dette i dialogboksen. Kontroller at klienten har tilgang til serveren.
På lokalnettverket bør dette fungere uten videre oppsett. For å få tilgang til serveren fra internett må du videresende porten i ruteren. Du kan lese mer om dette [her](https://en.wikipedia.org/wiki/Port_forwarding/).

Hvis du ikke kan videresende porten, kan du bruke en tjeneste som [ngrok](https://ngrok.com/). Da opprettes det en tunnel til den lokale serveren. Dette er nyttig når du vil dele dokumentet med andre.

Med ngrok ser kommandoen slik ut:

```bash
ngrok http 28005
```

### Koble til serveren

Nå må du koble til serveren. Gå til startsiden og klikk på plussknappen som om du skulle opprette et nytt dokument. Der ser du et nytt menyvalg som heter `Connect`.

Klikk på det for å åpne en dialogboks. Skriv inn URL-en for tilkoblingen her.
Hvis dere er på samme nettverk, kan du bruke den lokale IP-adressen til datamaskinen som kjører serveren.
URL-en bør se slik ut: `ws://{ip}:28005`. Bytt ut `{ip}` med datamaskinens IP-adresse. Du finner IP-adressen med kommandoen `ipconfig` i Windows eller `ifconfig` i Linux. På Android finner du IP-adressen i Wi-Fi-innstillingene.

Hvis dere er på forskjellige nettverk, må du bruke datamaskinens offentlige IP-adresse. Du finner den ved å søke etter `what is my IP` i søkemotoren du foretrekker. URL-en bør se ut som ovenfor, men med den offentlige IP-adressen.

Hvis du bruker ngrok, er oppsettet litt annerledes. Bytt ut `https` med `wss` og legg til porten `:28005` til slutt. URL-en bør se slik ut: `wss://{random}:28005`. Erstatt den tilfeldige delen med den du får fra ngrok.
