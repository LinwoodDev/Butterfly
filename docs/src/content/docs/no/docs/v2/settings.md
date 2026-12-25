---
title: Innstillinger
---

Åpne **Innstillinger** med tannhjulknappen på startsiden eller fra Butterfly-menyen i et dokument. Bruk søkefeltet for å finne en innstilling etter navn. Mange innstillingssider har også et valg for å gjenopprette standardverdiene for den delen.

## Generelt og tilpasning

**Generelt** viser gjeldende versjon og lenker til versjonsmerknader, brukerstøtte, kildekode og prosjektinformasjon. **Tilpasning** styrer appens tema, design, språk, tetthet i brukergrensesnittet, høykontrastmodus og systemets tittellinje der den er tilgjengelig.

Bruk **Kopier systemopplysninger** for å kopiere Butterfly-versjonen, tilgjengelige opplysninger om enheten og operativsystemet samt rapportert RAM. Med **Rapporter feil** kan du se gjennom opplysningene og velge om de skal tas med i GitHub-skjemaet. Feltet **Relevant loggutdrag** inneholder systemopplysninger, gjeldende feil og stakksporing når disse er tilgjengelige, samt opptil tre advarsler eller feil fra de siste fem minuttene. Lange oppføringer forkortes. Fjern private opplysninger fra forhåndsvisningen før du åpner GitHub. Lenken sender de inkluderte opplysningene til Linwood og GitHub.

## Atferd

Velg om Butterfly skal lagre automatisk, lagre etter en forsinkelse, beholde en synlig lagreknapp eller kreve manuell lagring. Hvis du velger forsinket automatisk lagring, angir du også forsinkelsen her. Du kan også velge hva som åpnes ved oppstart og om appen starter i fullskjermmodus.

Siden **Dokumenttilstander** under Atferd styrer hva Butterfly husker av redigeringsmiljøet mellom økter. Den kan huske gjeldende side, kameraposisjon, låser, valgt verktøy, navigasjonspanel, lag og områder. Disse visnings- og redigeringsvalgene lagres separat fra selve dokumentinnholdet.

**Automatisk utsnitt for miniatyrbilder** avgjør hvilket utsnitt **Oppdater miniatyrbilde ved lukking** tar av den sist aktive siden. **Hele sideinnholdet** er standardvalget og får med alt synlig innhold i miniatyrbildet. Velg **Siste visningsområde** for å ta bilde av visningen du hadde på skjermen. Automatiske oppdateringer er på for nye dokumenter. Tar du et miniatyrbilde manuelt, slås de av for det dokumentet.

**Alternativer for samarbeid** angir standardinnstillinger for verktøylinje, side, område, markører og forhåndsvisning i sanntid i nye [samarbeidsøkter](../collaboration/#collaboration-options).

Andre innstillinger under Atferd styrer navigasjon på lerretet, gjengivelse og plassering av importert innhold. For eksempel påvirker **Spre til sider** sidebasert import, mens **Bildeskala** endrer størrelsen som brukes for importerte bilder.

### Størrelse på bildebuffer

**Innstillinger → Atferd → Størrelse på bildebuffer** begrenser hvor mye minne Butterfly bruker til å mellomlagre bilder **per åpent dokument**. En større buffer kan gjøre rullingen jevnere i notater med mange bilder.

Som standard velger **Automatisk** en grense basert på hvor mye RAM enheten rapporterer. Det kan være litt mindre enn den oppgitte kapasiteten.

| Vanlig RAM på enheten | Rapportert RAM          | Automatisk grense per dokument |
| --------------------- | ----------------------- | -----------------------------: |
| 4 GB eller mindre     | Under 5 GiB             |                        128 MiB |
| 6 GB                  | Fra 5 til under 7 GiB   |                        192 MiB |
| 8 GB                  | Fra 7 til under 10 GiB  |                        256 MiB |
| 12 GB                 | Fra 10 til under 14 GiB |                        384 MiB |
| 16 GB eller mer       | 14 GiB eller mer        |                        512 MiB |

Hvis Butterfly ikke kan fastslå hvor mye RAM enheten har, brukes 128 MiB.

Dra i glidebryteren eller skriv inn en nøyaktig verdi i MiB for å angi din egen grense. **Utvidet område** lar deg dra til høyere verdier uten å endre gjeldende valg. Velg **Automatisk** for å gjenopprette den anbefalte grensen, og velg så **Lagre**.

## Inndata og visning {#inputs-and-view}

**Inndataenheter** har egne sider for mus, berøring, tastatur og digital penn. Tilordne verktøyaktivering og dokumenthandlinger, juster følsomheten og bruk pekertesten for å undersøke inndatahendelser. Se [Snarveier](../shortcuts/) og [Støtte for digital penn](../stylus-support/) for nærmere informasjon.

**Visning** endrer oppsettet i redigeringsverktøyet: zoomkontroller, egenskapspanel, verktøylinjens plassering og størrelse, navigasjonsfelt og forhåndsvisninger i navigasjonspanelet. Delen Hjem styrer miniatyrbilder av filer og om filendelser vises. Disse innstillingene påvirker grensesnittet i alle dokumenter. [Kamerafanen under Hjelpeverktøy](../utilities/#camera) endrer visningen av gjeldende dokument.

**Kamerakontroller** kan settes til **Midlertidig på mobil** (standard), **Skjult**, **Midlertidig** eller **Alltid**. Midlertidige kontroller vises når du zoomer eller roterer og tones ut etter fem sekunder uten aktivitet. De forblir synlige mens du bruker kontrollene eller redigerer en verdi. Midlertidig på mobil gjør at kontrollene alltid er synlige på større skjermer. Velg plassering, oppsett og rotasjonsvisning hver for seg under Visning.

## Data og tilkoblinger {#data-and-connections}

**Data** har valg for sikkerhetskopiering og datamappe, administrasjon av maler og pakker, fileksport og import, eksport eller tilbakestilling av innstillinger. Før du endrer datamappen, kan du lese [Lagring](../storage/#data-directory) for å se hvor Butterfly oppbevarer dokumenter og gjenbrukbare ressurser.

**Tilkoblinger** administrerer ekstern lagring i den installerte appen på plattformer som støtter det. Legg til en tilkobling, velg standardtilkobling eller åpne en tilkobling for å administrere den. Se [Ekstern lagring](../storage/#remote) for oppsett av WebDAV og informasjon om synkronisering uten nettilgang. Tilkoblinger er ikke tilgjengelige i nettappen.

## Eksperimenter og logger

**Eksperimenter** inneholder valgfrie funksjoner som kan bli endret, blant annet [Samarbeid](../collaboration/). **Logger** gir diagnoseinformasjon når du skal undersøke et problem eller rapportere en feil.
