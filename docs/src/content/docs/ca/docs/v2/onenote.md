---
title: Importació des del Microsoft OneNote
---

:::note
Aquesta funció només està disponible a partir de Butterfly 2.6.0-beta.1.
:::

Butterfly pot convertir seccions i blocs de notes empaquetats del Microsoft OneNote en
documents de Butterfly.

## Tipus de fitxers admesos

Butterfly admet aquests formats del OneNote:

- `.one` — una sola secció del OneNote
- `.onepkg` — un bloc de notes del OneNote empaquetat amb diverses seccions i
  grups de seccions

Per transferir un bloc de notes sencer, `.onepkg` sol ser el format
més pràctic. Fes servir `.one` si només vols transferir una secció.

Actualment, Butterfly no importa directament fitxers `.onetoc2` solts ni arxius ZIP
baixats del OneNote per al web.

:::note
Conserva els fitxers originals del OneNote fins que hagis revisat el document importat.
La importació comporta una conversió i algunes funcions del OneNote no es poden representar
amb exactitud a Butterfly.
:::

## Exportació des de l’aplicació d’escriptori del OneNote

Les instruccions següents s’apliquen a l’aplicació d’escriptori del OneNote per al Windows,
inclosa al Microsoft 365 i a les versions d’escriptori recents del Microsoft
Office.

Abans d’exportar, espera que el OneNote acabi de sincronitzar el bloc de notes. Això és
especialment important per als blocs de notes desats al OneDrive o al SharePoint.

### Exportació d’un bloc de notes sencer

1. Obre el bloc de notes a l’aplicació d’escriptori del OneNote.
2. Selecciona **Fitxer** a la cantonada superior esquerra.
3. Selecciona **Exporta**.
4. A **Exporta l’element actual**, selecciona **Bloc de notes**.
5. A **Tria el format**, selecciona **Paquet del OneNote (`*.onepkg`)**.
6. Selecciona **Exporta**.
7. Tria una carpeta local i posa un nom al fitxer exportat.
8. Selecciona **Desa**.

Ara pots importar a Butterfly el fitxer `.onepkg` resultant.

El paquet conté les seccions i els grups de seccions del bloc de notes. Butterfly
fa servir aquesta estructura per anomenar i organitzar les pàgines importades.

:::note
Els formats disponibles poden variar segons la versió del OneNote. Si no hi veus **Paquet
del OneNote (`*.onepkg`)**, exporta les seccions per separat com a fitxers `.one`
seguint les instruccions següents.
:::

### Exportació d’una sola secció

1. Obre el bloc de notes a l’aplicació d’escriptori del OneNote.

2. Selecciona la secció que vulguis exportar.

3. Selecciona **Fitxer**.

4. Selecciona **Exporta**.

5. A **Exporta l’element actual**, selecciona **Secció**.

6. A **Tria el format**, selecciona **Secció del OneNote (`*.one`)**.

   Segons la versió del OneNote, aquesta opció es pot anomenar
   **Secció del OneNote 2010–2016 (`*.one`)**.

7. Selecciona **Exporta**.

8. Tria una carpeta local i posa un nom a la secció.

9. Selecciona **Desa**.

Repeteix aquests passos per a cada secció que vulguis traslladar a Butterfly.

Exportar les seccions per separat impedeix conservar tota la jerarquia
del bloc de notes en un sol fitxer. Cada fitxer `.one` s’importa per separat.

### No exportis a PDF si vols fer servir la importació del OneNote

La pantalla d’exportació del OneNote també ofereix formats com ara PDF i XPS. Aquests
formats contenen una còpia renderitzada de les pàgines sense l’estructura original
del OneNote.

Tria `.one` o `.onepkg` si vols que Butterfly converteixi contingut editable
com ara text, escriptura a mà, imatges, taules i fitxers adjunts.

Fes servir la importació de PDF només si en tens prou amb una representació visual no editable de les pàgines
del OneNote.

