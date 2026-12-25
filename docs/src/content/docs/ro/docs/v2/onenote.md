---
title: Import din Microsoft OneNote
---

:::note
Această funcție este disponibilă doar în Butterfly 2.6.0-beta.1 și versiunile ulterioare.
:::

Butterfly poate converti secțiuni și blocnotesuri împachetate Microsoft OneNote în
documente Butterfly.

## Tipuri de fișiere acceptate

Butterfly acceptă următoarele formate OneNote:

- `.one` — o singură secțiune OneNote
- `.onepkg` — un blocnotes OneNote împachetat care conține mai multe secțiuni și
  grupuri de secțiuni

Pentru transferul unui blocnotes întreg, `.onepkg` este de obicei formatul cel mai
convenabil. Folosește `.one` când vrei să transferi o singură secțiune.

Momentan, Butterfly nu poate importa direct fișiere `.onetoc2` separate sau o arhivă ZIP
descărcată din OneNote pentru web.

:::note
Păstrează fișierele OneNote originale până când verifici documentul importat.
Importul presupune o conversie, iar unele funcții OneNote nu pot fi reproduse
exact în Butterfly.
:::

## Exportul din aplicația desktop OneNote

Instrucțiunile de mai jos se aplică versiunii desktop OneNote pentru Windows,
inclusă în Microsoft 365 și în versiunile desktop recente ale Microsoft
Office.

Înainte de export, așteaptă ca OneNote să termine sincronizarea blocnotesului. Acest lucru este
deosebit de important pentru blocnotesurile stocate în OneDrive sau SharePoint.

### Exportul unui blocnotes întreg

1. Deschide blocnotesul în aplicația desktop OneNote.
2. Selectează **Fișier** în colțul din stânga sus.
3. Selectați **Exportă**.
4. În secțiunea **Export element curent**, selectează **Blocnotes**.
5. În secțiunea **Selectare format**, alege **Pachet OneNote (`*.onepkg`)**.
6. Selectați **Exportă**.
7. Alege un dosar local și introdu un nume pentru fișierul exportat.
8. Selectați **Salvează**.

Acum poți importa fișierul `.onepkg` rezultat în Butterfly.

Pachetul conține secțiunile și grupurile de secțiuni ale blocnotesului. Butterfly
folosește această structură pentru a denumi și organiza paginile importate.

:::note
Formatele disponibile pot varia în funcție de versiunea OneNote. Dacă **Pachet
OneNote (`*.onepkg`)** nu apare, exportă secțiunile separat ca fișiere `.one`,
urmând instrucțiunile de mai jos.
:::

### Exportul unei singure secțiuni

1. Deschide blocnotesul în aplicația desktop OneNote.

2. Selectează secțiunea pe care vrei să o exporți.

3. Selectați **Fișier**.

4. Selectați **Exportă**.

5. În secțiunea **Export element curent**, selectează **Secțiune**.

6. În secțiunea **Selectare format**, alege **Secțiune OneNote (`*.one`)**.

   În funcție de versiunea OneNote, opțiunea se poate numi
   **Secțiune OneNote 2010–2016 (`*.one`)**.

7. Selectați **Exportă**.

8. Alege un dosar local și introdu un nume pentru secțiune.

9. Selectați **Salvează**.

Repetă acești pași pentru fiecare secțiune pe care vrei să o muți în Butterfly.

Când exporți secțiuni individuale, ierarhia completă a blocnotesului nu se păstrează
într-un singur fișier. Fiecare fișier `.one` se importă separat.

### Evită exportul în PDF pentru importul OneNote

Ecranul de export OneNote oferă și formate precum PDF și XPS. Aceste
formate conțin o copie vizuală a paginilor, fără structura lor
OneNote originală.

Alege `.one` sau `.onepkg` dacă vrei ca Butterfly să convertească elemente editabile
precum textul, scrisul de mână, imaginile, tabelele și atașamentele.

Folosește importul PDF doar când este suficientă o reprezentare vizuală needitabilă a paginilor
OneNote.

