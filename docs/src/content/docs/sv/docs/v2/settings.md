---
title: Inställningar
---

Öppna **Inställningar** med kugghjulsknappen på startskärmen eller via Butterfly-menyn i ett dokument. Använd sökfältet för att hitta en inställning efter namn. Många inställningssidor har också en återställningsfunktion som återställer avsnittets standardvärden.

## Allmänt och personalisering

**Allmänt** visar aktuell version och länkar till versionsinformation, support, källkod och projektinformation. **Personalisering** styr appens tema, design, språk, gränssnittstäthet, högkontrastläge och systemets namnlist där den är tillgänglig.

Använd **Kopiera systeminformation** för att kopiera Butterfly-versionen, tillgängliga uppgifter om enhet och operativsystem samt rapporterat RAM-minne. Med **Rapportera en bugg** kan du granska uppgifterna och välja om de ska tas med i GitHub-formuläret. Fältet **Relevant log output** innehåller systemuppgifter, aktuellt fel och stackspårning när de finns tillgängliga samt upp till tre varningar eller fel från de senaste fem minuterna. Långa poster förkortas. Ta bort privata uppgifter från förhandsvisningen innan du öppnar GitHub. Länken skickar de inkluderade uppgifterna till Linwood och GitHub.

## Beteenden

Välj om Butterfly ska spara automatiskt, spara efter en fördröjning, visa en sparknapp eller kräva manuell sparning. Om du väljer fördröjd automatisk sparning anger du även fördröjningen här. Du kan också välja vad som öppnas vid start och om appen ska starta i helskärmsläge.

Sidan **Dokumenttillstånd** under Beteenden styr vad Butterfly kommer ihåg från redigeraren mellan sessioner. Appen kan komma ihåg aktuell sida, kameraposition, lås, valt verktyg, navigator, lager och områden. Dessa visnings- och redigeringsinställningar är skilda från själva dokumentinnehållet.

**Automatisk beskärning av miniatyrbild** avgör hur **Uppdatera miniatyrbild vid stängning** fångar den senast aktiva sidan. **Hela sidans innehåll** är standard och anpassar allt synligt innehåll till miniatyrbilden. Välj **Senast visad** för att fånga vyn som du lämnade den på skärmen. Automatiska uppdateringar är aktiverade från början för nya dokument. Om du tar en miniatyrbild manuellt inaktiveras de för det dokumentet.

**Alternativ för samarbete** anger standardbeteendet för verktygsfält, sida, område, pekare och liveförhandsvisning i nya [samarbetssessioner](../collaboration/#collaboration-options).

Övriga inställningar under Beteenden styr navigering på ritytan, rendering och placering av importerat material. Exempelvis påverkar **Sprid till sidor** sidbaserad import medan **Skala bild** ändrar storleken på importerade bilder.

### Bildcachens storlek

**Inställningar → Beteenden → Bildcachens storlek** begränsar hur mycket minne Butterfly använder för att cachelagra bilder **per öppet dokument**. En större cache kan göra det smidigare att bläddra i anteckningar med många bilder.

Som standard väljer **Automatisk** en gräns utifrån mängden RAM-minne som enheten rapporterar. Den kan vara något lägre än den angivna kapaciteten.

| Vanlig mängd RAM i enheten | Rapporterat RAM           | Automatisk gräns per dokument |
| -------------------------- | ------------------------- | ----------------------------: |
| 4 GB eller mindre          | Under 5 GiB               |                       128 MiB |
| 6 GB                       | Från 5 till under 7 GiB   |                       192 MiB |
| 8 GB                       | Från 7 till under 10 GiB  |                       256 MiB |
| 12 GB                      | Från 10 till under 14 GiB |                       384 MiB |
| 16 GB eller mer            | 14 GiB eller mer          |                       512 MiB |

Om Butterfly inte kan avgöra mängden RAM-minne används 128 MiB.

Ange en egen gräns genom att dra i reglaget eller skriva ett exakt värde i MiB. Med **Utökat intervall** kan du dra reglaget till högre värden utan att ändra det aktuella valet. Välj **Automatisk** för att återställa den rekommenderade gränsen och välj sedan **Spara**.

## Inmatningsenheter och vy {#inputs-and-view}

Under **Inmatningsenheter** finns separata sidor för mus, pekskärm, tangentbord och digital penna. Tilldela verktygsaktiveringar och dokumentåtgärder, justera inmatningskänsligheten och granska inmatningshändelser med pekartestet. Se [Genvägar](../shortcuts/) och [Stöd för digital penna](../stylus-support/) för detaljerade inställningar.

**Visa** ändrar redigerarens layout, till exempel zoomkontrollerna, egenskapspanelen, verktygsfältets placering och storlek, navigeringsfältet och navigatorns förhandsvisningar. Avsnittet Hem styr miniatyrbilder för filer och om filändelser visas. Inställningarna påverkar gränssnittet för alla dokument. [Kamerafliken i Hjälpmedel](../utilities/#camera) ändrar vyn för det aktuella dokumentet.

**Kamerakontroller** kan ställas in på **Tillfälligt i mobilen** (standard), **Dold**, **Tillfällig** eller **Alltid**. Tillfälliga kontroller visas när du zoomar eller roterar och tonas ut efter fem sekunders inaktivitet. De förblir synliga medan du använder kontrollerna eller redigerar ett värde. Tillfälligt i mobilen gör att kontrollerna alltid visas på större skärmar. Under Visa väljer du placering, layout och rotationsvisning var för sig.

## Data och anslutningar {#data-and-connections}

**Data** innehåller inställningar för säkerhetskopiering och datakatalog, hantering av mallar och paket, filexport samt import, export och återställning av inställningar. Innan du ändrar datakatalogen kan du läsa under [Lagring](../storage/#data-directory) var Butterfly sparar dokument och återanvändbara resurser.

**Anslutningar** hanterar extern lagring i den installerade appen på plattformar som stöds. Lägg till en anslutning, välj standardanslutning eller öppna en anslutning för att hantera den. Se [Fjärrlagring](../storage/#remote) för hur du ställer in WebDAV och hur synkronisering fungerar offline. Anslutningar är inte tillgängliga i webbappen.

## Experiment och loggar

**Experiment** innehåller valfria funktioner som kan ändras, bland annat [Samarbete](../collaboration/). **Loggar** ger diagnostisk information när du behöver undersöka ett problem eller rapportera ett fel.
