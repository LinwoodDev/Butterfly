---
title: Indstillinger
---

Åbn **Indstillinger** med tandhjulsknappen på startsiden eller fra Butterfly-menuen i et dokument. Find en indstilling ved at søge efter dens navn i søgefeltet. På mange indstillingssider kan du også nulstille det pågældende afsnit til standardværdierne.

## Generelt og personlig tilpasning

**Generelt** viser den aktuelle version og links til udgivelsesnoter, support, kildekode og projektoplysninger. Under **Personlig tilpasning** kan du indstille appens tema, design, sprog, grænsefladens tæthed, høj kontrast og systemets titellinje, hvis den understøttes.

Brug **Kopiér systemoplysninger** til at kopiere Butterfly-versionen, de tilgængelige oplysninger om enheden og operativsystemet samt den rapporterede mængde RAM. Med **Rapportér en fejl** kan du gennemgå oplysningerne og vælge, om de skal med i formularen på GitHub. Feltet **Relevant logoutput** indeholder systemoplysninger, den aktuelle fejl og staksporing, hvis de findes, samt op til tre advarsler eller fejl fra de seneste fem minutter. Lange poster forkortes. Fjern private oplysninger fra forhåndsvisningen, før du åbner GitHub. Linket sender de medtagne oplysninger til Linwood og GitHub.

## Opførsel

Vælg, om Butterfly skal gemme automatisk, gemme efter en forsinkelse, altid vise knappen Gem eller kræve manuel lagring. Hvis du vælger forsinket automatisk lagring, indstiller du også forsinkelsen her. Du kan også vælge, hvad der åbnes ved start, og om appen starter i fuld skærm.

På siden **Dokumenttilstande** under Adfærd vælger du, hvilke dele af editorens tilstand Butterfly husker mellem sessioner. Appen kan huske den aktuelle side, kamerapositionen, låse, det valgte værktøj, navigatoren, lag og områder. Disse visnings- og redigeringsindstillinger gemmes adskilt fra selve dokumentets indhold.

**Automatisk beskæring af miniaturebillede** bestemmer, hvordan **Opdater miniaturebillede ved lukning** tager et billede af den senest aktive side. **Hele sidens indhold** er standardvalget og får alt synligt indhold med i miniaturebilledet. Vælg **Seneste udsnit** for at gemme det udsnit, der var på skærmen, da du lukkede dokumentet. Automatiske opdateringer er slået til i nye dokumenter. Opretter du et miniaturebillede manuelt, slås de fra for det dokument.

**Samarbejdsindstillinger** bestemmer standardadfærden for værktøjslinje, side, område, markør og livevisning i nye [samarbejdssessioner](../collaboration/#collaboration-options).

Andre indstillinger under Adfærd styrer navigation på lærredet, gengivelse og placering af importeret materiale. For eksempel påvirker **Fordel på sider** sidebaseret import, mens **Billedskala** ændrer størrelsen på importerede billeder.

### Størrelse på billedcache

**Indstillinger → Adfærd → Størrelse på billedcache** begrænser den mængde hukommelse, Butterfly bruger til at cache billeder **pr. åbent dokument**. En større cache kan give mere flydende rulning i noter med mange billeder.

Standardvalget **Automatisk** vælger en grænse ud fra den mængde RAM, som enheden rapporterer. Den kan være lidt mindre end den angivne kapacitet.

| Typisk RAM på enheden | Registreret RAM     | Automatisk grænse pr. dokument |
| --------------------- | ------------------- | ---------------------------------------------: |
| 4 GB eller mindre     | Under 5 GiB         |                                        128 MiB |
| 6 GB                  | 5 til under 7 GiB   |                                        192 MiB |
| 8 GB                  | 7 til under 10 GiB  |                                        256 MiB |
| 12 GB                 | 10 til under 14 GiB |                                        384 MiB |
| 16 GB eller mere      | 14 GiB eller mere   |                                        512 MiB |

Hvis Butterfly ikke kan registrere enhedens RAM, bruges 128 MiB.

Træk i skyderen, eller indtast en præcis værdi i MiB for at angive din egen grænse. Med **Udvidet interval** kan du trække skyderen til højere værdier uden at ændre den aktuelle værdi, når du slår det til. Vælg **Automatisk** for at gendanne den anbefalede grænse, og vælg derefter **Gem**.

## Input og visning {#inputs-and-view}

Under **Input** er der separate sider for mus, berøring, tastatur og pen. Vælg, hvordan du aktiverer værktøjer og dokumenthandlinger, justér inputfølsomheden, og undersøg inputhændelser med markørtesten. Se [Genveje](../shortcuts/) og [Understøttelse af pen](../stylus-support/) for flere oplysninger om betjeningen.

Under **Visning** kan du ændre editorens layout: zoomknapper, egenskabspanel, værktøjslinjens placering og størrelse, navigationslinje og forhåndsvisninger i navigatoren. I afsnittet Startside vælger du, hvordan miniaturebilleder og filtypenavne vises. Disse indstillinger gælder for grænsefladen i alle dokumenter. [Fanen Kamera under Hjælpeværktøjer](../utilities/#camera) ændrer visningen af det aktuelle dokument.

**Kameraknapper** kan indstilles til **Midlertidigt på mobil** (standard), **Skjult**, **Midlertidigt** eller **Altid**. Midlertidige knapper vises, når du zoomer eller roterer, og toner ud efter fem sekunders inaktivitet. De forbliver synlige, mens du bruger dem eller redigerer en værdi. Med Midlertidigt på mobil er knapperne altid synlige på større skærme. Vælg placering, layout og visning af rotation hver for sig under Visning.

## Data og forbindelser {#data-and-connections}

Under **Data** kan du indstille sikkerhedskopiering og datamappe, administrere skabeloner og pakker, eksportere filer samt importere, eksportere eller nulstille indstillinger. Før du ændrer datamappen, kan du se under [Lager](../storage/#data-directory), hvor Butterfly gemmer dokumenter og ressourcer til genbrug.

Under **Forbindelser** kan du administrere eksternt lager i de installerede apps på understøttede platforme. Tilføj en forbindelse, vælg standardforbindelsen, eller åbn en forbindelse for at administrere den. Se [Fjernlager](../storage/#remote) for en vejledning i WebDAV-opsætning og en beskrivelse af offlinesynkronisering. Forbindelser er ikke tilgængelige i webappen.

## Eksperimenter og logfiler

Under **Eksperimenter** finder du valgfrie funktioner, som kan ændre sig, bl.a. [Samarbejde](../collaboration/). **Logfiler** indeholder diagnosticeringsoplysninger, som du kan bruge til at undersøge eller rapportere fejl.