## Alternativa: baixar un bloc de notes del OneNote per al web

Microsoft també permet baixar blocs de notes mitjançant el OneNote per al web.

De moment, aquest mètode es limita als blocs de notes desats en un compte personal
del OneDrive. No està disponible per als blocs de notes desats en comptes laborals o educatius
del OneDrive ni al SharePoint.

1. Obre el OneNote per al web en un navegador.
2. Busca el bloc de notes a la llista.
3. Fes clic amb el botó dret sobre el bloc de notes.
4. Selecciona **Exporta el bloc de notes**.
5. Confirma l’exportació.
6. Espera que es baixi el bloc de notes.
7. Extreu el contingut de l’arxiu ZIP que has baixat.

El bloc de notes extret sol contenir fitxers `.one` de seccions individuals i
un fitxer `.onetoc2` amb l’índex.

Actualment, Butterfly no pot importar directament ni l’arxiu ZIP baixat ni el
fitxer `.onetoc2`. Importa els fitxers de secció `.one` que conté d’un en
un.

Per importar tot un bloc de notes i conservar-ne millor la jerarquia, és preferible
exportar-lo en format `.onepkg` des de l’aplicació d’escriptori del Windows si tens aquesta opció
disponible.

## Importació del fitxer a Butterfly

1. Obre el Butterfly.
2. Obre un document existent de Butterfly o crea’n un de nou.
3. Obre el diàleg **Afegeix**.
4. Selecciona **OneNote**.
5. Tria el fitxer `.one` o `.onepkg` que has exportat.
6. Espera que Butterfly llegeixi i converteixi el fitxer.
7. Completa els diàlegs que apareguin sobre les impressions XPS incrustades.
8. Revisa les pàgines importades.

Amb un fitxer `.one` s’importa una secció. Un fitxer `.onepkg` pot contenir diverses
seccions i grups de seccions.

Butterfly crea una pàgina per a cada pàgina admesa del OneNote i intenta
conservar els continguts compatibles, entre els quals hi ha:

- Text i format bàsic de text enriquit
- Escriptura a mà i traços de tinta
- Imatges
- Taules
- Fitxers adjunts
- Pàgines de documents impresos quan les dades XPS es poden convertir a PDF

Els noms de les seccions i dels grups de seccions formen part dels camins de les pàgines
importades a Butterfly.

## Limitacions de la importació

El OneNote i Butterfly fan servir models de document diferents. Per això, l’importador
no pot garantir una còpia idèntica píxel a píxel ni totalment editable de cada pàgina.

Després de la importació, comprova especialment:

- La posició del text i els salts de línia
- Els tipus de lletra que no estan instal·lats al dispositiu actual
- Els formats complexos
- Les taules i el contingut imbricat
- Les equacions i els objectes poc habituals del OneNote
- Fitxers incrustats
- Fons de pàgina
- Documents impresos
- Els enllaços interns entre pàgines del OneNote
- Les seccions protegides amb contrasenya o xifrades

Es poden ometre els objectes del OneNote desconeguts o no admesos. També es poden desar
els avisos de l’analitzador amb el document o la pàgina que s’ha importat.

La importació de blocs de notes grans pot trigar una estona. Els blocs de notes amb moltes
imatges, fitxers adjunts o documents impresos també necessiten més memòria i espai de
disc.

## Documents impresos i fitxers XPS

El OneNote pot desar les impressions de fitxers inserides com a fitxers XPS. Butterfly mostra
aquestes impressions com a elements PDF, de manera que primer cal convertir les dades XPS a
PDF.

### Conversió automàtica

A les plataformes natives d’escriptori, Butterfly primer intenta executar l’ordre
següent:

```text
xpstopdf
```

La conversió automàtica només funciona si `xpstopdf` està instal·lat i és accessible
des del `PATH` del sistema.

Si falta l’ordre o la conversió falla, Butterfly inicia el procés de
conversió manual.

La versió web de Butterfly no permet convertir fitxers XPS automàticament.

