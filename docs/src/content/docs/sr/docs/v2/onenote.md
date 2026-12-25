---
title: Uvoz iz programa Microsoft OneNote
---

:::note
Ova funkcija je dostupna samo u aplikaciji Butterfly od verzije 2.6.0-beta.1.
:::

Butterfly može pretvoriti odeljke i upakovane beležnice programa Microsoft OneNote u
Butterfly dokumente.

## Podržani tipovi datoteka

Butterfly podržava sledeće OneNote formate:

- `.one` – jedan OneNote odeljak
- `.onepkg` – upakovana OneNote beležnica koja sadrži više odeljaka i
  grupa odeljaka

Za prenos cele beležnice `.onepkg` je obično najpogodniji
format. Koristite `.one` kada želite da prenesete samo jedan odeljak.

Butterfly trenutno ne uvozi direktno zasebne `.onetoc2` datoteke ni ZIP datoteku
preuzetu iz programa OneNote za veb.

:::note
Sačuvajte izvorne OneNote datoteke dok ne pregledate uvezeni dokument.
Uvoz podrazumeva konverziju i neke funkcije programa OneNote nije moguće
precizno prikazati u aplikaciji Butterfly.
:::

## Izvoz iz programa OneNote za računare

Uputstva u nastavku važe za OneNote za Windows računare,
koji dolazi uz Microsoft 365 i novije verzije paketa Microsoft
Office za računare.

Pre izvoza sačekajte da OneNote završi sinhronizaciju beležnice. To je
posebno važno za beležnice sačuvane na servisima OneDrive ili SharePoint.

### Izvoz cele beležnice

1. Otvorite beležnicu u programu OneNote za računare.
2. Izaberite **Datoteka** u gornjem levom uglu.
3. Izaberite **Izvezi**.
4. U odeljku **Izvezi trenutno** izaberite **Beležnica**.
5. U odeljku **Izaberite format** izaberite **OneNote paket (`*.onepkg`)**.
6. Izaberite **Izvezi**.
7. Izaberite lokalnu fasciklu i unesite naziv izvezene datoteke.
8. Izaberite **Sačuvaj**.

Sada možete uvesti dobijenu `.onepkg` datoteku u Butterfly.

Paket sadrži odeljke i grupe odeljaka beležnice. Butterfly
koristi ovu strukturu pri imenovanju i organizovanju uvezenih stranica.

:::note
Dostupni formati mogu se razlikovati među verzijama programa OneNote. Ako se opcija **OneNote
paket (`*.onepkg`)** ne prikazuje, izvezite odeljke zasebno kao `.one`
datoteke prema uputstvima u nastavku.
:::

### Izvoz pojedinačnog odeljka

1. Otvorite beležnicu u programu OneNote za računare.

2. Izaberite odeljak koji želite da izvezete.

3. Izaberite **Datoteka**.

4. Izaberite **Izvezi**.

5. U odeljku **Izvezi trenutno** izaberite **Odeljak**.

6. U odeljku **Izaberite format** izaberite **OneNote odeljak (`*.one`)**.

   U zavisnosti od verzije programa OneNote, ova opcija može se zvati
   **OneNote 2010–2016 odeljak (`*.one`)**.

7. Izaberite **Izvezi**.

8. Izaberite lokalnu fasciklu i unesite naziv odeljka.

9. Izaberite **Sačuvaj**.

Ponovite ove korake za svaki odeljak koji želite da prenesete u Butterfly.

Pojedinačni izvoz odeljaka ne čuva celu hijerarhiju beležnice
u jednoj datoteci. Svaka `.one` datoteka uvozi se zasebno.

### Za uvoz iz programa OneNote nemojte izvoziti u PDF

Ekran za izvoz u programu OneNote nudi i formate kao što su PDF i XPS. Ovi
formati sadrže kopiju prikaza stranica bez njihove izvorne
OneNote strukture.

Izaberite `.one` ili `.onepkg` kada želite da Butterfly konvertuje sadržaj koji se može uređivati,
kao što su tekst, rukopis, slike, tabele i prilozi.

Koristite uvoz PDF-a samo kada je dovoljan vizuelni prikaz OneNote
stranica koji se ne može uređivati.

## Druga mogućnost – preuzimanje beležnice iz programa OneNote za veb

