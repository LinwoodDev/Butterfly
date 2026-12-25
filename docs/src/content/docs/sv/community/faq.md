---
title: Vanliga frågor
---

Här är några vanliga frågor.

## Webb

### Hur installerar jag webbversionen?

Du kan installera webbversionen genom att klicka på installationsknappen i namnlisten.
Sedan kan du använda appen offline.

### Butterfly laddas inte i Brave

Om du använder Brave och har valt ”Aggressive” för ”Block Fingerprinting” i Shields behöver du byta till ”Standard” eller enbart ”Block Fingerprinting”.
Klicka på sköldikonen i adressfältet för att ändra inställningen.
Prova att uppdatera webbläsaren till den senaste versionen.

## Mobil

### S Pen känns inte igen

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Se [Stöd för digital penna](/docs/v2/stylus-support/) för aktuell funktion och tillfälliga lösningar.

Jag använder inmatningshanteringen i ramverket Flutter.
Följ ärendet här: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly är långsamt

Butterfly optimeras vid varje uppdatering, men ibland kan problemet bero på enheten.

1. Stäng först av enhetens strömsparläge.
2. Ställ sedan in skärmens högsta tillgängliga uppdateringsfrekvens om enheten stöder det

Då kan Butterfly uppdatera skärmbilden snabbare och reagera direkt på det du gör.

Om stegen inte hjälper får du gärna berätta om problemet på Matrix (rekommenderas), Discord eller GitHub.

### Butterfly startar om i bakgrunden

Stäng av batterioptimering för Butterfly.  
För att spara ström hindrar batterioptimeringen appar från att fungera som vanligt i bakgrunden.

Bland annat Samsung brukar begränsa batterianvändningen kraftigt för appar som ofta kraschar eller får enheten att överhettas.

Om du är osäker på hur du stänger av batterioptimering för Butterfly kan den här webbplatsen hjälpa dig: [Dont kill my app!](https://dontkillmyapp.com/)

### Stöd för iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterfly finns som förhandsversion för iOS. Hämta den [här](https://butterfly.linwood.dev/downloads/ios). [Läs här](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878) varför den inte finns i App Store.

## Skrivbord

### Inmatning med digital penna känns inte igen

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Se [Stöd för digital penna](/docs/v2/stylus-support/) för aktuell funktion, inställningar och länkar till ärenden.

Jag använder inmatningshanteringen i ramverket Flutter.
Det finns redan ärenden där du kan följa problemet:
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

De här ärendena är lite äldre. Webbversionen bör fungera bra tills vidare.
