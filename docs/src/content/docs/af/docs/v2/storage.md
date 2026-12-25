---
title: Berging
sidebar_position: 2
---

Daar is verskeie maniere om notas in Butterfly te stoor.
Jy kan jou toestel se berging of wolkberging (WebDAV) gebruik.

## Datagids {#data-directory}

Die datagids is waar dokumente, sjablone en pakke gestoor word.
Op die werkskerm kry jy dit in `~/Documents/Linwood/Butterfly`.
Op mobiele toestelle is dit in `getExternalFilesDir(null)/Linwood/Butterfly`.
Jy kan dit ook onder [Instellings → Data](../settings/#data-and-connections) verander.

In dié gids sal jy die gidse `Documents`, `Templates` en `Packs` kry.

Wanneer jy **Instellings → Data → Datagids** verander, skuif die bestaande toepassingdata
na die nuwe gids. Om deur ander gidse te blaai en dié gids te behou,
voeg eerder plaaslike verbindings by.

## Plaaslike verbindings {#local}

In die geïnstalleerde toepassing, maak **Instellings → Verbindings → Voeg verbinding by → Plaaslik** oop.
Kies ’n naam en ’n basisgids en kies dan **Skep**. Voeg ’n verbinding by vir
elke bergingsplek waardeur jy wil blaai. Gebruik **Bronne** in die lêeraansig om
tussen die verstekberging en jou verbindings te wissel. Jy kan ook ’n
verstekverbinding in Instellings kies.

’n Verbinding met die basisgids `/mnt/data/notes` stoor by verstek notas in
`/mnt/data/notes/Documents`, sjablone in `/mnt/data/notes/Templates` en pakke
in `/mnt/data/notes/Packs`. Maak **Gevorderd** oop om dié gidse te verander:

| Dokumentgids                                         | Waar notas gestoor word                       |
| ---------------------------------------------------- | --------------------------------------------- |
| Leeg                                                 | Dokumente vir hierdie verbinding gedeaktiveer |
| `Documents` (Verstek)             | `/mnt/data/notes/Documents`                   |
| `myfolder`                                           | `/mnt/data/notes/myfolder`                    |
| `.`                                                  | Regstreeks in `/mnt/data/notes`               |
| `/mnt/other/notes` (absolute pad) | `/mnt/other/notes`                            |

Dieselfde reëls geld vir die velde vir die sjabloon- en pakgidse. ’n Leë veld
deaktiveer die betrokke soort gids vir hierdie verbinding sonder om ’n vervangende
gids te skep. Gebruik `.` om lêers direk in die basisgids te stoor.
As jy die basisgids leeg laat, moet elke geaktiveerde gids ’n absolute pad hê.
Wanneer jy ’n gids kies, kry jy toegang daartoe. Die bestaande lêers daarin word
nie ingevoer of geskuif nie. Bestaande verbindings behou hul opgestelde gidsstruktuur.

Paaie **binne die lêeraansig** is relatief tot die gekose bron se
dokumentgids. Byvoorbeeld, `/myfolder/note.bfly` binne ’n verbinding waarvan die dokumentgids
`/mnt/data/notes` is, beteken `/mnt/data/notes/myfolder/note.bfly` op die skyf.
Moenie die volledige toestelpad in die lêeraansig of in ’n sjabloon se notagids invoer nie.
Voer toestelpaaie eerder in die verbinding se gidsinstellings in.

### Maak verbindings oop en verwyder hulle

’n Nota wat via ’n verbinding oopgemaak is, wys `@connection_name` ná sy pad om
die bron aan te dui. ’n `.bfly`- of `.tbfly`-nota wat jy via jou toestel se lêerbestuurder
oopmaak, gebruik sy toestelpad en stoor weer na dieselfde lêer. Dit het nie ’n
verbindingsnaam nodig nie. Wanneer jy ander formate invoer, word ’n nuwe Butterfly-nota geskep sodra jy stoor.

Wanneer jy ’n verbinding verwyder, verwyder jy net sy opstelling uit Butterfly. Geen notas, sjablone of pakke in die gekoppelde gidse
word geskrap of geskuif nie. Voeg die
verbinding weer by om daardeur te blaai. ’n Oop dokument waarvan die verbinding verwyder is,
kan nie meer daar gestoor word nie. Koppel weer of voer die nota na ’n ander gids uit.

## Web {#web}

Die toepassing se data word in jou blaaier gestoor. Dit word plaaslik gestoor.
Maak jou blaaier se ontwikkelaarnutsgoed oop om die data te sien.

## Inheemse platforms

Die toepassing stoor die data by verstek in die subgids "Linwood/Butterfly" in jou dokumentgids. Dié gids word geskep wanneer jy die eerste keer data stoor. Jy kan dié gids in die instellings verander.

## Afstandberging {#remote}

:::note

Hierdie funksie is nie op die web beskikbaar nie.

:::

Jy kan die toepassing se data op ’n afgeleë bediener stoor. Dit is nuttig as jy data met ander wil deel of meer as een rekenaar het. Tans word slegs die `WebDAV`-protokol ondersteun.

Om ’n afgeleë bediener by te voeg, maak [Instellings → Verbindings](../settings/#data-and-connections) oop en voeg ’n verbinding by.
Voer die afgeleë bediener se URL en die gebruikersnaam en wagwoord in. Daarna kan jy die gids kies waarin die data gestoor word.

Raadpleeg die dokumentasie om die WebDAV-URL te kry:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (dit behoort só te lyk: `https://nextcloud.example.com/remote.php/dav/files/username/`. Vervang `username` en `nextcloud.example.com` met die regte waardes)

### Instruksies vir Nextcloud

#### Hoe om die URL te kry

1. Gaan na `Files`
  ![](@assets/img/webDAV/URLstep1.png)
2. Druk die `Files settings`-knoppie onderaan die sybalk
  ![](@assets/img/webDAV/URLstep2.png)
3. Rollees af na die `WebDAV`-afdeling en kopieer die volledige URL wat daar verskyn
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Gaan na Butterfly en plak die URL in die URL-veld
  ![](@assets/img/webDAV/URLstep5.png)

#### Hoe om die wagwoord en gebruikersnaam te kry

1. Druk die profielfoto in die hoek om jou Nextcloud-rekeningbesonderhede oop te maak
2. Druk dan `Settings`
  ![](@assets/img/webDAV/Name1.png)
3. Rollees op die Sekuriteit-oortjie af na `Devices & sessions`
4. Voer enige naam in die veld vir die toepassing se naam in
   - "Butterfly Connection" is ’n goeie naam omdat dit duidelik en maklik herkenbaar is.
5. Druk die knoppie met die naam `Create new app password`
  ![](@assets/img/webDAV/Name2.png)
6. Kopieer ná stawing die gebruikersnaam wat by die toepassingwagwoord op die blad verskyn en plak dit in die gebruikersnaamveld in Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Kopieer laastens die wagwoord en plak dit in die wagwoordveld in Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Voltooi die verbindingsopstelling

Nadat jy dit gedoen het, druk die `Connect`-knoppie.

As jy alles reg gedoen het, sal daar nuwe opsies onderaan die opwipvenster verskyn.
![Twee nuwe invoervelde verskyn onderaan die lys in die opwipvenster](@assets/img/webDAV/Directory1.jpg)

Tik die naam van die verbinding in die `Name`-veld. Jy kan enige naam kies.

Dui dan in die `Directory`-veld aan waar in dié wolkberging Butterfly jou data moet stoor.

Byvoorbeeld:
As jy `ButterflyDocs` by `Directory` invul, stoor Butterfly al jou lêers in die `ButterflyDocs`-gids in jou wolkberging.

:::note

- Vermy liewer simbole in gidsname
- Butterfly skep die gids as dit nog nie bestaan nie
:::

Nadat jy die naam van die gids ingetik het waarin Butterfly jou notas moet stoor, druk `Create`.

Dis al. Wolksinchronisasie behoort nou te werk. 🎉

### Vanlyn sinkronisering {#offline}

Met dié funksie kan jy die lêers op afgeleë bedieners redigeer terwyl jy vanlyn is.
Maak die opwipkieslys van ’n lêer of gids oop en klik op `Sync`. Dit laai die lêer of gids af en stoor dit plaaslik. Om die hele wortelgids te sinkroniseer, klik op die regmerkie wanneer jy die verbinding skep. Jy kan ook in die instellings op die afgeleë verbinding klik en dan op die regmerkie in die bestuursafdeling klik.

Daar is ’n paar beperkings:

- Jy kan nie ’n lêer of gids skrap terwyl jy vanlyn is nie.
- Jy kan nie vanlyn sjablone byvoeg, redigeer of skrap nie.

## Ander bergingsmetodes

As jy die toepassing op jou toestel geïnstalleer het, kan jy ook die toepassing se gids met jou gunstelingplatform sinkroniseer.
Google Drive het [’n amptelike toepassing](https://www.google.com/drive/download/) vir Windows en daar is nie-amptelike toepassings in die Play Store.
Op Linux kan jy ook die stelsel se eie afgeleë berging gebruik en jou datagids daarna laat wys, of op Voeg verbinding by klik en nuwe eksterne berging byvoeg.

## Ondersteunde lêertipes {#supported-file-types}

Butterfly kan SVG, Butterfly-notas (.bfly) en rou Butterfly-notas (.tbfly) invoer.

Sien [Invoer](../importing/) en [Uitvoer](../exporting/) vir die stappe om lêers in ’n dokument in te bring of uitvoerlêers te skep.

### Butterfly-nota (.bfly)

Dit is die aanbevole lêerformaat vir die stoor van notas.

Dit is ’n ZIP-argief met inligting oor die nota, meestal in JSON-lêers.
Hierdie JSON-lêers is in hul rou vorm nie vir maklike lees deur mense geformateer nie.

### Onverpakte Butterfly-nota (.tbfly)

Hierdie lêer word aanbeveel vir weergawebeheersagteware soos Git.

Die lêer is **nie** ’n ZIP-argief nie, maar ’n _JSON_-lêer.
Dit bevat al die inligting oor die nota in ’n enkele, netjies geformateerde JSON-lêer wat maklik lees. Dit laai stadiger as ’n gewone Butterfly-nota.

### SVG

Hierdie lêertipe stoor geen inligting oor die nota nie!
Wanneer jy dié lêer in Butterfly invoer, word dit as ’n enkele prent hanteer.

Gebruik dit _SLEGS_ wanneer Butterfly die nota nie moet wysig nie.
