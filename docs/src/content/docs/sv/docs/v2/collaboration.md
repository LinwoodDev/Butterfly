---
title: Samarbete
---

:::caution[🧪 Experiment]

Du behöver aktivera ett experiment för att använda den här funktionen. Läs mer [här](/community/nightly#experiments).
Allt som beskrivs i det här avsnittet kan ändras.

:::

## Introduktion

Butterfly stöder samarbete sedan betaversionen av 2.0. Det innebär att flera personer kan redigera samma fil samtidigt. Det är användbart när ni vill arbeta tillsammans i ett dokument.

## Alternativ för samarbete

Öppna **Alternativ för samarbete** under **Inställningar → Beteenden** eller använd kugghjulsknappen när du startar, går med i eller visar en samarbetssession. Välj **Spara som standard** för att använda inställningarna i kommande sessioner eller **Spara för denna session** för att åsidosätta dem för den aktuella anslutningen.

- **Synkronisera verktygsfältet** delar ändringar i verktygsfältet. Alternativet är avstängt som standard.
- **Synkronisera aktuell sida** följer sidbyten. Alternativet är avstängt som standard så att deltagarna kan arbeta på olika sidor. Ändringar uppdateras fortfarande på sidan där de gjordes.
- **Synkronisera nuvarande område** följer områdesbyten när **Synkronisera aktuell sida** är aktiverat. Alternativet är avstängt som standard.
- **Visa andra deltagares pekare** och **Visa förhandsvisningar live** styr hur du ser andras aktivitet på den aktuella sidan. Båda alternativen är aktiverade som standard. På långsammare enheter kan prestandan förbättras om du döljer liveförhandsvisningar.

För att verktygsfält, sidor och områden ska synkroniseras måste både avsändaren och mottagaren aktivera motsvarande alternativ. Sessionsspecifika inställningar upphör att gälla när du kopplar från.

## Swamp

Swamp är ett protokoll som låter dig dela dokument med andra via en fjärrserver. Det är praktiskt om den andra personen är ansluten till ett annat nätverk. Servern fungerar bara som mellanhand och kan inte läsa informationen eftersom all överföring är krypterad från ände till ände.

### Konfigurera Swamp

Skapa en Swamp-server på [Swamps webbplats](https://swamp.linwood.dev).
Ange nu serverns adress i samarbetsvyn. Adressen ska ha formatet `wss://example.com` eller `ws://example.com`. Observera att bara säkra anslutningar tillåts i webbversionen. Kontrollera också att servern går att nå från internet.

Klicka nu på `Starta` för att starta servern. Med länken du får kan du dela dokumentet med andra. De behöver bara ange länken i anslutningsdialogen och klicka på `Anslut`. Då ansluts de till servern och kan redigera dokumentet.

Butterfly försöker ansluta som gäst när du klickar på **Anslut** eller öppnar en inbjudningslänk. Om servern kräver autentisering öppnar Butterfly en dialogruta där du kan ange din åtkomsttoken.

För att vara värd kan du behöva en token med behörighet att skapa rum. För att kräva en token av värden och låta gäster ansluta konfigurerar du en autentiseringskälla och anger `SWAMP_AUTH_REQUIRE_CONNECTION=false` och `SWAMP_AUTH_REQUIRE_CREATE=true`. Se [Swamps autentiseringsinställningar](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Använd **Kom ihåg token för den här servern** för att spara en token i säker lagring efter en lyckad anslutning. Butterfly sparar separata token för att vara värd och för att ansluta. Avmarkera kryssrutan nästa gång du ansluter med en token om du vill att Butterfly ska glömma den. Inbjudningslänkar innehåller inga åtkomsttoken.

## WebSocket

Butterfly använder en WebSocket-server som körs på din dator. Servern måste gå att nå via internet eller ditt lokala nätverk. Klienten ansluter till den här servern. Servern synkroniserar alla ändringar och händelser med samtliga klienter.

### Konfigurera servern

:::note

Serverfunktionen är inte tillgänglig i webbversionen.

:::

Aktivera först experimentet för samarbete i inställningarna. Öppna sedan dokumentet du vill dela. Klicka på delningsknappen uppe till vänster, till höger om titeln. En dialogruta öppnas. Klicka på `Starta server`.

Som standard lyssnar servern på port `28005` på alla nätverksgränssnitt. Du kan ändra detta i dialogrutan. Kontrollera att klienten kan nå servern.
I ett lokalt nätverk bör det fungera direkt. För att nå servern från internet måste du vidarebefordra porten i routern. Läs mer [här](https://en.wikipedia.org/wiki/Port_forwarding/).

Om du inte kan vidarebefordra porten kan du använda en tjänst som [ngrok](https://ngrok.com/). Då skapas en tunnel till din lokala server. Det är användbart om du vill dela dokumentet med andra.

För ngrok ser kommandot ut så här:

```bash
ngrok http 28005
```

### Anslut till servern

Nu behöver du ansluta till servern. Gå till startsidan och klicka på plusknappen som när du skapar ett nytt dokument. Där finns ett nytt menyalternativ som heter `Anslut`.

Klicka på det för att öppna en dialogruta. Ange anslutningsadressen här.
Om ni är i samma nätverk kan du använda den lokala IP-adressen till datorn som kör servern.
Adressen ska ha formatet `ws://{ip}:28005`. Ersätt `{ip}` med datorns IP-adress. Du kan ta reda på IP-adressen med kommandot `ipconfig` i Windows eller `ifconfig` i Linux. I Android hittar du IP-adressen i wifi-inställningarna.

Om ni är i olika nätverk måste du använda datorns publika IP-adress. Du hittar den genom att söka efter `what is my IP` i valfri sökmotor. Adressen ska se ut som ovan men innehålla den publika IP-adressen.

Om du använder ngrok ser inställningarna lite annorlunda ut. Ersätt `https` med `wss` och lägg till porten `:28005` i slutet. Adressen ska ha formatet `wss://{random}:28005`. Ersätt den slumpmässiga delen med värdet du får från ngrok.
