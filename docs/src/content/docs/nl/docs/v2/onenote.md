---
title: Importeren uit Microsoft OneNote
---

:::note
Deze functie is beschikbaar vanaf Butterfly 2.6.0-beta.1.
:::

Butterfly kan secties en verpakte notitieblokken van Microsoft OneNote omzetten in Butterfly-documenten.

## Ondersteunde bestandstypen

Butterfly ondersteunt de volgende OneNote-indelingen.

- `.one` — één OneNote-sectie
- `.onepkg` — een verpakt OneNote-notitieblok met meerdere secties en sectiegroepen

Voor een volledig notitieblok is `.onepkg` meestal de handigste indeling. Gebruik `.one` om maar één sectie over te zetten.

Butterfly kan losse `.onetoc2`-bestanden en ZIP-bestanden uit OneNote voor het web nog niet rechtstreeks importeren.

:::note
Bewaar de oorspronkelijke OneNote-bestanden tot u het geïmporteerde document hebt gecontroleerd.
Bij het importeren worden de gegevens omgezet en sommige OneNote-functies kunnen in Butterfly niet exact worden weergegeven.
:::

## Exporteren vanuit de OneNote-desktopapp

Deze instructies gelden voor de OneNote-desktopapp voor Windows die bij Microsoft 365 en recente desktopversies van Microsoft Office wordt geleverd.

Wacht met exporteren tot OneNote het notitieblok volledig heeft gesynchroniseerd. Dat is vooral belangrijk voor notitieblokken op OneDrive of SharePoint.

### Een heel notitieblok exporteren

1. Open het notitieblok in de OneNote-desktopapp.
2. Selecteer linksboven **Bestand**.
3. Selecteer **Exporteren**.
4. Kies onder **Huidige exporteren** de optie **Notitieblok**.
5. Kies onder **Indeling selecteren** de optie **OneNote-pakket (`*.onepkg`)**.
6. Selecteer **Exporteren**.
7. Kies een lokale map en geef het exportbestand een naam.
8. Selecteer **Opslaan**.

U kunt het aangemaakte `.onepkg`-bestand nu importeren in Butterfly.

Het pakket bevat de secties en sectiegroepen van het notitieblok. Butterfly gebruikt deze structuur om de geïmporteerde pagina’s te benoemen en te ordenen.

:::note
De beschikbare indelingen kunnen per OneNote-versie verschillen. Ontbreekt **OneNote-pakket (`*.onepkg`)**, exporteer de secties dan afzonderlijk als `.one`-bestanden volgens de onderstaande instructies.
:::

### Eén sectie exporteren

1. Open het notitieblok in de OneNote-desktopapp.

2. Selecteer de sectie die u wilt exporteren.

3. Selecteer **Bestand**.

4. Selecteer **Exporteren**.

5. Kies onder **Huidige exporteren** de optie **Sectie**.

6. Kies onder **Indeling selecteren** de optie **OneNote-sectie (`*.one`)**.

   Afhankelijk van de OneNote-versie heet deze optie mogelijk **OneNote 2010–2016-sectie (`*.one`)**.

7. Selecteer **Exporteren**.

8. Kies een lokale map en geef de sectie een naam.

9. Selecteer **Opslaan**.

Herhaal deze stappen voor elke sectie die u naar Butterfly wilt overzetten.

Bij het afzonderlijk exporteren van secties blijft de structuur van het hele notitieblok niet in één bestand bewaard. Elk `.one`-bestand wordt afzonderlijk geïmporteerd.

### Gebruik geen PDF voor de OneNote-import

OneNote biedt ook exportindelingen zoals PDF en XPS. Deze indelingen bewaren het uiterlijk van de pagina’s zonder de oorspronkelijke OneNote-structuur.

Kies `.one` of `.onepkg` om bewerkbare inhoud zoals tekst, handschrift, afbeeldingen, tabellen en bijlagen door Butterfly te laten omzetten.

Importeer alleen een PDF als een niet-bewerkbare weergave van de OneNote-pagina’s volstaat.

## Een notitieblok downloaden via OneNote voor het web

Microsoft biedt ook de mogelijkheid om notitieblokken te downloaden via OneNote voor het web.

