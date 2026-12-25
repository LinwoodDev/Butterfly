---
title: Boje i ispune
---

Podešavanja bojenja određuju izgled poteza ili ispune. Alati [Olovka](../tools/pen/), [Oblik](../tools/shape/) i [Mnogougao](../tools/polygon/) nude podešavanja bojenja poteza i, gde je primenljivo, ispune. Otvorite svojstva alata i u kontroli bojenja izaberite jednobojnu površinu, preliv, sliku ili SVG.

## Jednobojna ispuna {#solid-color}

Koristite jednu boju za ceo potez ili ispunu. Izaberite je pomoću [birača boja](../colors/). Providna jednobojna ispuna je početna ispuna za alate kojima možete zatvoriti oblast.

| Svojstvo     | Podrazumevano                      | Opis                                                                                                          |
| ------------ | ---------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| Boja         | Crna za poteze, providna za ispune | Boja obojenog područja.                                                                       |
| Neprozirnost | 255 za poteze, 0 za ispune         | Neprozirnost od providnog (`0`) do neprozirnog (`255`). |
| Zamućenje    | 0                                  | Omekšava ivicu obojenog područja.                                                             |

## Preliv boja

Napravite prelaz između tačaka boje u linearnom ili radijalnom rasporedu. Kada postojeće bojenje promenite u preliv, njegova prva tačka koristi trenutnu boju i neprozirnost. Zajednički klizač **Neprozirnost** menja neprozirnost svih tačaka. Tačke možete uređivati i pojedinačno.

| Svojstvo     | Podrazumevano                                                   | Opis                                                                                                                             |
| ------------ | --------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Tačke boje   | Crna na `0`, bela na `1`                                        | Svaka tačka ima pomeraj, boju i vrednost neprozirnosti. Pomeraj određuje gde se boja pojavljuje. |
| Neprozirnost | 255 za novi neprozirni potez, 0 pri pretvaranju providne ispune | Menja neprozirnost svih tačaka u rasponu od `0` do `255`.                                                        |
| Zamućenje    | `0`                                                             | Omekšava obojenu ivicu.                                                                                          |

### Linearni preliv

Početni i krajnji položaj određuju osu preliva. Koordinate su relativne u odnosu na obojeni element. `(0, 0)` je njegov gornji levi ugao, a `(1, 1)` donji desni.

| Svojstvo | Podrazumevano | Opis                                 |
| -------- | ------------- | ------------------------------------ |
| Početak  | `(0, 0)`      | Početak ose preliva. |
| Kraj     | `(1, 0)`      | Kraj ose preliva.    |

### Radijalni preliv

Radijalni preliv se širi od unutrašnje tačke ka spoljašnjoj kružnici. Položaji se računaju u odnosu na obojeni element, a poluprečnici u odnosu na polovinu dijagonale njegovog graničnog pravougaonika.

| Svojstvo            | Podrazumevano                 | Opis                                                                               |
| ------------------- | ----------------------------- | ---------------------------------------------------------------------------------- |
| Centar              | `(0.5, 0.5)`                  | Centar spoljašnje kružnice u odnosu na granice elementa.           |
| Poluprečnik         | `0.5`                         | Poluprečnik spoljašnje kružnice.                                   |
| Žarište             | Isključeno, koristi se centar | Uključite da biste pomerili unutrašnju početnu tačku izvan centra. |
| Poluprečnik žarišta | `0`                           | Poluprečnik unutrašnje kružnice kada je uključena žarišna tačka.   |

## Bojenje slikom ili SVG datotekom

Koristite uvezenu rastersku sliku ili SVG kao izvor za bojenje. Izaberite **Slika** ili **SVG**, a zatim u kontrolama bojenja koristite **Uvezi** za izbor datoteke. Izvor se čuva uz dokument.

| Svojstvo     | Podrazumevano | Opis                                                                                              |
| ------------ | ------------- | ------------------------------------------------------------------------------------------------- |
| Izvor        | Ništa         | Slika ili SVG za upotrebu u obojenom području.                                    |
| Nijansa      | Bela          | Filter boje. Bela boja pri punoj neprozirnosti čuva izvorne boje. |
| Neprozirnost | 255           | Neprozirnost toniranog izvora od `0` do `255`.                                    |
| Razmera      | `0.25`        | Veličina izvorne šare u obojenom području.                                        |
| Zamućenje    | `0`           | Omekšava obojenu ivicu.                                                           |

Da biste postavili sliku ili SVG kao zaseban element na platnu, pogledajte [Uvoz](../importing/). Da biste pravougaonu oblast prekrili linijama ili tačkama, koristite [alat Tekstura](../tools/texture/). Šare za celu stranicu podešavaju se u odeljku [Pozadina](../background/).
