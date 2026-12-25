---
title: Emmagatzematge
sidebar_position: 2
---

A Butterfly pots desar les notes de diverses maneres.
Pots fer servir l’emmagatzematge del dispositiu o el del núvol (WebDAV).

## Directori de dades {#data-directory}

Al directori de dades es desen els documents, les plantilles i els paquets.
A l’escriptori el trobaràs a `~/Documents/Linwood/Butterfly`.
Als dispositius mòbils és a `getExternalFilesDir(null)/Linwood/Butterfly`.
També ho pots canviar a [Configuració → Dades](../settings/#data-and-connections).

En aquest directori trobaràs les carpetes `Documents`, `Templates` i `Packs`.

Si canvies **Configuració → Dades → Directori de dades**, les dades existents de l’aplicació es traslladen
al directori nou. Per explorar altres carpetes i conservar aquest directori,
afegeix connexions locals.

## Connexions locals {#local}

A les plataformes natives, obre **Configuració → Connexions → Afegeix una connexió → Local**.
Tria un nom i un directori base i selecciona **Crea**. Afegeix una connexió per
a cada ubicació d’emmagatzematge que vulguis explorar. A la vista de fitxers, fes servir **Fonts** per
alternar entre l’emmagatzematge predeterminat i les teves connexions. També pots triar una
connexió predeterminada a la configuració.

Per defecte, una connexió amb el directori base `/mnt/data/notes` desa les notes a
`/mnt/data/notes/Documents`, les plantilles a `/mnt/data/notes/Templates` i els paquets
a `/mnt/data/notes/Packs`. Obre **Opcions avançades** per canviar aquests directoris:

| Directori de documents                               | On es desen les notes                        |
| ---------------------------------------------------- | -------------------------------------------- |
| Buit                                                 | Documents desactivats per a aquesta connexió |
| `Documents` (Per defecte)         | `/mnt/data/notes/Documents`                  |
| `myfolder`                                           | `/mnt/data/notes/myfolder`                   |
| `.`                                                  | Directament a `/mnt/data/notes`              |
| `/mnt/other/notes` (camí absolut) | `/mnt/other/notes`                           |

Les mateixes regles s’apliquen als camps dels directoris de plantilles i paquets. Un camp buit
desactiva aquest tipus de directori per a la connexió sense crear cap carpeta
de substitució. Fes servir `.` per desar els fitxers directament a la carpeta base.
Si deixes buit el directori base, tots els directoris activats han de tenir un camí absolut.
Triar un directori dona accés a la carpeta sense importar ni moure els fitxers
que ja conté. Les connexions existents conserven l’estructura de directoris configurada.

Els camins **dins de la vista de fitxers** són relatius al directori Documents
de la font seleccionada. Per exemple, el camí `/myfolder/note.bfly` en una connexió amb el directori Documents
a `/mnt/data/notes` correspon a `/mnt/data/notes/myfolder/note.bfly` al disc.
No introdueixis el camí complet del dispositiu a la vista de fitxers ni al directori de notes d’una plantilla.
Introdueix els camins del dispositiu a la configuració dels directoris de la connexió.

### Obrir i eliminar connexions

Quan obres una nota des d’una connexió, apareix `@connection_name` després del camí per
identificar la font. Quan obres una nota `.bfly` o `.tbfly` des del gestor de fitxers
del dispositiu, es fa servir el camí del dispositiu i els canvis es desen al mateix fitxer. No cal cap
nom de connexió. Quan importes altres formats, es crea una nota de Butterfly nova en desar.

Quan treus una connexió, només n’elimines la configuració de Butterfly. No se suprimeixen
ni es mouen les notes, les plantilles ni els paquets dels directoris connectats. Torna a afegir la
connexió per explorar-los. Si treus la connexió d’un document obert,
ja no el podràs desar en aquesta connexió. Torna a connectar-t’hi o exporta la nota a una altra carpeta.

## Web {#web}

Les dades de l’aplicació es desen al navegador. Es desen a l’emmagatzematge local.
Obre les eines de desenvolupador del navegador per veure les dades.

## Plataformes natives

Per defecte, l’aplicació desa les dades dins la carpeta de documents, en una subcarpeta anomenada «Linwood/Butterfly». Aquesta carpeta es crea el primer cop que deses dades. Pots canviar aquesta carpeta a la configuració.

## Emmagatzematge remot {#remote}

:::note

Aquesta funció no està disponible a la versió web.

:::

Les dades de l’aplicació es poden desar en un servidor remot. És útil si vols compartir les dades amb altres persones o si tens diversos ordinadors. Actualment només s’admet el protocol `WebDAV`.

Per afegir un servidor remot, obre [Configuració → Connexions](../settings/#data-and-connections) i afegeix una connexió.
Introdueix l’URL del servidor remot, el nom d’usuari i la contrasenya. Després podràs indicar la carpeta on es desen les dades.

Per obtenir l’URL de WebDAV, consulta la documentació:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (hauria de tenir aquest format: `https://nextcloud.example.com/remote.php/dav/files/username/`, substitueix `username` i `nextcloud.example.com` pels valors corresponents)

### Instruccions per a Nextcloud

#### Com obtenir l’URL

1. Ves a `Files`
  ![](@assets/img/webDAV/URLstep1.png)
2. Prem el botó `Files settings` de la part inferior de la barra lateral
  ![](@assets/img/webDAV/URLstep2.png)
3. Desplaça’t fins a la secció `WebDAV` i copia l’URL complet que hi apareix
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Torna a Butterfly i enganxa l’URL al camp corresponent
  ![](@assets/img/webDAV/URLstep5.png)

#### Com obtenir la contrasenya i el nom d’usuari

1. Prem la foto de perfil de la cantonada per accedir a les dades del compte de Nextcloud
2. A continuació, prem `Settings`
  ![](@assets/img/webDAV/Name1.png)
3. A la pestanya de seguretat, desplaça’t fins a `Devices & sessions`
4. Escriu el nom que vulguis al camp del nom de l’aplicació
   - «Connexió de Butterfly» és un nom clar i fàcil d’identificar.
5. Prem el botó `Create new app password`
  ![](@assets/img/webDAV/Name2.png)
6. Un cop feta l’autenticació, copia el nom d’usuari de la contrasenya d’aplicació que es mostra a la pàgina i enganxa’l al camp del nom d’usuari de Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Per acabar, copia la contrasenya i enganxa-la al camp de contrasenya de Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Finalitzar la configuració de la connexió

Quan hagis seguit aquests passos, prem el botó `Connect`.

Si tot ha anat bé, veuràs opcions noves a la part inferior de la finestra emergent.
![Apareixen dos camps nous al final de la llista de la finestra emergent](@assets/img/webDAV/Directory1.jpg)

Escriu el nom que vulguis per a aquesta connexió al camp `Name`.

A continuació, al camp `Directory`, indica on vols que Butterfly desi les dades dins d’aquest espai al núvol.

Per exemple,
si escrius `ButterflyDocs` al camp `Directory`, Butterfly desarà tots els fitxers a la carpeta `ButterflyDocs` del núvol.

:::note

- Per precaució, evita els símbols als noms de les carpetes
- Si la carpeta no existeix, Butterfly la crearà
:::

Per acabar, un cop indicat el nom de la carpeta on vols que Butterfly desi les notes, prem `Create`.

Ja ho tens. Ara la sincronització amb el núvol hauria de funcionar. 🎉

### Sincronització fora de línia {#offline}

Aquesta funció permet editar sense connexió els fitxers que tens en servidors remots.
Obre el menú emergent d’un fitxer o carpeta i fes clic a `Sync`. El fitxer o la carpeta es baixaran i es desaran localment. Per sincronitzar tot el directori arrel, prem la marca de verificació del diàleg de creació o selecciona el servidor remot a la configuració i prem la marca de verificació de l’apartat de gestió.

Hi ha algunes limitacions:

- Sense connexió no pots suprimir fitxers ni carpetes.
- Sense connexió no pots afegir, editar ni suprimir plantilles.

## Altres mètodes d’emmagatzematge

Si fas servir l’aplicació nativa, també pots sincronitzar-ne el directori amb la plataforma que prefereixis.
Google Drive té [una aplicació oficial](https://www.google.com/drive/download/) per al Windows i n’hi ha de no oficials a la Play Store.
Al Linux també pots fer servir el sistema natiu d’emmagatzematge remot i situar-hi el directori de dades o afegir un emmagatzematge extern amb el botó d’afegir una connexió.

## Tipus de fitxer admesos {#supported-file-types}

Butterfly permet importar fitxers SVG, notes de Butterfly (.bfly) i notes de Butterfly en brut (.tbfly).

Per saber com incorporar fitxers a un document o generar fitxers de sortida, consulta [Importació](../importing/) i [Exportació](../exporting/).

### Nota de Butterfly (.bfly)

Aquest és el format recomanat per desar notes.

És un arxiu ZIP que conté la informació de la nota, principalment en fitxers JSON.
El contingut en brut d’aquests fitxers JSON no està pensat per facilitar-ne la lectura a les persones.

### Nota de Butterfly en brut (.tbfly)

Aquest fitxer és recomanable per treballar amb programes de control de versions com ara Git.

Aquest fitxer **no** és un arxiu ZIP, sinó un fitxer _JSON_.
Conté tota la informació de la nota en un sol fitxer JSON amb un format acurat que en facilita la lectura. Triga més a carregar-se que una nota de Butterfly normal.

### SVG

Aquest tipus de fitxer no desa la informació de la nota!
Quan s’importa a Butterfly, es tracta com una sola imatge.

Fes-lo servir _NOMÉS_ quan no vulguis que Butterfly modifiqui la nota.
