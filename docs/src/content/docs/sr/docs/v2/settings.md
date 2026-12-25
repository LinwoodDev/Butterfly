---
title: Podešavanja
---

Otvorite **Podešavanja** dugmetom sa zupčanikom na početnom ekranu ili iz menija Butterfly u dokumentu. Koristite polje za pretragu da biste pronašli podešavanje po nazivu. Mnoge stranice podešavanja nude i radnju za vraćanje tog odeljka na podrazumevane vrednosti.

## Opšte i personalizacija

Odeljak **Opšte** prikazuje trenutnu verziju i veze do beležaka o izdanjima, podrške, izvornog koda i informacija o projektu. **Personalizacija** obuhvata temu, dizajn, jezik, gustinu interfejsa, režim visokog kontrasta i sistemsku naslovnu traku tamo gde je dostupna.

Izaberite **Kopiraj informacije o sistemu** da biste kopirali verziju aplikacije Butterfly, dostupne podatke o uređaju i operativnom sistemu i prijavljenu količinu RAM-a. Opcija **Prijavi grešku** omogućava vam da pregledate ove podatke i odlučite da li ćete ih uključiti u obrazac na GitHub-u. Polje **Relevantni ispis dnevnika** uključuje podatke o sistemu, trenutnu grešku i trag steka poziva kada su dostupni, kao i do tri upozorenja ili greške iz poslednjih pet minuta. Dugačke stavke se skraćuju. Uklonite privatne podatke iz pregleda pre otvaranja GitHub-a. Veza šalje uključene podatke servisima Linwood i GitHub.

## Ponašanje

Izaberite da li Butterfly čuva automatski, čuva sa odlaganjem, zadržava vidljivo dugme Sačuvaj ili zahteva ručno čuvanje. Ako izaberete automatsko čuvanje sa odlaganjem, ovde podesite i trajanje odlaganja. Možete izabrati i šta se otvara pri pokretanju i da li se aplikacija pokreće preko celog ekrana.

Stranica **Stanja dokumenta** u odeljku Ponašanje određuje koje delove stanja uređivača Butterfly pamti između sesija. Može pamtiti trenutnu stranicu, položaj kamere, zaključavanja, izabrani alat, navigator, slojeve i oblasti. To su postavke prikaza i uređivanja, odvojene od samog sadržaja dokumenta.

**Automatsko kadriranje sličice** određuje kako opcija **Ažuriraj sličicu pri zatvaranju** snima poslednju aktivnu stranicu. Podrazumevana opcija **Ceo sadržaj stranice** uklapa sav vidljivi sadržaj u sličicu. Izaberite **Poslednji vidljivi deo** da biste snimili prikaz koji ste ostavili na ekranu. Automatsko ažuriranje je uključeno za nove dokumente. Ručno snimanje sličice isključuje ga za taj dokument.

**Opcije saradnje** određuju podrazumevano ponašanje trake sa alatima, stranice, oblasti, pokazivača i pregleda uživo u novim [sesijama saradnje](../collaboration/#collaboration-options).

Ostala podešavanja ponašanja upravljaju kretanjem po platnu, iscrtavanjem i postavljanjem uvezenog sadržaja. Na primer, **Rasporedi po stranicama** utiče na uvoz po stranicama, dok **Razmera slike** menja veličinu uvezenih slika.

### Veličina keša slika

Opcija **Podešavanja → Ponašanje → Veličina keša slika** ograničava količinu memorije koju Butterfly koristi za keširanje slika **po otvorenom dokumentu**. Veći keš može omogućiti tečnije pomeranje kroz beleške sa mnogo slika.

Podrazumevana opcija **Automatski** bira ograničenje prema količini RAM-a koju prijavi uređaj. Ona može biti nešto manja od navedenog kapaciteta.

| Uobičajena RAM memorija uređaja | Prijavljena RAM memorija | Automatsko ograničenje po dokumentu |
| ------------------------------- | ------------------------ | ----------------------------------: |
| 4 GB ili manje                  | Manje od 5 GiB           |                             128 MiB |
| 6 GB                            | Od 5 do manje od 7 GiB   |                             192 MiB |
| 8 GB                            | Od 7 do manje od 10 GiB  |                             256 MiB |
| 12 GB                           | Od 10 do manje od 14 GiB |                             384 MiB |
| 16 GB ili više                  | 14 GiB ili više          |                             512 MiB |

Ako Butterfly ne može da utvrdi količinu RAM-a na uređaju, koristi 128 MiB.

Da biste postavili sopstveno ograničenje, prevucite klizač ili unesite tačnu vrednost u MiB. **Prošireni opseg** omogućava prevlačenje do većih vrednosti bez promene trenutnog izbora. Izaberite **Automatski** da biste vratili preporučeno ograničenje, a zatim **Sačuvaj**.

## Unosi i prikaz {#inputs-and-view}

Odeljak **Unosi** ima zasebne stranice za miš, dodir, tastaturu i digitalnu olovku. Dodelite prečice za aktiviranje alata i radnje u dokumentu, prilagodite osetljivost unosa i proverite događaje unosa pomoću testa pokazivača. Za pojedinosti o kontrolama pogledajte [Prečice](../shortcuts/) i [Podršku za digitalnu olovku](../stylus-support/).

**Prikaz** menja raspored uređivača, uključujući kontrole zumiranja, panel svojstava, položaj i veličinu trake sa alatima, navigacionu traku i preglede u navigatoru. U odeljku za početni ekran podešavate sličice datoteka i prikaz nastavaka datoteka. Ova podešavanja utiču na interfejs svih dokumenata, a [kartica Kamera u pomoćnim alatima](../utilities/#camera) menja prikaz trenutnog dokumenta.

**Kontrole kamere** mogu se podesiti na **Privremeno na mobilnim uređajima** (podrazumevano), **Skriveno**, **Privremeno** ili **Uvek**. Privremene kontrole se pojavljuju pri zumiranju ili rotiranju i postepeno nestaju posle pet sekundi neaktivnosti. Ostaju vidljive dok ih koristite ili uređujete vrednost. Opcija Privremeno na mobilnim uređajima održava kontrole stalno vidljivim na većim ekranima. U odeljku Prikaz zasebno izaberite njihov položaj, raspored i prikaz rotacije.

## Podaci i veze {#data-and-connections}

Odeljak **Podaci** nudi opcije za rezervne kopije i direktorijum podataka, upravljanje šablonima i paketima, izvoz datoteka i uvoz, izvoz ili resetovanje podešavanja. Pre promene direktorijuma sa podacima, u odeljku [Skladište](../storage/#data-directory) proverite gde Butterfly čuva dokumente i resurse za višekratnu upotrebu.

U odeljku **Veze** upravljate spoljnim skladištem na podržanim platformama sa instaliranom aplikacijom. Dodajte vezu, izaberite podrazumevanu vezu ili otvorite neku vezu da biste njome upravljali. Za korake podešavanja WebDAV-a i ponašanje sinhronizacije van mreže pogledajte [Udaljeno skladište](../storage/#remote). Veze nisu dostupne u veb aplikaciji.

## Eksperimenti i dnevnici

Odeljak **Eksperimenti** sadrži opcione funkcije koje se mogu menjati, uključujući [Saradnju](../collaboration/). **Dnevnici** pružaju dijagnostičke podatke kada treba da istražite problem ili prijavite grešku.