## Alternativă – Descărcarea unui blocnotes din OneNote pentru web

Microsoft oferă și posibilitatea de a descărca un blocnotes din OneNote pentru web.

Deocamdată, această metodă funcționează doar pentru blocnotesurile stocate într-un cont
OneDrive personal. Nu este disponibilă pentru blocnotesurile stocate într-un cont
OneDrive de serviciu sau școlar ori în SharePoint.

1. Deschide OneNote pentru web într-un browser.
2. Găsește blocnotesul în lista de blocnotesuri.
3. Fă clic dreapta pe blocnotes.
4. Selectează **Export blocnotes**.
5. Confirmă exportul.
6. Așteaptă descărcarea blocnotesului.
7. Dezarhivează arhiva ZIP descărcată.

Blocnotesul extras conține de obicei fișiere `.one` pentru fiecare secțiune și
un fișier `.onetoc2` cu structura blocnotesului.

Momentan, Butterfly nu poate importa direct arhiva ZIP descărcată sau
fișierul `.onetoc2`. Importă pe rând fișierele `.one` ale secțiunilor din
arhivă.

Pentru a importa un blocnotes întreg și a păstra cât mai mult din ierarhia lui, alege
exportul `.onepkg` din aplicația desktop pentru Windows, dacă această opțiune este
disponibilă.

## Importul fișierului în Butterfly

1. Deschideți Butterfly.
2. Deschide un document Butterfly existent sau creează unul nou.
3. Deschide caseta de dialog **Adăugare**.
4. Selectați **OneNote**.
5. Alege fișierul `.one` sau `.onepkg` exportat.
6. Așteaptă ca Butterfly să citească și să convertească fișierul.
7. Parcurge toate casetele de dialog referitoare la paginile imprimate XPS încorporate.
8. Verifică paginile importate.

Dintr-un fișier `.one` se importă o singură secțiune. Un fișier `.onepkg` poate conține mai multe
secțiuni și grupuri de secțiuni.

Butterfly creează câte o pagină pentru fiecare pagină OneNote acceptată și încearcă să
păstreze conținutul compatibil, inclusiv:

- Text și formatare de bază a textului
- Scris de mână și trăsături de cerneală
- Imagini
- Tabele
- Fișiere atașate
- Pagini de document imprimate, când datele XPS pot fi convertite în PDF

Numele secțiunilor și grupurilor de secțiuni fac parte din căile paginilor
importate în Butterfly.

## Limitări la import

OneNote și Butterfly folosesc modele de document diferite. Prin urmare, importul
nu garantează o copie identică până la ultimul pixel sau complet editabilă a fiecărei pagini.

După import, verifică în special:

- Poziționarea textului și trecerea la rând nou
- Fonturile care nu sunt instalate pe dispozitivul curent
- Formatarea complexă
- Tabelele și conținutul imbricat
- Ecuațiile și obiectele OneNote mai puțin obișnuite
- Fișiere încorporate
- Fundalurile paginilor
- Documente tipărite
- Linkurile interne dintre paginile OneNote
- Secțiunile protejate prin parolă sau criptate

Obiectele OneNote neacceptate sau necunoscute pot fi omise. Avertismentele analizorului pot
fi salvate și împreună cu documentul sau pagina importată.

Importul blocnotesurilor mari poate dura. Blocnotesurile cu multe
imagini, atașamente sau documente imprimate necesită și mai multă memorie și mai mult spațiu
pe disc.

## Documente imprimate și fișiere XPS

OneNote poate stoca imaginile imprimate ale fișierelor inserate ca fișiere XPS. Butterfly afișează
aceste pagini imprimate ca elemente PDF, de aceea datele XPS trebuie convertite mai întâi în
PDF.

### Conversie automată

În aplicațiile desktop native, Butterfly încearcă mai întâi să execute următoarea
comandă:

```text
xpstopdf
```

Conversia automată funcționează doar dacă `xpstopdf` este instalat și poate fi găsit
prin variabila de sistem `PATH`.

Dacă lipsește comanda sau conversia eșuează, Butterfly deschide procedura de
conversie manuală.

