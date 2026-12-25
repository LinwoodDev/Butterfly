---
title: Samarbejde
---

:::caution[🧪 Eksperiment]

Funktionen skal slås til under eksperimenter. Læs mere [her](/community/nightly#experiments).
Alt i dette afsnit kan ændre sig.

:::

## Indledning

Butterfly har understøttet samarbejde siden version 2.0 beta. Flere personer kan dermed redigere den samme fil samtidigt. Det er praktisk, når I arbejder sammen om et dokument.

## Valgmuligheder for samarbejde

Åbn **Samarbejdsindstillinger** under **Indstillinger → Adfærd**, eller brug tandhjulet, når du starter, tilslutter dig eller ser en session. Vælg **Gem som standard** for fremtidige sessioner eller **Gem for denne session** for kun at ændre den aktuelle forbindelse.

- **Synkroniser værktøjslinje** deler ændringer på værktøjslinjen. Det er som standard slået fra.
- **Synkroniser aktuel side** følger sideskift. Det er som standard slået fra, så deltagerne kan arbejde på forskellige sider. Ændringer vises stadig på den side, hvor de blev foretaget.
- **Synkroniser aktuelt område** følger områdeskift, når **Synkroniser aktuel side** er slået til. Det er som standard slået fra.
- **Vis samarbejdspartneres markører** og **Vis liveeksempler** styrer, hvilke aktiviteter du ser på den aktuelle side. Begge er som standard slået til. Skjul liveeksempler for at forbedre ydeevnen på langsomme enheder.

Synkronisering af værktøjslinje, side og område kræver, at både afsender og modtager slår den relevante indstilling til. Sessionsindstillinger ophører, når forbindelsen afbrydes.

## Swamp

Swamp er en protokol til at dele dokumenter med andre via en fjernserver. Det er praktisk, hvis den anden person er på et andet netværk. Serveren formidler kun forbindelsen. Alle data er ende-til-ende-krypterede, så serveren kan ikke læse dem.

### Konfigurer Swamp

Opret en Swamp-server på [Swamps websted](https://swamp.linwood.dev).
Indtast nu serverens URL i samarbejdsvisningen. Adressen skal se sådan ud: `wss://example.com` eller `ws://example.com`. Webversionen tillader kun sikre forbindelser. Kontrollér også, at serveren kan nås fra internettet.

Klik på `Start` for at starte serveren. Brug det viste link til at dele dokumentet med andre. De skal blot indsætte linket i forbindelsesdialogen og klikke på `Opret forbindelse`. Så får de forbindelse til serveren og kan redigere dokumentet.

Butterfly forsøger at deltage som gæst, når du klikker på **Opret forbindelse** eller åbner et invitationslink. Hvis serveren kræver godkendelse, åbner Butterfly en dialogboks til dit adgangstoken.

Som vært kan du få brug for et token med tilladelse til at oprette rum. For at kræve et token af værten og tillade gæster skal du vælge en godkendelseskilde og indstille `SWAMP_AUTH_REQUIRE_CONNECTION=false` og `SWAMP_AUTH_REQUIRE_CREATE=true`. Se [Swamps godkendelsesindstillinger](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Vælg **Husk token for denne server** for at gemme tokenet sikkert efter oprettet forbindelse. Butterfly husker tokens til værter og deltagere hver for sig. Fjern markeringen næste gang du bruger tokenet, hvis det skal glemmes. Invitationslinks indeholder ikke adgangstokens.

## WebSocket

Butterfly bruger en WebSocket-server, som kører på din computer. Serveren skal være tilgængelig fra internettet eller dit lokale netværk. Klienten opretter forbindelse til denne server. Serveren synkroniserer alle ændringer og hændelser med alle klienter.

### Konfigurer serveren

:::note

Serverfunktionen er ikke tilgængelig i webversionen.

:::

Slå først eksperimentet med samarbejde til i indstillingerne. Åbn derefter det dokument, du vil dele. Klik på delingsknappen til højre for titlen i øverste venstre hjørne. Der åbnes en dialogboks. Klik på `Start server`.

Som standard lytter serveren på port `28005` på alle netværksgrænseflader. Du kan ændre det i dialogboksen. Kontrollér, at klienten har adgang til serveren.
På lokalnetværket bør det virke uden yderligere opsætning. For at nå serveren fra internettet skal du videresende porten i din router. Læs mere [her](https://en.wikipedia.org/wiki/Port_forwarding/).

Hvis du ikke kan videresende porten, kan du bruge en tjeneste som [ngrok](https://ngrok.com/). Det opretter en tunnel til din lokale server. Det gør det lettere at dele dokumentet med andre.

For ngrok ser kommandoen sådan ud:

```bash
ngrok http 28005
```

### Opret forbindelse til serveren

Opret nu forbindelse til serveren. Gå til startsiden, og klik på plusknappen, som når du opretter et dokument. I menuen ser du nu punktet `Opret forbindelse`.

Klik på det for at åbne dialogboksen. Indtast forbindelsens URL her.
Er I på samme netværk, kan du bruge den lokale IP-adresse på computeren med serveren.
Adressen skal se sådan ud: `ws://{ip}:28005`. Erstat `{ip}` med computerens IP-adresse. Find IP-adressen med kommandoen `ipconfig` i Windows eller `ifconfig` i Linux. På Android finder du IP-adressen i Wi-Fi-indstillingerne.

Er I på forskellige netværk, skal du bruge computerens offentlige IP-adresse. Søg efter `hvad er min IP` i din foretrukne søgemaskine. Brug samme URL-format som ovenfor, men med den offentlige IP-adresse.

Med ngrok er opsætningen lidt anderledes. Erstat `https` med `wss`, og tilføj porten `:28005` til sidst. Adressen skal se sådan ud: `wss://{random}:28005`. Erstat den tilfældige del med den værdi, du får fra ngrok.
