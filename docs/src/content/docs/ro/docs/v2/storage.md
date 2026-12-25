---
title: Depozitare
sidebar_position: 2
---

Există mai multe moduri de a stoca notele în Butterfly.
Poți folosi spațiul de stocare al dispozitivului sau stocarea în cloud (WebDAV).

## Director de date {#data-directory}

În directorul de date se păstrează documentele, șabloanele și pachetele.
Pe desktop îl găsești la `~/Documents/Linwood/Butterfly`.
Pe mobil este în `getExternalFilesDir(null)/Linwood/Butterfly`.
Îl poți schimba și din [Setări → Date](../settings/#data-and-connections).

În acest director veţi găsi un folder `Documents`, `Templates` şi `Packs`.

Dacă schimbi **Setări → Date → Director de date**, datele existente ale aplicației se mută
în noul director. Pentru a răsfoi alte dosare păstrând acest director,
adaugă conexiuni locale.

## Conexiuni locale {#local}

În aplicațiile native, deschide **Setări → Conexiuni → Adaugă o conexiune → Local**.
Alege un nume și un director de bază, apoi selectează **Creează**. Adaugă o conexiune pentru
fiecare spațiu de stocare pe care vrei să îl răsfoiești. Folosește **Surse** în vizualizarea fișierelor pentru a
comuta între spațiul de stocare implicit și conexiunile tale. Poți alege și o
conexiune implicită în Setări.

Implicit, o conexiune cu directorul de bază `/mnt/data/notes` stochează notele în
`/mnt/data/notes/Documents`, șabloanele în `/mnt/data/notes/Templates`, iar pachetele
în `/mnt/data/notes/Packs`. Deschide **Avansat** pentru a schimba aceste directoare:

| Dosar documente                                       | Unde se stochează notele                       |
| ----------------------------------------------------- | ---------------------------------------------- |
| Gol                                                   | Documente dezactivate pentru această conexiune |
| `Documents` (Implicit)             | `/mnt/data/notes/Documents`                    |
| `myfolder`                                            | `/mnt/data/notes/myfolder`                     |
| `.`                                                   | Direct în `/mnt/data/notes`                    |
| `/mnt/other/notes` (cale absolută) | `/mnt/other/notes`                             |

Aceleași reguli se aplică și câmpurilor pentru directoarele de șabloane și pachete. Un câmp gol
dezactivează acel tip de director pentru conexiunea curentă fără a crea alt
dosar în locul lui. Folosește `.` pentru a stoca fișierele direct în dosarul de bază.
Dacă lași necompletat directorul de bază, trebuie să indici o cale absolută pentru fiecare director activat.
Alegerea unui director oferă acces la dosarul respectiv fără a importa sau muta
fișierele existente. Conexiunile existente își păstrează structura de directoare configurată.

Căile **din vizualizarea fișierelor** sunt relative la directorul Documents
al sursei selectate. De exemplu, `/myfolder/note.bfly` într-o conexiune în care directorul Documents
este `/mnt/data/notes` corespunde căii `/mnt/data/notes/myfolder/note.bfly` de pe disc.
Nu introduce calea completă de pe dispozitiv în vizualizarea fișierelor sau în directorul de note al unui șablon.
Introdu căile de pe dispozitiv în setările directoarelor conexiunii.

### Deschiderea și eliminarea conexiunilor

La o notă deschisă printr-o conexiune, după cale apare `@connection_name` pentru
identificarea sursei. O notă `.bfly` sau `.tbfly` deschisă din managerul de
fișiere al dispozitivului folosește calea de pe dispozitiv și se salvează în același fișier. Nu are nevoie de un
nume de conexiune. Dacă imporți alte formate, la salvare se creează o notă Butterfly nouă.

Eliminarea unei conexiuni șterge doar configurația ei din Butterfly. Această acțiune nu
șterge și nu mută notele, șabloanele sau pachetele din directoarele conectate. Adaugă din nou
conexiunea pentru a le răsfoi. Un document deschis a cărui conexiune a fost eliminată
nu mai poate fi salvat prin acea conexiune. Restabilește conexiunea sau exportă nota în alt dosar.

## Web {#web}

Datele aplicației sunt stocate în browser-ul tău. Este stocat într-un spaţiu de stocare local.
Deschideți instrumentele de dezvoltare din browser și veți vedea datele.

## Platforme native

Implicit, aplicația salvează datele în subdosarul „Linwood/Butterfly” din dosarul tău de documente. Dosarul se creează când salvezi date pentru prima dată. Acest dosar poate fi modificat în setări.

## Stocare la distanță {#remote}

:::note

Această caracteristică nu este disponibilă pe web.

:::

Datele aplicației pot fi stocate pe un server la distanță. Acest lucru este util dacă doriți să partajați datele cu alte persoane sau dacă aveți mai multe computere. În prezent, numai protocolul `WebDAV` este suportat.

Pentru a adăuga un server la distanță, deschide [Setări → Conexiuni](../settings/#data-and-connections) și adaugă o conexiune.
Adăugați adresa URL a serverului remote și numele de utilizator și parola. După aceasta, puteți specifica folderul în care sunt stocate datele.

Pentru a obține adresa URL WebDAV, consultă documentația:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (adresa ar trebui să arate astfel: `https://nextcloud.example.com/remote.php/dav/files/username/`. Înlocuiește `username` și `nextcloud.example.com` cu valorile corecte)

### Instrucțiuni pentru Nextcloud

#### Cum obții adresa URL

1. Mergi la `Files`
  ![](@assets/img/webDAV/URLstep1.png)
2. Apasă butonul `Files settings` din partea de jos a barei laterale
  ![](@assets/img/webDAV/URLstep2.png)
3. Derulează până la secțiunea `WebDAV` și copiază adresa URL completă afișată acolo
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Treci la Butterfly și lipește adresa în câmpul URL
  ![](@assets/img/webDAV/URLstep5.png)

#### Cum obții parola și numele de utilizator

1. Apasă fotografia de profil din colț pentru a deschide informațiile contului Nextcloud
2. Apoi apasă `Settings`
  ![](@assets/img/webDAV/Name1.png)
3. În fila Securitate, derulează până la `Devices & sessions`
4. Introdu orice nume în câmpul pentru numele aplicației
   - „Conexiune Butterfly” este un nume potrivit, clar și ușor de recunoscut.
5. Apasă butonul `Create new app password`
  ![](@assets/img/webDAV/Name2.png)
6. După autentificare, copiază numele de utilizator afișat pe pagină pentru parola aplicației și lipește-l în câmpul pentru numele de utilizator din Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. La final, copiază parola și lipește-o în câmpul pentru parolă din Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Finalizarea configurării conexiunii

După ce ai urmat pașii de mai sus, apasă butonul `Connect`.

Dacă ai făcut totul corect, în partea de jos a ferestrei vor apărea câmpuri noi.
![În partea de jos a listei din fereastră apar două câmpuri noi](@assets/img/webDAV/Directory1.jpg)

Introdu în câmpul `Name` numele acestei conexiuni. Poți alege orice nume.

Apoi, în câmpul `Directory`, indică unde să stocheze Butterfly datele în acest spațiu din cloud.

De exemplu,
dacă introduci `ButterflyDocs` în câmpul `Directory`, Butterfly va stoca toate fișierele tale în dosarul `ButterflyDocs` din cloud.

:::note

- Pentru siguranță, evită simbolurile în numele dosarelor
- Butterfly va crea dosarul dacă acesta nu există
:::

La final, după ce ai introdus numele dosarului în care vrei să păstrezi notele Butterfly, apasă `Create`.

Gata! Sincronizarea cu spațiul din cloud ar trebui să funcționeze acum. 🎉

### Sincronizare offline {#offline}

Această funcție vă permite să editați fișierele pe serverele la distanță în timp ce sunteți offline.
Deschideți meniul popup pe un fișier sau folder și faceți clic pe `Sync`. Acest lucru va descărca fișierul sau dosarul și îl va salva local. Pentru a sincroniza întregul director rădăcină, faceţi clic pe bifa din dialogul de creare sau faceţi clic pe telecomanda din setare şi faceţi clic pe bifa din secţiunea de gestionare.

Există câteva limitări:

- Nu puteți șterge un fișier sau un dosar în timp ce sunteți offline.
- Nu puteți adăuga, edita sau șterge șabloane în timp ce sunteți offline.

## Alte metode de depozitare

Dacă ești pe un dispozitiv nativ, poți sincroniza și directorul aplicației cu platforma ta preferată.
Google Drive are [o aplicație oficială](https://www.google.com/drive/download/) pentru Windows, iar în Magazinul Play găsești aplicații neoficiale.
Pe Linux poți folosi și sistemul nativ de stocare la distanță. Alege acest spațiu ca director de date sau adaugă un spațiu de stocare extern apăsând butonul de adăugare a unei conexiuni.

## Tipuri de fișiere acceptate {#supported-file-types}

Butterfly poate importa fișiere SVG, note Butterfly (.bfly) și note Butterfly brute (.tbfly).

Pentru a afla cum să aduci fișiere într-un document sau să generezi fișiere de ieșire, consultă [Importul](../importing/) și [Exportul](../exporting/).

### Notă Butterfly (.bfly)

Acesta este formatul recomandat pentru salvarea notelor.

Este o arhivă ZIP care conține informațiile despre notă, în principal în fișiere JSON.
Fișierele JSON incluse nu sunt optimizate pentru citire directă în forma lor brută.

### Notă Butterfly brută (.tbfly)

Acest fișier este recomandat dacă folosești un sistem de control al versiunilor precum Git.

Acest fișier **nu** este o arhivă ZIP, ci un fișier _JSON_.
Conține toate informațiile despre notă într-un singur fișier JSON, formatat pentru a fi ușor de citit. Se încarcă mai lent decât o notă Butterfly obișnuită.

### SVG

Acest tip de fișier nu salvează informații despre notă!
La importul în Butterfly, fișierul este tratat ca o singură imagine.

Folosește acest format _DOAR_ dacă nota nu trebuie modificată în Butterfly.
