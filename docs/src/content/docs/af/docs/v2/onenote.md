---
title: Invoer uit Microsoft OneNote
---

:::note
Hierdie funksie is net in Butterfly 2.6.0-beta.1 en nuwer beskikbaar.
:::

Butterfly kan Microsoft OneNote-afdelings en verpakte notaboeke na
Butterfly-dokumente omskakel.

## Ondersteunde lêertipes

Butterfly ondersteun hierdie OneNote-formate:

- `.one` — ’n enkele OneNote-afdeling
- `.onepkg` — ’n verpakte OneNote-notaboek met verskeie afdelings en
  afdelingsgroepe

Om ’n hele notaboek oor te dra, is `.onepkg` gewoonlik die gerieflikste
formaat. Gebruik `.one` om net een afdeling oor te dra.

Butterfly kan tans nie los `.onetoc2`-lêers of ’n ZIP-lêer wat jy uit OneNote vir die web
afgelaai het, direk invoer nie.

:::note
Hou die oorspronklike OneNote-lêers totdat jy die ingevoerde dokument nagegaan het.
Die dokument word tydens invoer omgeskakel en sekere OneNote-funksies kan nie
presies in Butterfly weergegee word nie.
:::

## Uitvoer uit die OneNote-werkskermtoepassing

Die aanwysings hieronder geld vir die OneNote-werkskermtoepassing op Windows,
soos ingesluit by Microsoft 365 en onlangse werkskermweergawes van Microsoft
Office.

Laat OneNote die notaboek klaar sinkroniseer voordat jy dit uitvoer. Dit is
veral belangrik vir notaboeke wat in OneDrive of SharePoint gestoor word.

### Voer ’n hele notaboek uit

1. Maak die notaboek in die OneNote-werkskermtoepassing oop.
2. Kies **Lêer** links bo.
3. Kies **Voer uit**.
4. Kies **Notaboek** onder **Voer huidige item uit**.
5. Kies **OneNote-pakket (`*.onepkg`)** onder **Kies formaat**.
6. Kies **Voer uit**.
7. Kies ’n plaaslike gids en voer ’n naam vir die uitvoerlêer in.
8. Kies **Stoor**.

Nou kan jy die nuwe `.onepkg`-lêer in Butterfly invoer.

Die pakket bevat die notaboek se afdelings en afdelingsgroepe. Butterfly
gebruik dié struktuur om die ingevoerde bladsye te benoem en te orden.

:::note
Die beskikbare formate kan tussen OneNote-weergawes verskil. As **OneNote-pakket
(`*.onepkg`)** nie verskyn nie, voer die afdelings afsonderlik as `.one`-lêers
uit volgens die aanwysings hieronder.
:::

### Voer ’n enkele afdeling uit

1. Maak die notaboek in die OneNote-werkskermtoepassing oop.

2. Kies die afdeling wat jy wil uitvoer.

3. Kies **Lêer**.

4. Kies **Voer uit**.

5. Kies **Afdeling** onder **Voer huidige item uit**.

6. Kies **OneNote-afdeling (`*.one`)** onder **Kies formaat**.

   Afhangend van jou OneNote-weergawe kan dié opsie ook
   **OneNote 2010–2016-afdeling (`*.one`)** heet.

7. Kies **Voer uit**.

8. Kies ’n plaaslike gids en voer ’n naam vir die afdeling in.

9. Kies **Stoor**.

Herhaal hierdie stappe vir elke afdeling wat jy na Butterfly wil oordra.

As jy afdelings afsonderlik uitvoer, bly die notaboek se volledige hiërargie
nie in een lêer behoue nie. Elke `.one`-lêer word afsonderlik ingevoer.

### Moenie as PDF uitvoer vir invoer uit OneNote nie

OneNote se uitvoerskerm bied ook formate soos PDF en XPS. Dié formate bevat ’n weergawe van die bladsye soos dit vertoon word
en behou nie die oorspronklike OneNote-struktuur
nie.

Kies `.one` of `.onepkg` as jy wil hê Butterfly moet redigeerbare inhoud
soos teks, handskrif, prente, tabelle en aanhegsels omskakel.

Gebruik PDF-invoer net wanneer ’n visuele kopie van die OneNote-bladsye
wat jy nie kan redigeer nie, voldoende is.

## Alternatief: Laai ’n notaboek uit OneNote vir die web af

Microsoft laat jou ook toe om ’n notaboek via OneNote vir die web af te laai.