### Conversió manual

Quan Butterfly et demani que converteixis una impressió XPS manualment:

1. Selecciona **Converteix manualment**.
2. Selecciona **Exporta l’XPS**.
3. Desa el fitxer `.xps` exportat en un lloc on el puguis trobar.
4. Converteix el fitxer XPS a PDF amb una aplicació externa.
5. Torna a Butterfly.
6. Selecciona **Tria el PDF convertit**.
7. Tria el fitxer PDF corresponent.

Butterfly comprova que el fitxer seleccionat sembli un PDF vàlid abans de
continuar la importació.

Si cancel·les el selector de fitxers, tornaràs al diàleg de conversió sense cancel·lar
tota la importació del OneNote.

També pots triar:

- **Omet aquest fitxer** — omet només la impressió actual
- **Omet tots els fitxers XPS** — omet totes les impressions XPS pendents i importa
  la resta del bloc de notes
- **Torna a exportar l’XPS** — desa una altra còpia del fitxer XPS actual

Ometre una impressió XPS no fa que se salti la pàgina del OneNote ni cancel·la la importació
de la resta del bloc de notes. Només s’omet el document imprès afectat.

:::caution[MuPDF i els fitxers XPS del OneNote]
MuPDF no gestiona correctament els fitxers XPS generats o incrustats pel OneNote.

No facis servir eines basades en MuPDF, com ara `mutool`, per convertir aquests fitxers.
Fes servir un altre convertidor d’XPS a PDF.
:::

Quan diverses pàgines impreses del OneNote fan referència al mateix document XPS, Butterfly
reutilitza el PDF convertit per estalviar-te repetir la conversió.

## Resolució de problemes

### No apareix l’opció OneNote a Butterfly

Assegura’t que fas servir una versió de Butterfly que admeti la importació
del OneNote. L’importador admet fitxers que acabin en `.one` i `.onepkg`.

### El OneNote no ofereix el format `.onepkg`

Els formats d’exportació disponibles depenen de l’edició del OneNote i de la configuració
del compte.

En aquest cas, exporta cada secció com a fitxer `.one`. Si tens un bloc de notes en un compte personal del OneDrive,
també pots baixar-lo mitjançant el OneNote per al web, extreure’n el contingut
i importar els fitxers `.one` per separat.

### Butterfly demana `xpstopdf`

El bloc de notes conté un o més documents impresos desats en format XPS.

Instal·la `xpstopdf` i assegura’t que sigui accessible des del `PATH` o fes servir el
procés de conversió manual.

### Es rebutja el PDF convertit

Comprova que hagis triat el PDF resultant de la conversió i no el fitxer XPS original
o un fitxer al qual hagis canviat el nom.

Canviar l’extensió de `.xps` a `.pdf` no converteix el document.

### Falta una impressió després de la importació

Pot ser que hagi fallat la conversió de l’XPS o que s’hagi omès el fitxer. Torna a importar
el bloc de notes i proporciona un PDF convertit quan Butterfly mostri el diàleg
de conversió.

### Falta contingut o el format és diferent

Pot ser que l’analitzador del OneNote o el model de document de Butterfly encara no admetin
l’objecte. Conserva el bloc de notes original del OneNote i compara’l amb el
resultat de la importació.

## Agraïments

La importació del OneNote a Butterfly fa servir vinculacions de Dart i Flutter basades en
[onenote.rs](https://github.com/msiemens/onenote.rs), un analitzador de fitxers del Microsoft
OneNote de codi obert escrit en Rust.

Agraïm especialment a Matthias Siemens i a totes les persones que contribueixen a `onenote.rs`
la feina d’estudi i implementació dels formats de fitxer del OneNote.
Sense aquest projecte, la importació nativa de fitxers del OneNote a Butterfly no seria
possible.

`onenote.rs` és un projecte independent de codi obert sense cap vinculació amb
Microsoft ni el seu suport oficial.
