---
title: Podrška za digitalnu olovku
---

Ova stranica opisuje kako trenutno radi unos digitalnom olovkom u aplikaciji Butterfly.

## Podržane platforme

- **Android / mobilni uređaji:** Unos digitalnom olovkom ovde radi najbolje i trenutno ima najširu podršku.
- **Računari (Linux):** Unos digitalnom olovkom trenutno je ograničen podrškom za unos u Flutteru.
- **Veb:** Često je dobra alternativa kada digitalna olovka na računaru ne radi dosledno.

## Podešavanja digitalne olovke

Opcije digitalne olovke nalaze se u odeljku **Podešavanja → Unos → Digitalna olovka**:

Za ostale kontrole unosa i prikaza pogledajte [Podešavanja](../settings/#inputs-and-view).

- **Samo digitalna olovka** (izmenjeno u verziji 2.5): sprečava slučajno crtanje prstom ili dodirom dok koristite digitalnu olovku.
- **Prekidač za unos samo olovkom pri otkrivanju olovke:** kada se otkrije digitalna olovka, aktivira se brzi prekidač za unos samo olovkom. Možete ga isključiti u odeljku **Podešavanja → Unos → Digitalna olovka**.
- **Zanemari pritisak:** korisno kada podaci o pritisku nisu pouzdani. Ovo podešavanje pomaže kada Firefox pri prvom unosu prijavi pogrešan pritisak.
- **Provera unosa:** omogućava da proverite koje događaje pokazivača ili digitalne olovke vaš uređaj trenutno prijavljuje.

## Prečice digitalne olovke i provera pokazivača

Butterfly podržava prečice digitalne olovke (dodele dugmadi mogu se razlikovati u zavisnosti od uređaja i operativnog sistema). Ako prečice ne rade kako očekujete, prvo otvorite **Proveru unosa** i proverite vrednosti dugmadi:

Dugmad možete dodeliti za [aktiviranje alata i radnje u dokumentu](../shortcuts/#tool-activators).

- **Primarno dugme** se obično prikazuje kao `10` (`2`)
- **Sekundarno dugme** se obično prikazuje kao `100` (`4`) ili `100000` (`32`)

Ove vrednosti predstavljaju bitove zastavica dugmadi pokazivača.

## Poznata ograničenja razvojnog okvira

Neki problemi sa digitalnom olovkom potiču od obrade unosa u Flutteru, a ne direktno od aplikacije Butterfly.

- Problem sa praćenjem olovke S Pen na Androidu: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problem sa digitalnom olovkom na Linuxu: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Ako problem utiče na vaš sistem, ipak ga prijavite među problemima aplikacije Butterfly i navedite platformu, model uređaja i verziju aplikacije.
