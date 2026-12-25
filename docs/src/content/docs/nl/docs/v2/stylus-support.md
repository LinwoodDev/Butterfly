---
title: Stylusondersteuning
---

Deze pagina beschrijft hoe Butterfly momenteel peninvoer verwerkt.

## Ondersteunde platforms

- **Android en mobiele apparaten** – Hier werkt de stylus het best en is de ondersteuning momenteel het uitgebreidst.
- **Desktop (Linux)** – De invoerverwerking van Flutter beperkt momenteel de ondersteuning voor de stylus.
- **Web** – De webversie is vaak een goed alternatief als de stylus in de desktopapp niet betrouwbaar werkt.

## Instellingen voor de stylus

De opties vindt u onder **Instellingen → Invoerapparaten → Stylus**.

Zie [Instellingen](../settings/#inputs-and-view) voor de overige invoer- en weergaveopties.

- **Alleen peninvoer** (gewijzigd in versie 2.5) voorkomt onbedoelde lijnen door aanrakingen met uw vingers terwijl u met de stylus tekent.
- **Schakelaar voor alleen peninvoer tonen** – Zodra Butterfly een stylus detecteert, verschijnt een schakelaar om snel naar alleen peninvoer over te gaan. U kunt deze uitschakelen onder **Instellingen → Invoerapparaten → Stylus**.
- **Druk negeren** is nuttig bij onbetrouwbare drukmetingen. Deze instelling helpt bijvoorbeeld wanneer Firefox bij de eerste aanraking een onjuiste drukwaarde doorgeeft.
- Met de **aanwijzertest** ziet u welke gebeurtenissen uw apparaat voor de aanwijzer en stylus doorgeeft.

## Sneltoetsen voor de stylus en aanwijzertest

Butterfly ondersteunt sneltoetsen voor de stylus. De knoptoewijzing kan per apparaat en besturingssysteem verschillen. Werken sneltoetsen niet zoals verwacht, open dan eerst de **aanwijzertest** en controleer de waarden van de knoppen.

U kunt knoppen toewijzen aan [het activeren van gereedschappen en het uitvoeren van documentacties](../shortcuts/#tool-activators).

- De **primaire knop** verschijnt meestal als `10` (`2`).
- De **secundaire knop** verschijnt meestal als `100` (`4`) of `100000` (`32`).

Deze waarden geven aan welke bits voor de knoppen van het aanwijsapparaat zijn ingesteld.

## Bekende beperkingen van Flutter

Sommige problemen met de stylus komen door de manier waarop Flutter invoer verwerkt.

- Probleem met het volgen van de S Pen op Android – [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Probleem met de stylus op Linux – [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Meld het probleem ook bij Butterfly als u er last van hebt en vermeld uw platform, apparaatmodel en appversie.
