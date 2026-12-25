---
title: Skladište
sidebar_position: 2
---

Beleške u aplikaciji Butterfly možete čuvati na više načina.
Možete koristiti skladište uređaja ili skladište u oblaku (WebDAV).

## Fascikla sa podacima {#data-directory}

U direktorijumu sa podacima čuvaju se dokumenti, šabloni i paketi.
Na računaru ga možete pronaći u `~/Documents/Linwood/Butterfly`.
Na mobilnim uređajima nalazi se u `getExternalFilesDir(null)/Linwood/Butterfly`.
Ovo možete promeniti i u odeljku [Podešavanja → Podaci](../settings/#data-and-connections).

U ovom direktorijumu naći ćete fascikle `Documents`, `Templates` i `Packs`.

Promena opcije **Podešavanja → Podaci → Fascikla sa podacima** premešta postojeće podatke aplikacije
u novi direktorijum. Da biste pregledali dodatne fascikle i zadržali ovaj direktorijum,
dodajte lokalne veze.

## Lokalne veze {#local}

U instaliranoj aplikaciji otvorite **Podešavanja → Veze → Dodaj vezu → Lokalno**.
Izaberite naziv i osnovni direktorijum, a zatim izaberite **Napravi**. Dodajte vezu za
svaku lokaciju skladišta koju želite da pregledate. Koristite **Izvore** u prikazu datoteka da biste
prelazili između podrazumevanog skladišta i svojih veza. U podešavanjima možete izabrati i
podrazumevanu vezu.

Veza sa osnovnim direktorijumom `/mnt/data/notes` podrazumevano čuva beleške u
`/mnt/data/notes/Documents`, šablone u `/mnt/data/notes/Templates`, a pakete
u `/mnt/data/notes/Packs`. Otvorite **Napredno** da biste promenili ove direktorijume:

| Direktorijum dokumenata                                   | Mesto čuvanja beležaka              |
| --------------------------------------------------------- | ----------------------------------- |
| Prazno                                                    | Dokumenti su isključeni za ovu vezu |
| `Documents` (Podrazumevano)            | `/mnt/data/notes/Documents`         |
| `myfolder`                                                | `/mnt/data/notes/myfolder`          |
| `.`                                                       | Direktno u `/mnt/data/notes`        |
| `/mnt/other/notes` (apsolutna putanja) | `/mnt/other/notes`                  |

Ista pravila važe za polja direktorijuma šablona i paketa. Prazno polje
isključuje taj tip direktorijuma za ovu vezu bez pravljenja zamenske
fascikle. Koristite `.` da biste čuvali datoteke direktno u osnovnoj fascikli.
Ako ostavite osnovni direktorijum prazan, za svaki uključeni direktorijum morate navesti apsolutnu putanju.
Izbor direktorijuma omogućava pristup toj fascikli bez uvoza ili premeštanja
postojećih datoteka u njoj. Postojeće veze zadržavaju podešeni raspored direktorijuma.

Putanje **unutar prikaza datoteka** računaju se u odnosu na direktorijum dokumenata
izabranog izvora. Na primer, `/myfolder/note.bfly` u vezi čiji je direktorijum
dokumenata `/mnt/data/notes` označava `/mnt/data/notes/myfolder/note.bfly` na disku.
Ne unosite punu putanju na uređaju u prikaz datoteka ili u direktorijum beležaka šablona.
Putanje na uređaju unesite u podešavanja direktorijuma veze.

### Otvaranje i uklanjanje veza

Beleška otvorena preko veze prikazuje `@connection_name` iza putanje radi
prepoznavanja izvora. Beleška tipa `.bfly` ili `.tbfly` otvorena iz upravljača datotekama
na uređaju koristi putanju na uređaju i čuva izmene u istoj datoteci. Nije joj potreban
naziv veze. Pri uvozu drugih formata nastaje nova Butterfly beleška kada je sačuvate.

Uklanjanjem veze brišu se samo njena podešavanja iz aplikacije Butterfly. Time se ne
brišu niti premeštaju beleške, šabloni i paketi u povezanim direktorijumima. Ponovo dodajte
vezu da biste ih pregledali. Otvoreni dokument čija je veza uklonjena
ne može da se sačuva preko te veze. Ponovo je uspostavite ili izvezite belešku u drugu fasciklu.

## Web {#web}

Podaci aplikacije čuvaju se u pregledaču. Smešteni su u lokalnom skladištu.
Otvorite razvojne alate u pregledaču da biste videli podatke.

## Izvorne platforme

Aplikacija podrazumevano čuva podatke u potfascikli „Linwood/Butterfly” u vašoj fascikli dokumenata. Ova fascikla se pravi pri prvom čuvanju podataka. Ovu fasciklu možete promeniti u podešavanjima.

## Udaljeno skladište {#remote}

:::note

Ova funkcija nije dostupna u veb-verziji.

:::

Podaci aplikacije mogu se čuvati na udaljenom serveru. Ovo je korisno ako želite da delite podatke sa drugima ili koristite više računara. Trenutno je podržan samo protokol `WebDAV`.

Da biste dodali udaljeni server, otvorite [Podešavanja → Veze](../settings/#data-and-connections) i dodajte vezu.
Dodajte URL udaljenog servera, korisničko ime i lozinku. Zatim možete navesti fasciklu u kojoj se čuvaju podaci.

Da biste pronašli WebDAV URL, pogledajte dokumentaciju:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (adresa treba da izgleda ovako: `https://nextcloud.example.com/remote.php/dav/files/username/`, zamenite `username` i `nextcloud.example.com` odgovarajućim vrednostima)

### Uputstva za Nextcloud

#### Kako pronaći URL

1. Idite na `Files`
  ![](@assets/img/webDAV/URLstep1.png)
2. Pritisnite dugme `Files settings` na dnu bočne trake
  ![](@assets/img/webDAV/URLstep2.png)
3. Pomerite se nadole do odeljka `WebDAV` i kopirajte ceo URL koji je tamo prikazan
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Pređite u Butterfly i nalepite URL u polje za unos URL-a
  ![](@assets/img/webDAV/URLstep5.png)

#### Kako dobiti lozinku i korisničko ime

1. Pritisnite profilnu sliku u uglu da biste otvorili podatke o svom Nextcloud nalogu
2. Zatim pritisnite `Settings`
  ![](@assets/img/webDAV/Name1.png)
3. Na kartici za bezbednost pomerite se nadole do `Devices & sessions`
4. U polje za naziv aplikacije unesite bilo koji naziv
   - „Butterfly Connection” je dobar naziv jer je jasan i prepoznatljiv.
5. Pritisnite dugme `Create new app password`
  ![](@assets/img/webDAV/Name2.png)
6. Nakon potvrde identiteta kopirajte korisničko ime prikazano uz lozinku aplikacije i nalepite ga u polje za korisničko ime u aplikaciji Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Na kraju kopirajte lozinku i nalepite je u polje za lozinku u aplikaciji Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Dovršavanje podešavanja veze

Kada završite prethodne korake, pritisnite dugme `Connect`.

Ako ste sve uradili kako treba, na dnu iskačućeg prozora pojaviće se nove opcije.
![Na dnu spiska u iskačućem prozoru pojavljuju se dva nova polja za unos](@assets/img/webDAV/Directory1.jpg)

U polje `Name` unesite naziv ove veze po svom izboru.

Zatim u polju `Directory` navedite gde u ovom skladištu u oblaku Butterfly treba da čuva podatke.

Na primer,
ako unesete `ButterflyDocs` u polje `Directory`, Butterfly će sve vaše datoteke čuvati u fascikli `ButterflyDocs` u oblaku.

:::note

- Za svaki slučaj izbegavajte posebne znakove u nazivima fascikli
- Ako fascikla ne postoji, Butterfly će je napraviti
:::

Na kraju, kada unesete naziv fascikle u kojoj želite da Butterfly čuva beleške, pritisnite `Create`.

To je sve. Sinhronizacija sa oblakom sada bi trebalo da radi. 🎉

### Sinhronizacija van mreže {#offline}

Ova funkcija omogućava uređivanje datoteka sa udaljenih servera i kada niste na mreži.
Otvorite iskačući meni datoteke ili fascikle i kliknite na `Sync`. Datoteka ili fascikla će se preuzeti i sačuvati lokalno. Da biste sinhronizovali ceo korenski direktorijum, kliknite na kvačicu u dijalogu za pravljenje ili u podešavanjima izaberite udaljeno skladište i kliknite na kvačicu u odeljku za upravljanje.

Postoji nekoliko ograničenja:

- Van mreže ne možete izbrisati datoteku ili fasciklu.
- Van mreže ne možete dodavati, uređivati ni brisati šablone.

## Drugi načini čuvanja

U aplikaciji instaliranoj na uređaju možete sinhronizovati i direktorijum aplikacije sa omiljenom platformom.
Google Drive ima [zvaničnu aplikaciju](https://www.google.com/drive/download/) za Windows, a nezvanične su dostupne u prodavnici Play.
Na Linuxu možete koristiti i ugrađeni sistem udaljenog skladišta i tamo postaviti direktorijum sa podacima ili dodati novo spoljno skladište klikom na dugme za dodavanje veze.

## Podržani tipovi datoteka {#supported-file-types}

Butterfly podržava uvoz formata SVG, Butterfly Note (.bfly) i Butterfly Raw Note (.tbfly).

Za korake unošenja datoteka u dokument ili pravljenja izlaznih datoteka pogledajte [Uvoz](../importing/) i [Izvoz](../exporting/).

### Beleška Butterfly (.bfly)

Ova vrsta datoteke preporučuje se za čuvanje beležaka.

To je ZIP arhiva koja sadrži podatke o belešci, uglavnom u JSON datotekama.
Ove JSON datoteke u izvornom obliku nisu prilagođene ljudskom čitanju.

### Neobrađena beleška Butterfly (.tbfly)

Ova datoteka preporučuje se za rad sa sistemima za kontrolu verzija kao što je Git.

Ova datoteka **nije** ZIP arhiva. To je _JSON_ datoteka.
Sadrži sve podatke o belešci u jednoj preglednoj i čitljivoj JSON datoteci. Učitava se sporije od obične Butterfly beleške.

### SVG

Ova vrsta datoteke ne čuva podatke o belešci!
Kada se uveze u Butterfly, datoteka se obrađuje kao jedna slika.

Koristite je _SAMO_ kada belešku ne treba menjati u aplikaciji Butterfly.
