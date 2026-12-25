---
title: Stöd för digital penna
---

Här beskriver vi hur inmatning med digital penna fungerar i Butterfly i dag.

## Plattformar som stöds

- **Android/mobil:** Här fungerar penninmatning bäst och har mest stöd i dag.
- **Dator (Linux):** Penninmatningen begränsas för närvarande av inmatningsstödet i Flutter.
- **Webb:** Ofta ett bra alternativ när pennan fungerar ojämnt i datorappen.

## Inställningar för digital penna

Du hittar alternativen för digital penna under **Inställningar → Inmatningsenheter → Digital penna**:

Se [Inställningar](../settings/#inputs-and-view) för övriga inmatnings- och visningsalternativ.

- **Endast penninmatning** (ändrat i 2.5): Hjälper dig att undvika oavsiktliga streck från fingrar eller annan beröring när du använder pennan.
- **Reglage för enbart penninmatning när en penna upptäcks:** När en digital penna upptäcks aktiveras ett snabbreglage för enbart penninmatning. Du kan stänga av det under **Inställningar → Inmatningsenheter → Digital penna**.
- **Ignorera tryck:** Användbart om tryckvärdena är opålitliga. Inställningen hjälper till när Firefox rapporterar fel tryck vid den första inmatningen.
- **Pekartest:** Kontrollera vilka pekar- och pennhändelser enheten rapporterar just nu.

## Genvägar för digital penna och pekartest

Butterfly stöder genvägar för digital penna. Knappkopplingarna kan variera mellan enheter och operativsystem. Om genvägarna inte fungerar som väntat öppnar du först **Pekartest** och kontrollerar knappvärdena:

Du kan koppla knapparna till [verktygsaktiveringar och dokumentåtgärder](../shortcuts/#tool-activators).

- **Primär knapp** visas oftast som `10` (`2`)
- **Sekundär knapp** visas oftast som `100` (`4`) eller `100000` (`32`)

Värdena motsvarar bitarna i pekarens knappflaggor.

## Kända begränsningar i ramverket

Vissa problem med digitala pennor beror på hur Flutter hanterar inmatning och ligger utanför Butterfly.

- Ärende om S Pen i Android: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Ärende om digital penna i Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Om du är drabbad får du gärna rapportera det även i Butterflys ärendehanterare och ange plattform, enhetsmodell och appversion.