Dié metode is tans beperk tot notaboeke wat in ’n persoonlike OneDrive-rekening
gestoor word. Dit is nie beskikbaar vir notaboeke in ’n werk- of skoolrekening
op OneDrive of in SharePoint nie.

1. Maak OneNote vir die web in ’n blaaier oop.
2. Soek die notaboek in die lys van notaboeke.
3. Regsklik op die notaboek.
4. Kies **Voer notaboek uit**.
5. Bevestig die uitvoer.
6. Wag totdat die notaboek afgelaai is.
7. Pak die afgelaaide ZIP-argief uit.

Die uitgepakte notaboek bevat gewoonlik afsonderlike `.one`-afdelinglêers en
’n `.onetoc2`-lêer vir die inhoudsopgawe.

Butterfly kan tans nie die afgelaaide ZIP-argief of die
`.onetoc2`-lêer direk invoer nie. Voer die `.one`-afdelinglêers daarin een vir een
in.

Om ’n hele notaboek in te voer en meer van die hiërargie te behou, kies verkieslik
`.onepkg` as uitvoerformaat in die Windows-werkskermtoepassing wanneer die opsie
beskikbaar is.

## Voer die lêer in Butterfly in

1. Maak Butterfly oop.
2. Maak ’n bestaande Butterfly-dokument oop of skep ’n nuwe een.
3. Maak die **Voeg by**-dialoog oop.
4. Kies **OneNote**.
5. Kies die uitgevoerde `.one`- of `.onepkg`-lêer.
6. Wag terwyl Butterfly die lêer lees en omskakel.
7. Voltooi enige dialoë oor ingebedde XPS-afdrukke.
8. Gaan die ingevoerde bladsye na.

’n `.one`-lêer voer een afdeling in. ’n `.onepkg`-lêer kan verskeie
afdelings en afdelingsgroepe bevat.

Butterfly skep ’n bladsy vir elke ondersteunde OneNote-bladsy en probeer
ondersteunde inhoud behou, waaronder:

- Teks en basiese rykteksformatering
- Handskrif en inkstrepe
- Prente
- Tabelle
- Aangehegte lêers
- Bladsye van gedrukte dokumente wanneer hul XPS-data na PDF omgeskakel kan word

Die name van afdelings en afdelingsgroepe vorm deel van die paaie van die ingevoerde
Butterfly-bladsye.

## Beperkings op invoer

OneNote en Butterfly gebruik verskillende dokumentmodelle. Die invoerfunksie kan dus nie waarborg
dat elke bladsy pixel vir pixel ooreenstem of volledig redigeerbaar is nie.

Gaan ná invoer veral die volgende na:

- Teksposisie en reëlomvou
- Lettertipes wat nie op die huidige toestel geïnstalleer is nie
- Ingewikkelde formatering
- Tabelle en geneste inhoud
- Vergelykings en ongewone OneNote-objekte
- Ingebedde lêers
- Bladsyagtergronde
- Gedrukte dokumente
- Interne skakels tussen OneNote-bladsye
- Afdelings wat met ’n wagwoord beskerm of geënkripteer is

Onbekende of nie-ondersteunde OneNote-objekte kan uitgelaat word. Waarskuwings van die ontleder kan
ook saam met die ingevoerde dokument of bladsy gestoor word.

Groot notaboeke kan ’n rukkie neem om in te voer. Notaboeke met baie
prente, aanhegsels of gedrukte dokumente verg ook meer geheue en
skyfspasie.

## Gedrukte dokumente en XPS-lêers

OneNote stoor soms afdrukke van ingevoegde lêers as XPS-lêers. Butterfly vertoon
dié afdrukke as PDF-elemente. Daarom moet die XPS-data eers na PDF
omgeskakel word.

### Outomatiese omskakeling

Op werkskermplatforms probeer die geïnstalleerde Butterfly-toepassing eers die volgende
opdrag uitvoer:

```text
xpstopdf
```

Outomatiese omskakeling werk net as `xpstopdf` geïnstalleer is en
via die stelsel se `PATH` beskikbaar is.

As die opdrag ontbreek of die omskakeling misluk, begin Butterfly die proses
vir handmatige omskakeling.

Outomatiese XPS-omskakeling is nie in die webweergawe van Butterfly beskikbaar nie.

### Handmatige omskakeling

Wanneer Butterfly jou vra om ’n XPS-afdruk handmatig om te skakel:

