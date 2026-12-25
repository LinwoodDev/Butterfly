---
title: Saradnja
---

:::caution[🧪 Eksperiment]

Ovu funkciju treba uključiti u podešavanjima eksperimenata. Pročitajte više [ovde](/community/nightly#experiments).
Sve u ovom odeljku podložno je promenama.

:::

## Uvod

Butterfly podržava saradnju od beta verzije 2.0. To znači da više osoba može istovremeno uređivati istu datoteku. Ovo je korisno kada želite da zajedno radite na dokumentu.

## Opcije saradnje

Otvorite **Opcije saradnje** u odeljku **Podešavanja → Ponašanja** ili koristite dugme sa zupčanikom pri pokretanju, pridruživanju ili pregledu sesije saradnje. Izaberite **Sačuvaj kao podrazumevano** da biste koristili svoj izbor u budućim sesijama ili **Sačuvaj za ovu sesiju** da biste ga primenili samo na trenutnu vezu.

- **Sinhronizuj traku sa alatima** deli izmene trake sa alatima. Ova opcija je podrazumevano isključena.
- **Sinhronizuj trenutnu stranicu** prati prelazak sa stranice na stranicu. Podrazumevano je isključena da bi učesnici mogli da rade na različitim stranicama. Izmene i dalje ažuriraju stranicu na kojoj su napravljene.
- **Sinhronizuj trenutnu oblast** prati kretanje između oblasti kada je uključena opcija **Sinhronizuj trenutnu stranicu**. Ova opcija je podrazumevano isključena.
- Opcije **Prikaži pokazivače saradnika** i **Prikaži preglede uživo** određuju šta vidite od aktivnosti drugih učesnika na trenutnoj stranici. Obe su podrazumevano uključene. Skrivanje pregleda uživo može poboljšati performanse na sporijim uređajima.

Za sinhronizaciju trake sa alatima, stranice ili oblasti i pošiljalac i primalac moraju uključiti odgovarajuću opciju. Privremena podešavanja sesije prestaju da važe kada prekinete vezu.

## Swamp

Swamp je protokol koji omogućava deljenje dokumenta sa drugima preko udaljenog servera. Ovo je korisno ako druga osoba nije u istoj mreži kao vi. Server će samo posredovati pri povezivanju i neće moći da čita podatke jer su svi šifrovani s kraja na kraj.

### Podešavanje Swamp-a

Napravite Swamp server na [sajtu projekta Swamp](https://swamp.linwood.dev).
Sada unesite URL servera u prikazu saradnje. URL treba da izgleda ovako: `wss://example.com` ili `ws://example.com`. Imajte na umu da su u veb-verziji dozvoljene samo bezbedne veze. Proverite i da li je server dostupan preko interneta.

Sada samo kliknite na `Start` da biste pokrenuli server. Pomoću dobijene veze možete deliti dokument sa drugima. Dovoljno je da unesu vezu u dijalog za povezivanje i kliknu na `Connect`. Tako će se povezati sa serverom i moći da uređuju dokument.

Kada kliknete na **Poveži se** ili otvorite vezu iz pozivnice, Butterfly pokušava da se pridruži kao gost. Ako server zahteva potvrdu identiteta, Butterfly otvara dijalog za unos pristupnog tokena.

Za pokretanje sesije može biti potreban token sa dozvolom za pravljenje soba. Da biste zahtevali token za pokretanje sesije i omogućili pristup gostima, podesite izvor za potvrdu identiteta i postavite `SWAMP_AUTH_REQUIRE_CONNECTION=false` i `SWAMP_AUTH_REQUIRE_CREATE=true`. Pogledajte [podešavanja potvrde identiteta za Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Izaberite **Zapamti token za ovaj server** da biste posle uspešnog povezivanja zadržali token u bezbednom skladištu. Butterfly odvojeno pamti tokene za pokretanje sesije i za pridruživanje. Da biste uklonili sačuvani token, poništite izbor u polju za potvrdu pri sledećem povezivanju pomoću tog tokena. Veze iz pozivnica ne sadrže pristupne tokene.

## WebSocket

Butterfly koristi WebSocket server koji će raditi na vašem računaru. Ovaj server mora biti dostupan preko interneta ili lokalne mreže. Klijent će se povezati sa ovim serverom. Server sinhronizuje sve izmene i događaje sa svim klijentima.

### Podešavanje servera

:::note

Ova serverska funkcija nije dostupna u veb-verziji.

:::

Prvo u podešavanjima uključite eksperiment za saradnju. Zatim otvorite dokument koji želite da delite. Kliknite na dugme za deljenje u gornjem levom uglu, desno od naslova. Otvoriće se dijalog. Kliknite na `Start server`.

Server podrazumevano osluškuje port `28005` na svim mrežnim interfejsima. To možete promeniti u dijalogu. Proverite da li klijent može da pristupi ovom serveru.
U lokalnoj mreži ovo bi trebalo da radi bez dodatnih podešavanja. Ako želite da pristupite serveru preko interneta, morate podesiti prosleđivanje porta na ruteru. Više informacija pronaći ćete [ovde](https://en.wikipedia.org/wiki/Port_forwarding/).

Ako ne možete da prosledite port, možete koristiti uslugu poput [ngrok](https://ngrok.com/). Time se pravi tunel do lokalnog servera. Ovo je korisno ako želite da delite dokument sa drugima.

Za ngrok komanda bi izgledala ovako:

```bash
ngrok http 28005
```

### Povezivanje sa serverom

Sada treba da se povežete sa serverom. Idite na početnu stranicu i kliknite na dugme sa znakom plus kao kada pravite novi dokument. U meniju ćete videti novu stavku pod nazivom `Connect`.

Kliknite na nju da biste otvorili dijalog. Ovde unesite URL za povezivanje.
Ako ste u istoj mreži, možete koristiti lokalnu IP adresu računara na kome radi server.
URL treba da izgleda ovako: `ws://{ip}:28005`. Zamenite `{ip}` IP adresom računara. IP adresu možete pronaći pomoću komande `ipconfig` na sistemu Windows ili `ifconfig` na sistemu Linux. Na Androidu IP adresu možete pronaći u podešavanjima za Wi‑Fi.

Ako niste u istoj mreži, morate koristiti javnu IP adresu računara. Možete je pronaći tako što ćete u omiljeni pretraživač uneti `what is my IP`. URL treba da izgleda kao u gornjem primeru, ali sa javnom IP adresom.

Ako koristite ngrok, podešavanje je malo drugačije. Zamenite `https` sa `wss` i na kraju dodajte port `:28005`. URL treba da izgleda ovako: `wss://{random}:28005`. Nasumični deo zamenite delom koji dobijete od servisa ngrok.
