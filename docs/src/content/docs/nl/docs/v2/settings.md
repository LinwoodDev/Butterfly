---
title: Instellingen
---

Open de **Instellingen** via het tandwiel op de startpagina of het Butterfly-menu in een document. Gebruik het zoekveld om een instelling op naam te zoeken. Op veel instellingenpagina’s kunt u de standaardwaarden van die sectie herstellen.

## Algemeen en personalisatie

Onder **Algemeen** vindt u de huidige versie en links naar de versienotities, ondersteuning, broncode en projectinformatie. Onder **Personalisatie** kiest u thema, ontwerp, taal, dichtheid van de interface, hoog contrast en waar beschikbaar de titelbalk van het systeem.

Met **Systeeminformatie kopiëren** kopieert u de Butterfly-versie, de beschikbare gegevens over apparaat en besturingssysteem en het gemelde RAM-geheugen. Met **Een bug melden** kunt u die gegevens controleren en kiezen of u ze aan het GitHub-formulier toevoegt. Het veld **Relevant log output** bevat systeemgegevens, de huidige fout en stacktrace indien beschikbaar en maximaal drie waarschuwingen of fouten uit de afgelopen vijf minuten. Lange vermeldingen worden ingekort. Verwijder privégegevens uit het voorbeeld voordat u GitHub opent. De link stuurt de opgenomen gegevens naar Linwood en GitHub.

## Gedrag

Kies of Butterfly automatisch of met vertraging opslaat, de knop Opslaan zichtbaar houdt of alleen handmatig opslaat. Bij uitgesteld automatisch opslaan stelt u hier ook de wachttijd in. U kunt ook kiezen wat bij het opstarten wordt geopend en of de app op volledig scherm start.

Onder Gedrag bepaalt u op de pagina **Documentstatus** welke editorinstellingen Butterfly tussen sessies onthoudt. Butterfly kan de huidige pagina, camerapositie, vergrendelingen, het gekozen gereedschap en de toestand van de navigator, lagen en gebieden onthouden. Deze weergave- en bewerkingsvoorkeuren staan los van de documentinhoud.

**Automatische uitsnede van miniaturen** bepaalt welk deel van de laatst actieve pagina wordt vastgelegd door **Miniatuurweergave bijwerken bij sluiten**. De standaardoptie **Volledige pagina-inhoud** past alle zichtbare inhoud in de miniatuur. Kies **Laatste weergave** om vast te leggen wat er bij het sluiten op het scherm stond. Automatisch bijwerken is ingeschakeld voor nieuwe documenten. Als u zelf een miniatuur vastlegt, schakelt u dit voor dat document uit.

**Opties voor samenwerking** bepaalt het standaardgedrag van werkbalk, pagina, gebied, aanwijzers en livevoorbeelden in nieuwe [samenwerkingssessies](../collaboration/#collaboration-options).

Andere gedragsinstellingen regelen het navigeren op het canvas, de weergave en de plaatsing van geïmporteerde inhoud. Zo geldt **Verdelen over pagina’s** voor imports met meerdere pagina’s en bepaalt **Afbeeldingsschaal** de grootte van geïmporteerde afbeeldingen.

### Grootte van de afbeeldingscache

Via **Instellingen → Gedrag → Grootte van de afbeeldingscache** beperkt u het geheugen dat Butterfly **per geopend document** gebruikt voor de afbeeldingscache. Met een grotere cache kunt u vaak soepeler door notities met veel afbeeldingen scrollen.

Standaard kiest **Automatisch** een limiet op basis van het RAM-geheugen dat uw apparaat meldt. Dit kan iets minder zijn dan de opgegeven capaciteit.

| Gebruikelijk RAM-geheugen van het apparaat | Gemeld RAM-geheugen      | Automatische limiet per document |
| ------------------------------------------ | ------------------------ | -------------------------------: |
| 4 GB of minder                             | Minder dan 5 GiB         |                          128 MiB |
| 6 GB                                       | 5 tot minder dan 7 GiB   |                          192 MiB |
| 8 GB                                       | 7 tot minder dan 10 GiB  |                          256 MiB |
| 12 GB                                      | 10 tot minder dan 14 GiB |                          384 MiB |
| 16 GB of meer                              | 14 GiB of meer           |                          512 MiB |

Als Butterfly het RAM-geheugen van het apparaat niet kan bepalen, gebruikt het 128 MiB.

Versleep de schuifregelaar of voer een exacte waarde in MiB in om zelf een limiet in te stellen. Met **Uitgebreid bereik** kunt u de schuifregelaar naar hogere waarden slepen. De optie zelf verandert de huidige keuze niet. Kies **Automatisch** om de aanbevolen limiet te herstellen en selecteer **Opslaan**.

## Invoer en weergave {#inputs-and-view}

**Invoerapparaten** heeft aparte pagina’s voor muis, aanraking, toetsenbord en stylus. Wijs acties toe om gereedschappen te activeren en documenten te bewerken, stel de gevoeligheid in en controleer invoergebeurtenissen met de aanwijzertest. Zie [Sneltoetsen](../shortcuts/) en [Ondersteuning voor de stylus](../stylus-support/) voor meer details.

Onder **Weergave** past u de zoomregelaars, het eigenschappenpaneel, de positie en grootte van de werkbalk, de navigatiebalk en de voorbeelden in de navigator aan. In het onderdeel Startpagina stelt u in of bestandsminiaturen en bestandsextensies zichtbaar zijn. Deze instellingen gelden voor de interface van alle documenten. Op het [tabblad Camera van de hulpmiddelen](../utilities/#camera) past u de weergave van het huidige document aan.

Voor de **camerabediening** kunt u kiezen uit **Tijdelijk op mobiel** (standaard), **Verborgen**, **Tijdelijk** en **Altijd**. Tijdelijke bedieningselementen verschijnen bij zoomen of draaien en verdwijnen na vijf seconden zonder invoer. Ze blijven zichtbaar zolang u ze gebruikt of een waarde bewerkt. Bij Tijdelijk op mobiel blijven de bedieningselementen op grotere schermen altijd zichtbaar. Stel in Weergave de positie, indeling en weergave van de draaihoek afzonderlijk in.

## Gegevens en verbindingen {#data-and-connections}

Onder **Gegevens** beheert u back-ups, de gegevensmap, sjablonen en pakketten. U kunt er ook bestanden exporteren en instellingen importeren, exporteren of terugzetten. Lees vóór het wijzigen van de gegevensmap onder [Opslag](../storage/#data-directory) waar Butterfly documenten en herbruikbare onderdelen bewaart.

Via **Verbindingen** beheert u externe opslag in de app op ondersteunde platforms. Voeg een verbinding toe, stel de standaardverbinding in of open een verbinding om die te beheren. Zie [Externe opslag](../storage/#remote) voor het instellen van WebDAV en de werking van offline synchronisatie. Verbindingen zijn niet beschikbaar in de webapp.

## Experimenten en logboeken

**Experimenten** bevat optionele functies die nog kunnen veranderen, zoals [samenwerken](../collaboration/). **Logboeken** biedt diagnostische informatie voor het onderzoeken of melden van problemen.