Microsoft omogućava i preuzimanje beležnice preko programa OneNote za veb.

Ovaj način je trenutno ograničen na beležnice sačuvane na ličnom OneDrive
nalogu. Nije dostupan za beležnice sačuvane na poslovnom ili školskom
OneDrive nalogu ili na servisu SharePoint.

1. Otvorite OneNote za veb u pregledaču.
2. Pronađite beležnicu na spisku beležnica.
3. Kliknite desnim tasterom miša na beležnicu.
4. Izaberite **Izvezi beležnicu**.
5. Potvrdite izvoz.
6. Sačekajte da se beležnica preuzme.
7. Raspakujte preuzetu ZIP arhivu.

Raspakovana beležnica obično sadrži zasebne `.one` datoteke odeljaka i
`.onetoc2` datoteku sa sadržajem beležnice.

Butterfly trenutno ne može direktno uvesti preuzetu ZIP arhivu ni
`.onetoc2` datoteku. Uvozite sadržane `.one` datoteke odeljaka jednu po
jednu.

Za uvoz cele beležnice uz očuvanje većeg dela hijerarhije, dajte prednost
izvozu u `.onepkg` iz aplikacije za Windows računare kada je ta opcija
dostupna.

## Uvoz datoteke u Butterfly

1. Otvorite Butterfly.
2. Otvorite postojeći Butterfly dokument ili napravite novi.
3. Otvorite dijalog **Dodaj**.
4. Izaberite **OneNote**.
5. Izaberite izvezenu `.one` ili `.onepkg` datoteku.
6. Sačekajte da Butterfly pročita i konvertuje datoteku.
7. Prođite kroz sve dijaloge koji se odnose na ugrađene XPS otiske.
8. Pregledajte uvezene stranice.

Datotekom `.one` uvozite jedan odeljak. Datoteka `.onepkg` može sadržati više
odeljaka i grupa odeljaka.

Butterfly pravi stranicu za svaku podržanu OneNote stranicu i pokušava da
sačuva podržani sadržaj, uključujući:

- Tekst i osnovno oblikovanje obogaćenog teksta
- Rukopis i poteze mastilom
- Slike
- Tabele
- Priložene datoteke
- Stranice odštampanih dokumenata kada se njihovi XPS podaci mogu pretvoriti u PDF

Nazivi odeljaka i grupa odeljaka koriste se kao deo putanja uvezenih stranica
u aplikaciji Butterfly.

## Ograničenja uvoza

OneNote i Butterfly koriste različite modele dokumenata. Zato alat za uvoz
ne može garantovati da će kopija svake stranice biti tačna do piksela ili u potpunosti izmenljiva.

Posle uvoza posebno proverite:

- Položaj i prelamanje teksta
- Fontove koji nisu instalirani na trenutnom uređaju
- Složeno oblikovanje
- Tabele i ugnežđeni sadržaj
- Jednačine i neuobičajene OneNote objekte
- Ugrađene datoteke
- Pozadine stranica
- Odštampani dokumenti
- Unutrašnje veze između OneNote stranica
- Odeljke zaštićene lozinkom ili šifrovane odeljke

Nepodržani ili nepoznati OneNote objekti mogu biti izostavljeni. Upozorenja parsera mogu se
sačuvati uz uvezeni dokument ili stranicu.

Uvoz velikih beležnica može potrajati. Beležnice sa mnogo
slika, priloga ili odštampanih dokumenata zahtevaju i više memorije i prostora
na disku.

## Odštampani dokumenti i XPS datoteke

OneNote može čuvati umetnute otiske datoteka kao XPS datoteke. Butterfly prikazuje
ove otiske kao PDF elemente, pa XPS podatke prvo treba pretvoriti u
PDF.

### Automatska konverzija

U aplikaciji instaliranoj na računaru Butterfly prvo pokušava da pokrene sledeću
komandu:

```text
xpstopdf
```

Automatska konverzija radi samo ako je `xpstopdf` instaliran i dostupan
preko sistemske promenljive `PATH`.

Ako komanda nedostaje ili konverzija ne uspe, Butterfly pokreće postupak ručne
konverzije.

Automatska XPS konverzija nije dostupna u veb-verziji aplikacije Butterfly.

### Ručna konverzija

Kada Butterfly zatraži da ručno konvertujete XPS otisak:

1. Izaberite **Konvertuj ručno**.
2. Izaberite **Izvezi XPS**.
3. Sačuvajte izvezenu `.xps` datoteku na mestu gde ćete je lako pronaći.
4. Pretvorite XPS datoteku u PDF pomoću spoljne aplikacije.
5. Vratite se u Butterfly.
6. Izaberite **Izaberi konvertovani PDF**.
7. Izaberite odgovarajuću PDF datoteku.

Butterfly proverava da li izabrana datoteka izgleda kao ispravan PDF pre
nastavka uvoza.

Otkazivanjem izbora datoteke vraćate se u dijalog za konverziju bez otkazivanja
celog uvoza iz programa OneNote.

Možete izabrati i:

- **Preskoči ovu datoteku** – izostavlja samo trenutni otisak
- **Preskoči sve XPS datoteke** – izostavlja sve preostale XPS otiske tokom uvoza
  ostatka beležnice
- **Ponovo izvezi XPS** – čuva još jednu kopiju trenutne XPS datoteke

Preskakanjem XPS otiska ne preskačete OneNote stranicu niti otkazujete preostali
uvoz beležnice. Izostavlja se samo odgovarajući odštampani dokument.

:::caution[MuPDF i OneNote XPS datoteke]
MuPDF ne može pravilno obraditi XPS datoteke koje OneNote pravi ili ugrađuje.

Za konverziju ovih datoteka nemojte koristiti alate zasnovane na MuPDF-u, uključujući `mutool`.
Koristite drugi alat za pretvaranje XPS-a u PDF.
:::

Kada više stranica otiska u programu OneNote upućuje na isti XPS dokument, Butterfly
ponovo koristi konvertovani PDF kako ne bi više puta tražio istu konverziju.

## Rešavanje problema

### U aplikaciji Butterfly nedostaje opcija OneNote

Proverite da li koristite verziju aplikacije Butterfly koja podržava uvoz
iz programa OneNote. Alat za uvoz prihvata datoteke sa nastavcima `.one` i `.onepkg`.

### OneNote ne nudi format `.onepkg`

Dostupni formati izvoza zavise od izdanja programa OneNote i podešavanja
naloga.

Umesto toga izvezite svaki odeljak kao `.one` datoteku. Za beležnice na ličnom OneDrive nalogu
možete i preuzeti beležnicu preko programa OneNote za veb, raspakovati
arhivu i zasebno uvesti njene `.one` datoteke.

### Butterfly traži `xpstopdf`

Beležnica sadrži jedan ili više odštampanih dokumenata sačuvanih u formatu XPS.

Instalirajte `xpstopdf` i proverite da li je dostupan preko promenljive `PATH` ili koristite
postupak ručne konverzije.

### Konvertovani PDF je odbijen

Proverite da li ste izabrali PDF koji je zaista dobijen konverzijom, a ne izvornu XPS
datoteku ili preimenovanu datoteku.

Promena nastavka datoteke iz `.xps` u `.pdf` ne konvertuje dokument.

### Posle uvoza nedostaje otisak

Možda XPS konverzija nije uspela ili je datoteka preskočena. Ponovo uvezite
beležnicu i dostavite konvertovani PDF kada Butterfly prikaže
dijalog za konverziju.

### Deo sadržaja nedostaje ili je drugačije oblikovan

Možda OneNote parser ili model dokumenata aplikacije Butterfly
još ne podržava taj objekat. Sačuvajte izvornu OneNote beležnicu i uporedite je sa
rezultatom uvoza.

## Zahvalnice

Za uvoz iz programa OneNote aplikacija Butterfly koristi veze za Dart i Flutter zasnovane na
projektu [onenote.rs](https://github.com/msiemens/onenote.rs), parseru otvorenog koda za Microsoft
OneNote datoteke napisanom u jeziku Rust.

Posebno zahvaljujemo Matijasu Simensu (Matthias Siemens) i svim saradnicima na projektu `onenote.rs` za
rad na razumevanju i primeni formata datoteka programa OneNote.
Bez njihovog projekta ugrađeni uvoz OneNote datoteka u Butterfly ne bi bio
moguć.

`onenote.rs` je nezavisan projekat otvorenog koda koji nije povezan sa kompanijom Microsoft
niti ga ona zvanično podržava.