Conversia automată XPS nu este disponibilă în versiunea web a Butterfly.

### Conversie manuală

Când Butterfly îți cere să convertești manual o pagină imprimată XPS:

1. Selectează **Convertește manual**.
2. Selectează **Exportă XPS**.
3. Salvează fișierul `.xps` exportat într-un loc ușor de găsit.
4. Convertește fișierul XPS în PDF cu o aplicație externă.
5. Revino în Butterfly.
6. Alege **Selectează PDF-ul convertit**.
7. Selectează fișierul PDF corespunzător.

Înainte de a continua
importul, Butterfly verifică dacă fișierul selectat pare să fie un PDF valid.

Dacă anulezi selecția fișierului, revii la caseta de conversie fără a anula
întregul import OneNote.

Mai poți alege:

- **Omite acest fișier** — omite doar documentul imprimat curent
- **Omite toate fișierele XPS** — omite toate documentele imprimate XPS rămase și importă
  restul blocnotesului
- **Exportă din nou XPS** — salvează încă o copie a fișierului XPS curent

Omiterea unui document imprimat XPS nu omite pagina OneNote și nu anulează importul
restului blocnotesului. Se omite doar documentul imprimat respectiv.

:::caution[MuPDF și fișierele XPS din OneNote]
MuPDF nu poate procesa corect fișierele XPS generate sau încorporate de OneNote.

Nu folosi unelte bazate pe MuPDF, inclusiv `mutool`, pentru a converti aceste fișiere.
Folosește alt convertor din XPS în PDF.
:::

Când mai multe pagini imprimate din OneNote trimit la același document XPS, Butterfly
refolosește PDF-ul convertit fără a solicita în mod repetat aceeași conversie.

## Depanare

### Opțiunea OneNote lipsește din Butterfly

Verifică dacă folosești o versiune Butterfly care permite
importul OneNote. La import sunt acceptate fișiere cu extensiile `.one` și `.onepkg`.

### OneNote nu oferă formatul `.onepkg`

Formatele de export disponibile depind de ediția OneNote și de configurația
contului.

În acest caz, exportă fiecare secțiune ca fișier `.one`. Pentru blocnotesurile dintr-un cont personal OneDrive,
poți și să descarci blocnotesul din OneNote pentru web, să extragi
arhiva și să imporți separat fișierele `.one`.

### Butterfly solicită `xpstopdf`

Blocnotesul conține unul sau mai multe documente imprimate stocate ca XPS.

Instalează `xpstopdf` și asigură-te că este accesibil prin `PATH` sau folosește
conversia manuală.

### PDF-ul convertit este respins

Verifică dacă ai selectat PDF-ul rezultat din conversie. Este posibil să fi ales fișierul XPS
original sau un fișier redenumit.

Schimbarea extensiei din `.xps` în `.pdf` nu convertește documentul.

### După import lipsește un document imprimat

Este posibil ca procesul de conversie XPS să fi eșuat sau fișierul să fi fost omis. Importă
din nou blocnotesul și furnizează un PDF convertit când Butterfly afișează
caseta de dialog pentru conversie.

### O parte din conținut lipsește sau are altă formatare

Este posibil ca analizorul OneNote sau modelul de documente
Butterfly să nu accepte încă obiectul. Păstrează blocnotesul OneNote original și compară-l cu
rezultatul importului.

## Mulţumiri

Pentru importul OneNote, Butterfly folosește interfețe Dart și Flutter bazate pe
[onenote.rs](https://github.com/msiemens/onenote.rs), un analizor cu sursă deschisă pentru fișiere Microsoft
OneNote, scris în Rust.

Mulțumiri speciale lui Matthias Siemens și tuturor colaboratorilor proiectului `onenote.rs` pentru
eforturile de înțelegere și implementare a formatelor de fișier OneNote.
Fără proiectul lor, importul nativ al fișierelor OneNote în Butterfly nu ar fi
posibil.

`onenote.rs` este un proiect independent cu sursă deschisă, fără afiliere la
Microsoft sau susținere din partea companiei.
