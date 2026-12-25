---
title: Întrebări frecvente
---

Iată câteva întrebări puse frecvent.

## Web

### Cum instalez versiunea web?

Poți instala versiunea web apăsând butonul de instalare din bara de titlu.
Apoi poți folosi aplicația și offline.

### Butterfly nu se încarcă în Brave

Dacă folosești Brave și ai setat opțiunea „Block Fingerprinting” din Shields la „Aggressive”, schimb-o în „Standard” sau pur și simplu în „Block Fingerprinting”.
Apasă pictograma cu scut din bara de adrese pentru a schimba setarea.
Încearcă să actualizezi browserul la cea mai recentă versiune.

## Mobil

### S Pen nu este recunoscut

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Consultă [Compatibilitatea cu creioanele digitale](/docs/v2/stylus-support/) pentru detalii despre comportamentul actual și soluțiile provizorii.

Folosesc sistemul de introducere a datelor oferit de Flutter.
Poți urmări problema aici: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly funcționează lent

Optimizăm Butterfly la fiecare actualizare, dar uneori cauza poate fi dispozitivul tău.

1. Mai întâi, dezactivează modul de economisire a energiei pe dispozitiv.
2. Apoi setează rata de reîmprospătare a ecranului la valoarea maximă disponibilă, dacă dispozitivul permite acest lucru.

Astfel, Butterfly actualizează afișajul mai des și răspunde mai rapid la comenzi.

Dacă acești pași nu te ajută, semnalează problema pe Matrix (recomandat), Discord sau GitHub.

### Butterfly repornește în fundal

Dezactivează optimizarea bateriei pentru Butterfly.  
Pentru a economisi energie, optimizarea bateriei împiedică funcționarea normală a aplicațiilor în fundal.

Samsung și alți producători impun adesea restricții stricte de consum aplicațiilor care se închid frecvent în mod neașteptat sau supraîncălzesc dispozitivul.

Dacă nu știi cum să dezactivezi optimizarea bateriei pentru Butterfly, consultă [Don’t kill my app!](https://dontkillmyapp.com/)

### Compatibilitate cu iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterfly este disponibil pe iOS în versiune de test. Descarcă aplicația de [aici](https://butterfly.linwood.dev/downloads/ios). Vezi [aici](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878) de ce aplicația nu este disponibilă în App Store.

## Desktop

### Intrarea stylus nu este recunoscută

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Consultă [Compatibilitatea cu creioanele digitale](/docs/v2/stylus-support/) pentru detalii despre comportamentul actual, setări și linkuri către problemele raportate.

Folosesc sistemul de introducere a datelor oferit de Flutter.
Poți urmări problemele deja raportate aici:
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Aceste probleme sunt ceva mai vechi. Deocamdată, versiunea web ar trebui să funcționeze bine.