1. Kies **Skakel handmatig om**.
2. Kies **Voer XPS uit**.
3. Stoor die uitgevoerde `.xps`-lêer waar jy dit weer kan kry.
4. Gebruik ’n ander toepassing om die XPS-lêer na PDF om te skakel.
5. Keer terug na Butterfly.
6. Kies **Kies omgeskakelde PDF**.
7. Kies die ooreenstemmende PDF-lêer.

Butterfly kyk of die gekose lêer na ’n geldige PDF lyk voordat
die invoer voortgaan.

As jy die lêerkieser kanselleer, keer jy terug na die omskakelingsdialoog.
Die hele OneNote-invoer word nie gekanselleer nie.

Jy kan ook die volgende kies:

- **Slaan hierdie lêer oor** — laat net die huidige afdruk weg
- **Slaan alle XPS-lêers oor** — laat al die oorblywende XPS-afdrukke weg terwyl jy
  die res van die notaboek invoer
- **Voer XPS weer uit** — stoor nog ’n kopie van die huidige XPS-lêer

As jy ’n XPS-afdruk oorslaan, word die OneNote-bladsy steeds ingevoer
en die res van die notaboek se invoer gaan voort. Net die betrokke gedrukte dokument word weggelaat.

:::caution[MuPDF en OneNote se XPS-lêers]
MuPDF kan nie die XPS-lêers wat OneNote skep of inbed, korrek verwerk nie.

Moenie MuPDF-gebaseerde nutsprogramme, insluitend `mutool`, gebruik om dié lêers om te skakel nie.
Gebruik ’n ander XPS-na-PDF-omskakelaar.
:::

Wanneer verskeie OneNote-afdrukbladsye na dieselfde XPS-dokument verwys,
hergebruik Butterfly die omgeskakelde PDF sodat jy dit net een keer hoef om te skakel.

## Probleemoplossing

### Die OneNote-opsie ontbreek in Butterfly

Maak seker dat jy ’n weergawe van Butterfly gebruik wat invoer uit OneNote
ondersteun. Die invoerfunksie aanvaar lêers wat op `.one` en `.onepkg` eindig.

### OneNote bied nie ’n `.onepkg`-formaat nie

Die beskikbare uitvoerformate hang af van die OneNote-uitgawe en jou
rekeninginstellings.

Voer elke afdeling eerder as ’n `.one`-lêer uit. Vir persoonlike OneDrive-notaboeke
kan jy ook die notaboek via OneNote vir die web aflaai, die argief uitpak
en die `.one`-lêers afsonderlik invoer.

### Butterfly vra vir `xpstopdf`

Die notaboek bevat een of meer gedrukte dokumente wat as XPS gestoor is.

Installeer `xpstopdf` en maak seker dat dit via `PATH` beskikbaar is, of gebruik die stappe
vir handmatige omskakeling.

### Die omgeskakelde PDF word afgekeur

Maak seker dat jy die werklike omgeskakelde PDF gekies het en nie die oorspronklike XPS-lêer
of ’n hernoemde lêer nie.

As jy die lêernaam van `.xps` na `.pdf` verander, word die dokument nie omgeskakel nie.

### ’n Afdruk ontbreek ná invoer

Die XPS-omskakeling het dalk misluk of die lêer is oorgeslaan. Voer die notaboek weer in en verskaf ’n omgeskakelde PDF
wanneer Butterfly die omskakelingsdialoog
vertoon.

### Van die inhoud ontbreek of is anders geformateer

Die OneNote-ontleder of Butterfly se dokumentmodel ondersteun dalk
nog nie dié objek nie. Hou die oorspronklike OneNote-notaboek en vergelyk dit met die
ingevoerde resultaat.

## Erkennings

Butterfly se OneNote-invoer gebruik Dart- en Flutter-bindings wat gegrond is op
[onenote.rs](https://github.com/msiemens/onenote.rs), ’n oopbronontleder vir Microsoft OneNote-lêers
wat in Rust geskryf is.

Besondere dank aan Matthias Siemens en almal wat tot `onenote.rs` bydra vir
hul werk om die OneNote-lêerformate te verstaan en te implementeer.
Sonder hul projek sou dit nie moontlik wees om OneNote-lêers direk in Butterfly
in te voer nie.

`onenote.rs` is ’n onafhanklike oopbronprojek wat nie by Microsoft geaffilieer is
of deur Microsoft onderskryf word nie.
