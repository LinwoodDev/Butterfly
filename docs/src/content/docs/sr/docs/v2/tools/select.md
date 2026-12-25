---
title: Alat «Izaberi»
---

Alatom Izaberi označite jedan ili više elemenata na platnu, a zatim ih pomerite, promenite im veličinu ili otvorite njihov [kontekstni meni](../../context_menu). Izaberite režim **Pravougaonik** da biste prevlačenjem označili pravougaonu oblast ili **Laso** da biste opcrtali sadržaj nepravilnog oblika.

Kada izaberete element, otvorite njegova svojstva da biste izmenili vrednosti kao što su položaj i rotacija. Kontekstni meni nudi radnje za ostavu, raspoređivanje, slojeve, kolekcije i izvoz. Dugim pritiskom na prazan deo platna možete tamo nalepiti sadržaj ostave.

## Podešavanja

| Svojstvo                        |  Podrazumevano | Opis                                                                                                                          |
| ------------------------------- | :------------: | ----------------------------------------------------------------------------------------------------------------------------- |
| Režim                           |  Pravougaonik  | Režim izbora. Dostupni su Pravougaonik i Laso                                                                 |
| Režim prepoznavanja dodira      | Dodir bilo gde | [Režim dodira oblika](#hit-mode)                                                                                              |
| Proporcionalna promena veličine |        —       | Proširite ovaj odeljak da biste odabrali kojim delovima izabranih elemenata treba srazmerno menjati veličinu. |

Odeljak **Srazmerna promena veličine** sadrži dve nezavisne opcije:

| Opcija                       | Podrazumevano | Opis                                                                                                                                                         |
| ---------------------------- | :-----------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Zadrži odnos širine i visine |   Isključeno  | Zadržava proporcije izabranih elemenata pri promeni veličine. Kada je isključeno, držite Shift da biste zadržali proporcije. |
| Prilagodi debljinu poteza    |   Isključeno  | Pri promeni veličine srazmerno menja širinu poteza elemenata.                                                                                |

Brava na okviru izbora ograničava samo pomeranje. Ne utiče na održavanje odnosa stranica.

### Režim prepoznavanja dodira {#hit-mode}

Određuje koji deo elementa treba dodirnuti da bi bio izabran.

Opcije Dodir ivica i Dodir bilo gde važe samo za [oblike](../shape)
i [mnogouglove](../polygon).

|                            Režim | Opis                                                                                        |
| -------------------------------: | :------------------------------------------------------------------------------------------ |
|                Potpuna selekcija | Izabrana oblast mora u potpunosti obuhvatiti element.                       |
|         Izaberi pri dodiru ivice | Oblik će biti izabran kada oblast izbora preseče bilo koju njegovu ivicu.   |
| Izaberi pri dodiru bilo kog dela | Oblik će biti izabran kada bilo koji njegov deo bude unutar oblasti izbora. |
