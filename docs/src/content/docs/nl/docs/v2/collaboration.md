---
title: Samenwerken
---

:::caution[🧪 Experiment]

Deze functie moet je inschakelen in de experimentele instellingen. Lees [hier](/community/nightly#experiments) meer.
Alles in dit gedeelte kan nog veranderen.

:::

## Introductie

Vanaf de bètaversie van 2.0 kun je in Butterfly samenwerken. Zo kun je met meerdere mensen tegelijk hetzelfde bestand bewerken. Dat is handig als je samen aan een document wilt werken.

## Opties voor samenwerking

Open **Samenwerkingsopties** via **Instellingen → Gedrag** of gebruik het tandwiel als je een sessie start, eraan deelneemt of deze bekijkt. Kies **Als standaard opslaan** voor toekomstige sessies of **Voor deze sessie opslaan** om alleen de huidige verbinding aan te passen.

- **Werkbalk synchroniseren** deelt wijzigingen aan de werkbalk. Deze optie staat standaard uit.
- **Huidige pagina synchroniseren** volgt het bladeren tussen pagina’s. Standaard staat dit uit, zodat deelnemers op verschillende pagina’s kunnen werken. Wijzigingen verschijnen altijd op de pagina waarop ze zijn gemaakt.
- **Huidig gebied synchroniseren** volgt wisselingen van gebied als **Huidige pagina synchroniseren** aanstaat. Deze optie staat standaard uit.
- Met **Cursors van anderen tonen** en **Livevoorbeelden tonen** bepaal je wat je op de huidige pagina van andere deelnemers ziet. Beide opties staan standaard aan. Door livevoorbeelden te verbergen kunnen tragere apparaten beter presteren.

Om de werkbalk, pagina of het gebied te synchroniseren, moeten afzender en ontvanger de bijbehorende optie inschakelen. De sessie-instellingen vervallen zodra je de verbinding verbreekt.

## Swamp

Swamp is een protocol waarmee je via een externe server documenten met anderen deelt. Dat is handig als de ander een ander netwerk gebruikt. De server geeft de verbinding alleen door. Door de end-to-endversleuteling kan hij de gegevens niet lezen.

### Swamp instellen

Maak een Swamp-server op de [website van Swamp](https://swamp.linwood.dev).
Voer nu de server-URL in de samenwerkingsweergave in. Gebruik een URL zoals `wss://example.com` of `ws://example.com`. In de webversie zijn alleen beveiligde verbindingen toegestaan. Controleer ook of de server via internet bereikbaar is.

Klik nu op `Starten` om de server te starten. Deel het document met anderen via de getoonde link. Zij kunnen de link invullen in het verbindingsvenster en op `Verbinden` klikken. Zo maken ze verbinding met de server en kunnen ze het document bewerken.

Als je op **Verbinden** klikt of een uitnodigingslink opent, probeert Butterfly als gast deel te nemen. Vereist de server verificatie, dan vraagt Butterfly in een venster om je toegangstoken.

Om een sessie te hosten heb je soms een token nodig waarmee je ruimtes kunt maken. Configureer een authenticatiebron en stel `SWAMP_AUTH_REQUIRE_CONNECTION=false` en `SWAMP_AUTH_REQUIRE_CREATE=true` in om voor het hosten een token te vereisen en gasten toe te laten. Zie de [authenticatie-instellingen van Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Kies **Token voor deze server onthouden** om na een geslaagde verbinding het token veilig op te slaan. Butterfly onthoudt tokens voor hosten en deelnemen afzonderlijk. Haal bij de volgende verbinding met dit token het vinkje weg om het te vergeten. Uitnodigingslinks bevatten geen toegangstokens.

## WebSocket

Butterfly gebruikt een WebSocket-server op je computer. Deze server moet via internet of je lokale netwerk bereikbaar zijn. De client maakt verbinding met deze server. De server synchroniseert alle wijzigingen en gebeurtenissen met alle clients.

### De server instellen

:::note

De serverfunctie is niet beschikbaar in de webversie.

:::

Schakel eerst het experiment voor samenwerking in via de instellingen. Open vervolgens het document dat je wilt delen. Klik linksboven op de deelknop rechts van de titel. Er verschijnt een dialoogvenster. Klik op `Server starten`.

Standaard luistert de server op alle netwerkinterfaces op poort `28005`. Je kunt dit in het dialoogvenster wijzigen. Zorg ervoor dat de client de server kan bereiken.
Op een lokaal netwerk werkt dit meestal meteen. Voor toegang via internet moet je de poort op je router doorsturen. Lees [hier](https://en.wikipedia.org/wiki/Port_forwarding/) meer over het doorsturen van poorten.

Kun je de poort niet doorsturen? Gebruik dan een dienst zoals [ngrok](https://ngrok.com/). Hiermee maak je een tunnel naar je lokale server. Dit is handig als je het document met anderen wilt delen.

Voor ngrok ziet de opdracht er zo uit:

```bash
ngrok http 28005
```

### Verbinding maken met de server

Maak nu verbinding met de server. Ga naar de startpagina en klik op de plusknop, net als bij het maken van een nieuw document. In het menu zie je nu de optie `Verbinden`.

Klik erop om het dialoogvenster te openen. Voer hier de verbindings-URL in.
Op hetzelfde netwerk kun je het lokale IP-adres van de servercomputer gebruiken.
De URL heeft deze vorm: `ws://{ip}:28005`. Vervang `{ip}` door het IP-adres van de computer. Vind het IP-adres met de opdracht `ipconfig` in Windows of `ifconfig` in Linux. In Android vind je het IP-adres in de wifi-instellingen.

Buiten hetzelfde netwerk heb je het openbare IP-adres van de computer nodig. Zoek hiervoor naar `wat is mijn IP` in je favoriete zoekmachine. Gebruik dezelfde URL als hierboven, maar vul het openbare IP-adres in.

Met ngrok werkt de configuratie iets anders. Vervang `https` door `wss` en voeg de poort `:28005` aan het einde toe. De URL heeft deze vorm: `wss://{random}:28005`. Vervang het willekeurige deel door de waarde die je van ngrok krijgt.
