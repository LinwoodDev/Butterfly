---
title: Česta pitanja
---

Evo nekoliko često postavljanih pitanja.

## Web

### Kako da instaliram veb-verziju?

Veb-verziju možete instalirati klikom na dugme za instalaciju na naslovnoj traci.
Nakon toga možete koristiti aplikaciju bez interneta.

### Butterfly se ne učitava u pregledaču Brave

Korisnici pregledača Brave koji su u zaštiti Shields opciju „Block Fingerprinting” podesili na „Aggressive” treba da je promene na „Standard” ili samo „Block Fingerprinting”.
Kliknite na ikonu štita u adresnoj traci da biste promenili podešavanje.
Pokušajte da ažurirate pregledač na najnoviju verziju.

## Mobilni uređaj

### S Pen nije prepoznat

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Pogledajte [podršku za digitalnu olovku](/docs/v2/stylus-support/) za trenutno ponašanje i privremena rešenja.

Koristim sistem za unos koji pruža radni okvir Flutter.
Prijavu problema možete pratiti ovde: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly je spor

Butterfly se optimizuje pri svakom ažuriranju, ali ponekad je uzrok problema sam uređaj.

1. Prvo isključite režim uštede energije na uređaju.
2. Zatim podesite učestalost osvežavanja ekrana na najveću dostupnu vrednost (ako uređaj to podržava)

Tako Butterfly može brže da osvežava prikaz i bolje reaguje na unos.

Ako ovi koraci ne pomognu, slobodno prijavite problem preko platformi Matrix (preporučeno), Discord ili GitHub.

### Butterfly se ponovo pokreće u pozadini

Isključite optimizaciju baterije za Butterfly.  
Radi uštede energije, optimizacija baterije sprečava normalan rad aplikacija u pozadini.

Samsung i drugi proizvođači često strogo ograničavaju potrošnju baterije za aplikacije koje se često ruše ili pregrevaju uređaj.

Ako ne znate kako da isključite optimizaciju baterije za Butterfly, ovaj sajt može pomoći: [Dont kill my app!](https://dontkillmyapp.com/)

### Podrška za iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterfly je dostupan za iOS u probnoj verziji. Kliknite [ovde](https://butterfly.linwood.dev/downloads/ios) da biste je preuzeli. [Pogledajte](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878) zašto nije dostupna u prodavnici App Store.

## Računar

### Unos olovkom se ne prepoznaje

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Pogledajte [podršku za digitalnu olovku](/docs/v2/stylus-support/) za trenutno ponašanje, podešavanja i veze do prijava problema.

Koristim sistem za unos koji pruža radni okvir Flutter.
Problem se već prati u sledećim prijavama:
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Ovi problemi su poznati već neko vreme. Veb-verzija bi zasad trebalo da radi kako treba.
