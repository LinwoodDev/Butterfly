---
title: Alat «Oblast»
---

Alat Oblast omogućava pravljenje, uređivanje i uklanjanje oblasti.

Za pregled načina rada sa oblastima pogledajte [Oblasti](../../areas).

## Akcije

|           Miš           |        Dodir        |        Akcija       |
| :---------------------: | :-----------------: | :-----------------: |
| Levi klik i prevlačenje | Dodir i prevlačenje | Napravi novu oblast |
|       Srednji klik      |      Dva prsta      |    Pomeri platno    |
|        Desni klik       |      Dugi dodir     |     Uredi oblast    |

## Podešavanja {#configuration}

|                    Svojstvo |   Podrazumevano  | Opis                                                                                                                                                                                                                                                                                                                                                                                                                     |
| --------------------------: | :--------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|              Pitaj za naziv |       false      | Da li se pre pravljenja prikazuje zahtev za unos naziva.                                                                                                                                                                                                                                                                                                                                                 |
|                        Boja | Nije postavljeno | Opciona boja za prikaz oblasti.                                                                                                                                                                                                                                                                                                                                                                          |
| Unapred definisane postavke |       nema       | Unapred definisane veličine i odnosi stranica u kontrolama veličine oblasti.                                                                                                                                                                                                                                                                                                                             |
|                      Širina |        `0`       | Fiksna širina novih oblasti. Ako je vrednost `0`, ovo podešavanje se zanemaruje.                                                                                                                                                                                                                                                                                                         |
|                      Visina |        `0`       | Fiksna visina novih oblasti. Ako je vrednost `0`, ovo podešavanje se zanemaruje.                                                                                                                                                                                                                                                                                                         |
|       Odnos širine i visine |        `0`       | Fiksni odnos stranica novih oblasti. Izaberite postavku na segmentiranoj kontroli ili unesite željenu vrednost u polje za unos. Odnos stranica je širina podeljena visinom. Za vrednosti manje od `1` visina je veća od širine, a za vrednosti veće od `1` širina je veća od visine. Ako je vrednost `0`, ovo podešavanje se zanemaruje. |

Postoje tri unapred definisana odnosa stranica:

- Kvadrat (1:1)
- Uspravna stranica (1/sqrt(2)) – podrazumevani odnos stranica uspravnog papira A4.
- Položena stranica (sqrt(2)) – podrazumevani odnos stranica položenog papira A4.