Dit kan momenteel alleen voor notitieblokken in een persoonlijk OneDrive-account. Voor notitieblokken in een zakelijk of schoolaccount van OneDrive of op SharePoint is dit niet mogelijk.

1. Open OneNote voor het web in een browser.
2. Zoek het notitieblok in de lijst.
3. Klik met de rechtermuisknop op het notitieblok.
4. Selecteer **Notitieblok exporteren**.
5. Bevestig de export.
6. Wacht tot de download is voltooid.
7. Pak het gedownloade ZIP-bestand uit.

Het uitgepakte notitieblok bevat meestal een `.one`-bestand per sectie en een `.onetoc2`-bestand met de inhoudsopgave.

Butterfly kan het gedownloade ZIP-bestand en het `.onetoc2`-bestand nog niet rechtstreeks importeren. Importeer de `.one`-sectiebestanden één voor één.

Voor een compleet notitieblok met zoveel mogelijk van de oorspronkelijke structuur gebruikt u bij voorkeur de `.onepkg`-export van de Windows-desktopapp, indien beschikbaar.

## Het bestand importeren in Butterfly

1. Open Butterfly.
2. Open een bestaand Butterfly-document of maak een nieuw document.
3. Open het dialoogvenster **Toevoegen**.
4. Selecteer **OneNote**.
5. Kies het geëxporteerde `.one`- of `.onepkg`-bestand.
6. Wacht tot Butterfly het bestand heeft gelezen en omgezet.
7. Volg eventuele instructies voor ingesloten XPS-afdrukken.
8. Controleer de geïmporteerde pagina’s.

Een `.one`-bestand bevat één sectie. Een `.onepkg`-bestand kan meerdere secties en sectiegroepen bevatten.

Butterfly maakt voor elke ondersteunde OneNote-pagina een pagina aan en probeert de volgende inhoud te behouden.

- Tekst en eenvoudige tekstopmaak
- Handschrift en inktstreken
- Afbeeldingen
- Tabellen
- Bijgevoegde bestanden
- Pagina’s van afgedrukte documenten waarvan de XPS-gegevens naar PDF kunnen worden omgezet

De namen van secties en sectiegroepen worden opgenomen in de paden van de geïmporteerde Butterfly-pagina’s.

## Beperkingen bij het importeren

OneNote en Butterfly gebruiken verschillende documentmodellen. Daarom levert het importeren niet altijd een tot op de pixel nauwkeurige of volledig bewerkbare kopie van elke pagina op.

Controleer na het importeren vooral de volgende onderdelen.

- Positie van tekst en regelafbreking
- Lettertypen die niet op dit apparaat zijn geïnstalleerd
- Complexe opmaak
- Tabellen en geneste inhoud
- Vergelijkingen en ongebruikelijke OneNote-objecten
- Ingesloten bestanden
- Pagina-achtergronden
- Afgedrukte documenten
- Interne links tussen OneNote-pagina’s
- Met een wachtwoord beveiligde of versleutelde secties

Onbekende of niet-ondersteunde OneNote-objecten kunnen worden overgeslagen. Waarschuwingen van de parser kunnen bij het geïmporteerde document of de pagina worden opgeslagen.

Grote notitieblokken importeren kan enige tijd duren. Notitieblokken met veel afbeeldingen, bijlagen of afdrukken vergen ook meer werkgeheugen en schijfruimte.

## Afgedrukte documenten en XPS-bestanden

OneNote kan ingevoegde afdrukken opslaan als XPS-bestanden. Butterfly toont deze afdrukken als PDF-elementen en moet de XPS-gegevens daarom eerst naar PDF omzetten.

### Automatisch converteren

In de desktopapp probeert Butterfly eerst de volgende opdracht uit te voeren.

```text
xpstopdf
```

Automatisch omzetten werkt alleen als `xpstopdf` is geïnstalleerd en via de systeemvariabele `PATH` bereikbaar is.

Als de opdracht ontbreekt of het omzetten mislukt, opent Butterfly het venster voor handmatige conversie.

In de webversie van Butterfly is automatische XPS-conversie niet beschikbaar.

### Handmatig converteren

Vraagt Butterfly u een XPS-afdruk handmatig om te zetten, volg dan deze stappen.

