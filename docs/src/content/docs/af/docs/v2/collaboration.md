---
title: Samewerking
---

:::caution[🧪 Eksperiment]

Hierdie funksie moet as ’n eksperiment geaktiveer word. Lees [hier](/community/nightly#experiments) meer.
Alles in hierdie afdeling kan nog verander.

:::

## Inleiding

Butterfly ondersteun samewerking sedert die betaweergawe van 2.0. Dit beteken dat verskeie mense dieselfde lêer gelyktydig kan redigeer. Dit is nuttig as julle saam aan ’n dokument wil werk.

## Samewerkingsopsies

Maak **Samewerkingsopsies** onder **Instellings → Gedrag** oop of gebruik die ratknoppie wanneer jy ’n samewerkingsessie begin, daarby aansluit of dit bekyk. Kies **Stoor as verstek** om jou keuses in toekomstige sessies te gebruik of **Stoor vir hierdie sessie** om hulle net vir die huidige verbinding te verander.

- **Sinkroniseer nutsbalk** deel veranderings aan die nutsbalk. Dit is by verstek af.
- **Sinkroniseer huidige bladsy** volg die navigasie tussen bladsye. Dit is by verstek af sodat deelnemers op verskillende bladsye kan werk. Redigerings word steeds toegepas op die bladsy waar hulle gemaak is.
- **Sinkroniseer huidige gebied** volg die navigasie tussen gebiede wanneer **Sinkroniseer huidige bladsy** aan is. Dit is by verstek af.
- **Wys medewerkers se wysers** en **Wys regstreekse voorskoue** bepaal hoeveel jy van ander se aktiwiteit op die huidige bladsy sien. Albei is by verstek aan. Op stadiger toestelle kan dit werkverrigting verbeter as jy regstreekse voorskoue versteek.

Om die nutsbalk, bladsy of gebied te sinkroniseer, moet die sender en die ontvanger albei die betrokke opsie aanskakel. Sessiespesifieke instellings verval wanneer jy die verbinding beëindig.

## Swamp

Swamp is ’n protokol waarmee jy jou dokument via ’n afgeleë bediener met ander kan deel. Dit is nuttig as die ander persoon nie op dieselfde netwerk as jy is nie. Die bediener dien net as tussenganger vir die verbinding en kan nie die data lees nie omdat alles van end tot end geënkripteer is.

### Stel Swamp op

Besoek die [Swamp-webwerf](https://swamp.linwood.dev) om ’n Swamp-bediener te skep.
Voer nou die bediener se URL in die samewerkingsaansig in. Die URL behoort só te lyk: `wss://example.com` of `ws://example.com`. Let daarop dat slegs veilige verbindings op die web toegelaat word. Maak ook seker dat die bediener oor die internet bereikbaar is.

Nou kan jy op `Start` klik om die bediener te begin. Gebruik die gegewe skakel om die dokument met ander te deel. Hulle hoef net die skakel in die verbindingsdialoog in te voer en op `Connect` te klik. Dit koppel hulle aan die bediener sodat hulle die dokument kan redigeer.

Butterfly probeer as ’n gas aansluit wanneer jy op **Verbind** klik of ’n uitnodigingskakel oopmaak. As die bediener stawing vereis, maak Butterfly ’n dialoog vir jou toegangsteken oop.

Om ’n sessie aan te bied, het jy dalk ’n teken nodig met toestemming om kamers te skep. Om ’n teken vir die gasheer te vereis en gaste te laat aansluit, stel ’n stawingsbron op en stel `SWAMP_AUTH_REQUIRE_CONNECTION=false` en `SWAMP_AUTH_REQUIRE_CREATE=true` in. Sien die [Swamp-stawingsinstellings](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Gebruik **Onthou teken vir hierdie bediener** om die teken veilig te stoor nadat jy suksesvol gekoppel het. Butterfly onthou die tekens vir die aanbied van en aansluiting by sessies afsonderlik. Om ’n teken te vergeet, ontmerk die blokkie die volgende keer wat jy daarmee koppel. Uitnodigingskakels bevat geen toegangstekens nie.

## WebSocket

Butterfly gebruik ’n WebSocket-bediener wat op jou rekenaar loop. Die bediener moet oor die internet of jou plaaslike netwerk bereikbaar wees. Die kliënt sal aan dié bediener koppel. Die bediener sinkroniseer alle veranderings en gebeure met al die kliënte.

### Stel die bediener op

:::note

Hierdie bedienerfunksie is nie op die web beskikbaar nie.

:::

Skakel eers die samewerkingseksperiment in die instellings aan. Maak daarna die dokument oop wat jy wil deel. Klik dan links bo op die deelknoppie regs van die titel. ’n Dialoogvenster sal oopmaak. Klik op `Start server`.

Die bediener luister by verstek op alle koppelvlakke op poort `28005`. Jy kan dit in die dialoogvenster verander. Maak seker dat die kliënt die bediener kan bereik.
Op die plaaslike netwerk behoort dit sonder verdere opstelling te werk. Om die bediener oor die internet te bereik, moet jy die poort op jou roeteerder aanstuur. Lees [hier](https://en.wikipedia.org/wiki/Port_forwarding/) meer hieroor.

As jy nie die poort kan aanstuur nie, kan jy ’n diens soos [ngrok](https://ngrok.com/) gebruik. Dit skep ’n tonnel na jou plaaslike bediener. Dit is nuttig as jy die dokument met ander wil deel.

Vir ngrok lyk die opdrag só:

```bash
ngrok http 28005
```

### Koppel aan die bediener

Nou moet jy aan die bediener koppel. Gaan na die tuisblad en klik op die plusknoppie asof jy ’n nuwe dokument wil skep. Daar sal jy ’n nuwe kieslysitem genaamd `Connect` sien.

Klik daarop om ’n dialoogvenster oop te maak. Voer die verbindings-URL hier in.
As julle op dieselfde netwerk is, kan jy die plaaslike IP-adres gebruik van die rekenaar waarop die bediener loop.
Die URL behoort só te lyk: `ws://{ip}:28005`. Vervang `{ip}` met die rekenaar se IP-adres. Gebruik die opdrag `ipconfig` op Windows of `ifconfig` op Linux om die IP-adres te kry. Op Android is die IP-adres in die Wi-Fi-instellings beskikbaar.

As julle nie op dieselfde netwerk is nie, moet jy die rekenaar se openbare IP-adres gebruik. Soek na `what is my IP` in jou gunstelingsoekenjin om dit te kry. Die URL behoort soos die een hier bo te lyk, maar met die openbare IP-adres.

Die opstelling is effens anders as jy ngrok gebruik. Vervang `https` met `wss` en voeg die poort `:28005` aan die einde by. Die URL behoort só te lyk: `wss://{random}:28005`. Vervang die ewekansige deel met die deel wat ngrok vir jou gee.
