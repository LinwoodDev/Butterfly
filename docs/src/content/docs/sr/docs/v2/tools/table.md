---
title: Tabela
---

Alatom Tabela dodajte mrežu ćelija na platno. Dodajte ga preko **Dodaj → Površine**, izaberite ga pa dodirnite prazno mesto ili kliknite na njega da biste napravili tabelu. Podrazumevana tabela ima tri reda i tri kolone. Početna veličina zavisi od broja redova i kolona, osim ako u svojstvima alata ne zadate fiksnu širinu ili visinu.

## Podešavanje alatke

Ponovo izaberite alat Tabela da biste otvorili njegova svojstva. Možete podesiti broj redova i kolona, širinu i visinu, boju ivica, širinu i stil poteza, boju ispune i zavisnost izgleda od uvećanja. Za boje ivica i ispune koristite [birač boja](../../colors/). Ova podešavanja važe za tabele koje napravite tim alatom.

## Uređivanje postojeće tabele

- Izaberite ćeliju alatom Tabela. Prevucite preko ćelija da biste izabrali opseg.
- Otvorite kontekstni meni ćelije da biste umetnuli red iznad ili ispod nje, kolonu pre ili posle nje ili izbrisali njen red ili kolonu. U tabeli moraju ostati bar jedan red i jedna kolona.
- Otvorite **Svojstva** iz kontekstnog menija da biste promenili ispunu, ivice, visinu reda ili širinu kolone izabrane ćelije. Promene visine reda i širine kolone utiču na ceo odgovarajući red ili kolonu.
- Izaberite liniju ivice da biste uredili celu liniju. Ponovo izaberite istu liniju da biste označili jedan segment ivice. Otvorite **Svojstva** da biste promenili boju, širinu ili stil poteza.
- Prevucite unutrašnju ivicu da biste promenili veličinu susednih redova ili kolona.

Da biste izmenili celu tabelu, izaberite element tabele i u njegovim svojstvima promenite broj redova i kolona, ivicu i ispunu. Koristite [alat Izaberi](../select/) da biste pomerali ili raspoređivali tabelu sa drugim elementima platna.

Alat Tabela pravi vizuelnu mrežu. Ne podržava formule za tabelarne proračune ni uređivanje teksta u ćelijama. Ako vam treba tekst preko tabele, zasebno dodajte [oznake](../label/).

## Podešavanja

Ova podešavanja važe za nove tabele. Izaberite postojeću tabelu da biste uredili svojstva tog elementa.

| Svojstvo        | Podrazumevano               | Opis                                                                                                                                   |
| --------------- | --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| Redovi          | 3                           | Početni broj redova.                                                                                                   |
| Kolone          | 3                           | Početni broj kolona.                                                                                                   |
| Širina          | 0                           | Fiksna širina tabele. Vrednost `0` koristi podrazumevanu širinu prema broju kolona.                    |
| Visina          | 0                           | Fiksna visina tabele. Vrednost `0` koristi podrazumevanu visinu prema broju redova.                    |
| Ivica           | Crna, puna linija, širina 1 | Boja, širina i stil poteza ivica tabele. Za isprekidane stilove dostupne su i dužine crtica i razmaka. |
| Popuna          | Providno                    | Boja i neprozirnost pozadine tabele.                                                                                   |
| Zavisno od zuma | Isključeno                  | Menja veličinu tabele pri pravljenju u zavisnosti od nivoa uvećanja.                                                   |