1. Selecteer **Convert manually** (Handmatig omzetten).
2. Selecteer **Export XPS** (XPS exporteren).
3. Bewaar het geëxporteerde `.xps`-bestand op een plek die u makkelijk terugvindt.
4. Zet het XPS-bestand met een extern programma om naar PDF.
5. Ga terug naar Butterfly.
6. Selecteer **Select converted PDF** (Omgezette PDF selecteren).
7. Kies het bijbehorende PDF-bestand.

Voordat de import doorgaat, controleert Butterfly of het gekozen bestand een geldige PDF lijkt te zijn.

Annuleert u de bestandskeuze, dan keert u terug naar het conversievenster en kunt u doorgaan met de OneNote-import.

U kunt ook de volgende opties kiezen.

- **Skip this file** — alleen de huidige afdruk overslaan
- **Skip all XPS files** — alle resterende XPS-afdrukken overslaan en de rest van het notitieblok importeren
- **Export XPS again** — nog een kopie van het huidige XPS-bestand opslaan

Als u een XPS-afdruk overslaat, importeert Butterfly de bijbehorende OneNote-pagina en de rest van het notitieblok nog steeds. Alleen de betreffende afdruk wordt weggelaten.

:::caution[MuPDF en XPS-bestanden uit OneNote]
MuPDF verwerkt de door OneNote gemaakte of ingesloten XPS-bestanden niet correct.

Gebruik voor deze bestanden geen op MuPDF gebaseerde hulpmiddelen zoals `mutool`.
Kies een ander programma om XPS naar PDF om te zetten.
:::

Als meerdere afgedrukte OneNote-pagina’s naar hetzelfde XPS-document verwijzen, gebruikt Butterfly de omgezette PDF opnieuw zonder u nogmaals om een conversie te vragen.

## Problemen oplossen

### De optie OneNote ontbreekt in Butterfly

Controleer of uw versie van Butterfly het importeren uit OneNote ondersteunt. U kunt bestanden met de extensie `.one` of `.onepkg` importeren.

### OneNote biedt de indeling `.onepkg` niet aan

De beschikbare exportindelingen hangen af van de OneNote-editie en de accountinstellingen.

Exporteer in dat geval elke sectie als `.one`-bestand. Voor persoonlijke OneDrive-notitieblokken kunt u het notitieblok ook downloaden via OneNote voor het web, het archief uitpakken en de `.one`-bestanden afzonderlijk importeren.

### Butterfly vraagt om `xpstopdf`

Het notitieblok bevat een of meer als XPS opgeslagen afdrukken.

Installeer `xpstopdf` en zorg dat het via `PATH` bereikbaar is, of gebruik de handmatige conversie.

### De omgezette PDF wordt geweigerd

Controleer of u de omgezette PDF hebt geselecteerd en niet het oorspronkelijke XPS-bestand of een bestand waarvan alleen de naam is gewijzigd.

Een andere extensie, van `.xps` naar `.pdf`, zet het document niet om.

### Na het importeren ontbreekt een afdruk

Mogelijk is de XPS-conversie mislukt of is het bestand overgeslagen. Importeer het notitieblok opnieuw en kies de omgezette PDF wanneer Butterfly het conversievenster opent.

### Inhoud ontbreekt of de opmaak wijkt af

Mogelijk ondersteunt de OneNote-parser of het documentmodel van Butterfly dit object nog niet. Bewaar het oorspronkelijke OneNote-notitieblok en vergelijk het met het geïmporteerde resultaat.

## Dankwoord

Voor het importeren uit OneNote gebruikt Butterfly Dart- en Flutter-koppelingen op basis van [onenote.rs](https://github.com/msiemens/onenote.rs), een in Rust geschreven opensourceparser voor Microsoft OneNote-bestanden.

Bijzondere dank aan Matthias Siemens en iedereen die aan `onenote.rs` heeft bijgedragen voor het onderzoeken en implementeren van de OneNote-bestandsindelingen.
Dankzij hun project kan Butterfly OneNote-bestanden rechtstreeks importeren.

`onenote.rs` is een onafhankelijk opensourceproject dat niet aan Microsoft verbonden is en geen officiële steun van Microsoft heeft.
