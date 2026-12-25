---
title: Zonă
---

Cu instrumentul Zonă puteți crea, modifica și șterge zone.

Pentru o prezentare generală, consultați [Zone](../../areas).

## Acțiuni

| Șoricel                            | Atingere                        | Acțiune                             |
| :--------------------------------- | :------------------------------ | :---------------------------------- |
| Trage dintr-un spațiu liber        | Trage dintr-un spațiu liber     | Creează o nouă zonă                 |
| Trage în interiorul zonei          | Trage în interiorul zonei       | Mută zona împreună cu conținutul ei |
| Clic pe zonă                       | Atinge zona                     | Afișează mânerele de redimensionare |
| Trage de un mâner                  | Trage de un mâner               | Redimensionează zona                |
| Trage cu butonul din mijloc apăsat | Două degete                     | Deplasează pânza                    |
| **Ctrl** + tragere                 | Apasă lung, apoi trage          | Creează o zonă în interiorul alteia |
| Clic dreapta                       | Apasă lung, apoi ridică degetul | Editează zona                       |

## Setări {#configuration}

|      Proprietate |    Implicit   | Descriere                                                                                                                                                                                                                                                                                                                                                                                             |
| ---------------: | :-----------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|        Cere nume |     false     | Stabilește dacă trebuie să introduceți un nume înainte de creare.                                                                                                                                                                                                                                                                                                                     |
|          Culoare | Nu este setat | Culoare opțională pentru afișarea zonei.                                                                                                                                                                                                                                                                                                                                              |
|        Presetări |    niciunul   | Presetări de dimensiune și raport de aspect în comenzile de dimensionare a zonei.                                                                                                                                                                                                                                                                                                     |
|           Lățime |      `0`      | Lățimea fixă a zonelor noi. Dacă valoarea este `0`, această setare este ignorată.                                                                                                                                                                                                                                                                                     |
|         Înălțime |      `0`      | Înălțimea fixă a zonelor noi. Dacă valoarea este `0`, această setare este ignorată.                                                                                                                                                                                                                                                                                   |
| Raport de aspect |      `0`      | Raportul de aspect fix al zonelor noi. Alegeți o presetare din opțiunile afișate sau introduceți o valoare proprie în câmp. Raportul de aspect este lățimea împărțită la înălțime. Valorile sub `1` dau un format portret, iar cele peste `1` un format peisaj. Dacă valoarea este `0`, această setare este ignorată. |

Există trei presetări ale raportului de aspect:

- Patrat (1:1)
- Pagină portret (1/sqrt(2)) – raportul de aspect implicit al unei pagini A4 în orientare portret.
- Pagină peisaj (sqrt(2)) – raportul de aspect implicit al unei pagini A4 în orientare peisaj.
