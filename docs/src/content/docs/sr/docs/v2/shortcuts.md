---
title: Prečice
---

Prečice povezuju određene unose sa radnjama u uređivaču.

## Podešavanje prečica {#configure}

Za početak idite na `Settings` → `Inputs` i izaberite način unosa koji želite da podesite, na
primer `Mouse`, `Touch`, `Keyboard` ili `Stylus`. Prikazaće se spisak unosa koje možete podesiti
i radnji koje su im trenutno dodeljene.

Radnje se dele na [aktiviranje alata](#tool-activators)
i [radnje u dokumentu](#document-actions).

**Napomena:** Kada dodelite prečicu za dvostruki ili trostruki dodir, običan unos pokazivača privremeno se zadržava
za odgovarajući taster miša, dodir ili digitalnu olovku. Jedan kratak
dodir prosleđuje se 500 ms nakon otpuštanja. Pomeranje za više od 18 logičkih
piksela od početnog položaja odmah prosleđuje zadržani unos, pa
crtanje ne mora da čeka da istekne vreme za dodir. Podesite obe prečice za taj
unos na `None` da biste uklonili ovo zadržavanje. Prečice držanjem tastera i prečice dodirom sa dva ili
tri prsta ne uključuju zadržavanje.

## Aktiviranje alata {#tool-activators}

Kontrole možete prilagoditi promenom alata dodeljenih pojedinim unosima.

**Napomena:** Aktiviranje alata se zanemaruje dok su izabrani određeni alati, poput alata za izbor,
oznake i oblasti.

- `None`: Ovaj unos neće pokrenuti nikakvu radnju.
- `Active Tool`: Unos koristi trenutno izabrani alat na traci sa alatima.
- `Hand Tool`: Unos koristi alat Ruka kao [privremeni alat](../tools#temporary-tools),
  što vam omogućava kretanje po platnu.
- `Presets`: Izaberite unapred podešeni alat iz osnovnog ili korisničkog paketa da biste ga koristili kao
  [privremeni alat](../tools#temporary-tools), nezavisno od trake sa alatima. Oznake prečica prikazuju naziv alata, a zatim naziv paketa. Podešavanja
  čuvaju samo paket i putanju postavke, pa se njene izmene primenjuju i na unos.
- `Specific Tool on Toolbar`: Unos koristi alat sa navedenog položaja na traci kao
  [privremeni alat](../tools#temporary-tools). Položaji se
  broje
  sleva, pa ako navedete položaj `1`, biće izabran
  prvi alat sleva. Na snimku ekrana ispod prikazan je primer numerisanja položaja. Za
  informacije o promeni redosleda alata
  pogledajte [Prilagođavanje trake sa alatima](../intro/#customizing-the-toolbar).

![Numerisana traka sa alatkama](toolbar_numbered.png)

## Radnje dokumenta {#document-actions}

- `None`: Ništa se ne dešava
- `Long press`: Otvara [kontekstni meni](../context_menu)
- `Search`: Traži stranice i alate u dokumentu
- `Undo`: Pokreće [alat za opoziv](../tools/undo)
- `Redo`: Pokreće [alat za ponavljanje](../tools/redo)
- `Background`: Otvara [dijalog za pozadinu](../background)
- `Save`: Čuva stanje dokumenta
- `Change path`: Menja mesto čuvanja dokumenta u odnosu na fasciklu `Documents`
  u [direktorijumu sa podacima](../storage/#data-directory).
- `Zoom in`: Uvećava platno na trenutnom položaju. Pogledajte [Kamera](../utilities/#camera).
- `Zoom out`: Umanjuje platno na trenutnom položaju. Pogledajte [Kamera](../utilities/#camera).
- `Rotate left`: Rotira platno suprotno smeru kazaljke na satu. Pogledajte [Kamera](../utilities/#camera).
- `Rotate right`: Rotira platno u smeru kazaljke na satu. Pogledajte [Kamera](../utilities/#camera).
- `Full screen`: Uključuje ili isključuje [prikaz preko celog ekrana](../tools/full_screen)
- `Hide UI`: Sakriva sve osim platna. Da biste izašli iz ovog prikaza, kliknite na dugme `Exit` u
  donjem desnom uglu.
- `Next page`: Prelazi na sledeću [stranicu](../pages)
- `Previous page`: Prelazi na prethodnu [stranicu](../pages)
- `Select all`: Bira sve elemente na platnu
- `Paste`: Lepljenjem unosi sadržaj ostave
- `Tool 1-10`: Aktivira alat na navedenom položaju trake sa alatima

Korak rotacije i zumiranja platna možete promeniti u odeljku `Settings` → `Behaviours`.

---

## Miš

### Podešavanja miša

|                    Svojstvo | Podrazumevano | Opis                                                                   |
| --------------------------: | :-----------: | :--------------------------------------------------------------------- |
| Sakrij kursor tokom crtanja |      true     | Skriva pokazivač miša dok crtate da ne zaklanja potez. |

### Prečice miša

**Aktiviranje alata**:

- `Left`: Dok držite levi taster miša. Podrazumevano je `Active Tool`
- `Middle`: Dok držite pritisnut točkić miša. Podrazumevano je `Hand Tool`
- `Right`: Dok držite desni taster miša. Podrazumevano je `Toolbar Position 2`
- `Back`: Pri kliku na četvrti taster koji neki miševi imaju sa strane.
- `Forward`: Pri kliku na peti taster koji neki miševi imaju sa strane.

**Radnje dokumenta**:

_Sve radnje mišem u dokumentu podrazumevano su podešene na `None`._

- `2× Levo`: Kliknite dvaput na levi taster miša
- `3× Levo`: Kliknite triput na levi taster miša
- `2× Srednji`: Kliknite dvaput na točkić miša
- `3× Srednji`: Kliknite triput na točkić miša
- `2× Desno`: Kliknite dvaput na desni taster miša
- `3× Desno`: Kliknite triput na desni taster miša
- `2× Nazad`: Kliknite dvaput na četvrti taster sa strane miša, ako postoji
- `3× Nazad`: Kliknite triput na četvrti taster sa strane miša, ako postoji
- `2× Napred`: Kliknite dvaput na peti taster sa strane miša, ako postoji
- `3× Napred`: Kliknite triput na peti taster sa strane miša, ako postoji

## Dodir

### Podešavanja dodira

|      Svojstvo | Podrazumevano | Opis                                                                                                            |
| ------------: | :-----------: | :-------------------------------------------------------------------------------------------------------------- |
|       Gestovi |      true     | Omogućava pomeranje i zumiranje platna pokretima prstiju čak i kada je izabran alat za crtanje. |
| Pomeri gestom |      true     | Gestovi sa više prstiju pomeraju platno umesto da deluju na sadržaj beleške.                    |

### Prečice dodirom

**Aktiviranje alata**:

- `Touch`: Pri dodiru ekrana. Podrazumevano je `Active Tool`

**Radnje dokumenta**:

_Sve radnje dodirom u dokumentu podrazumevano su podešene na `None`._

- `Radnja pri dvostrukom pritisku`: Dodirnite ekran dvaput
- `Radnja pri trostrukom pritisku`: Dodirnite ekran triput
- `Dodir sa dva prsta`: Dodirnite ekran istovremeno sa dva prsta
- `Dodir sa tri prsta`: Dodirnite ekran istovremeno sa tri prsta

## Tastatura {#keyboard}

U odeljku **Podešavanja → Unosi → Tastatura** koristite **Prečice držanjem tastera** za aktiviranje alata,
**Opšte** i **Projekat** za radnje u dokumentu, a **Oznaka** za
[oblikovanje oznake](#editing-a-label).

Izaberite radnju i pritisnite novu kombinaciju tastera. Ako je već koristi
druga radnja, prvo promenite njenu prečicu. Dugmetom za resetovanje vratite podrazumevanu prečicu.
Ako se posle ažuriranja nova podrazumevana prečica podudara sa sačuvanom prilagođenom prečicom,
prilagođena prečica nastavlja da radi. Podešavanja tastature prikazuju obe sukobljene radnje.

### Prečice držanjem tastera

_Nema podrazumevanih podešavanja. Možete dodeliti bilo koje tastere
za **aktiviranje alata**._

### Opšte

- `Ctrl` + `N`: Nova datoteka
- `Ctrl` + `Shift` + `N`: Napravi iz šablona
- `Ctrl` + `Shift` + `S`: Izvezi
- `Ctrl` + `Shift` + `E`: Izvezi kao tekst
- `Ctrl` + `Alt` + `Shift` + `E`: Izvezi kao sliku
- `Ctrl` + `Shift` + `P`: Izvezi kao PDF
- `Ctrl` + `Alt` + `E`: Izvezi kao SVG
- `Ctrl` + `Alt` + `P`: Otvori pakete
- `Ctrl` + `Alt` + `S`: Otvori podešavanja
- `Escape`: Taster Escape

### Projekat

- `Ctrl` + `K`: Otvori pretragu
- `Ctrl` + `Z`: Opozovi
- `Ctrl` + `Y`: Ponovi
- `Ctrl` + `Shift` + `B`: Otvori dijalog za pozadinu
- `Ctrl` + `S`: Sačuvaj
- `Alt` + `S`: Promeni putanju
- `Ctrl` + `+`: Uvećaj
- `Ctrl` + `-`: Umanji
- `Ctrl` + `Shift` + `Left`: Rotiraj ulevo
- `Ctrl` + `Shift` + `Right`: Rotiraj udesno
- Držite `Shift` + `Space` i prevlačite mišem ili digitalnom olovkom za rotiranje oko centra platna (podesivo u odeljku Podešavanja → Unosi → Tastatura → Projekat)
- `F11`: Ceo ekran
- `F12`: Sakrij interfejs
- `Arrow Right`: Sledeći slajd
- `Arrow Left`: Prethodni slajd
- `Page Down`: Sledeća stranica
- `Page Up`: Prethodna stranica
- `Ctrl` + `Space`: Pauziraj prezentaciju
- `Ctrl` + `A`: Izaberi sve
- `Ctrl` + `V`: Nalepi
- `Ctrl` + (`1` - `0`): Pređi na alatku

### Uređivanje oznake

Ove prečice rade dok uređujete oznaku. Na sistemima macOS i iOS možete
koristiti i `Command` umesto `Ctrl` u podrazumevanim prečicama za oznake.

| Prečica                   | Obogaćeni tekst | Markdown          |
| ------------------------- | --------------- | ----------------- |
| `Ctrl` + `B`              | Podebljano      | Podebljano        |
| `Ctrl` + `I`              | Kurziv          | Kurziv            |
| `Ctrl` + `U`              | Podvučeno       | —                 |
| `Ctrl` + `Shift` + `X`    | Precrtano       | Precrtano         |
| `Ctrl` + obrnuti apostrof | —               | Kôd u redu teksta |
| `Ctrl` + `L`              | Poravnaj ulevo  | —                 |
| `Ctrl` + `E`              | Centar          | —                 |
| `Ctrl` + `R`              | Poravnaj udesno | —                 |
| `Ctrl` + `J`              | Obostrano       | —                 |

Izaberite tekst da biste ga oblikovali ili upotrebite prečicu pre kucanja. U formatu Markdown
prečica okružuje izbor oznakama ili postavlja kursor između njih.

## Digitalna olovka

### Podešavanja digitalne olovke

|                              Svojstvo |                  Vrednosti                  | Opis                                                                                                                                            |
| ------------------------------------: | :-----------------------------------------: | :---------------------------------------------------------------------------------------------------------------------------------------------- |
|                 Samo digitalna olovka | Automatski, Uvek uključeno, Uvek isključeno | Sprečava slučajne tragove ruke ili miša tako što dozvoljava crtanje samo digitalnom olovkom.                                    |
| Prikaži prekidač za unos samo olovkom |                 true, false                 | Kad Butterfly prepozna olovku, u uređivaču se pojavljuje prekidač za unos samo olovkom.                                         |
|                     Zanemari pritisak |              Nikada, Prvi, Uvek             | Određuje da li pritisak digitalne olovke menja potez i zaobilazi problem nepreciznog očitavanja pritiska kod pojedinih olovaka. |

### Prečice za digitalnu olovku

Digitalna olovka je podrazumevano podešena za
sledeće načine **aktiviranja alata**:

- `Stylus`: Uobičajena upotreba digitalne olovke. Podrazumevano je `Active Tool`
- `Inverted Stylus`: Upotreba okrenute digitalne olovke. Podrazumevano se koristi gumica za putanje iz osnovnog paketa (postojeće sačuvane dodele se zadržavaju)
- `First`: Dok držite primarno dugme olovke, ako je podržano. Podrazumevano je `Toolbar Position 3` (često
  gumica za putanje)
- `Second`: Dok držite sekundarno dugme olovke, ako je podržano. Podrazumevano je `Toolbar Position 2`

_Sve **radnje u dokumentu** za digitalnu olovku podrazumevano su podešene na `None`._

- `2× Digitalna olovka`: Dodirnite ekran dvaput digitalnom olovkom
- `3× Digitalna olovka`: Dodirnite ekran triput digitalnom olovkom
- `2× Okrenuta digitalna olovka`: Dodirnite ekran dvaput okrenutom digitalnom olovkom
- `3× Okrenuta digitalna olovka`: Dodirnite ekran triput okrenutom digitalnom olovkom
- `2× Prvi`: Dodirnite ekran dvaput olovkom dok držite pritisnut prvi taster
- `3× Prvi`: Dodirnite ekran triput olovkom dok držite pritisnut prvi taster
- `2× Drugi`: Dodirnite ekran dvaput olovkom dok držite pritisnut drugi taster
- `3× Drugi`: Dodirnite ekran triput olovkom dok držite pritisnut drugi taster
