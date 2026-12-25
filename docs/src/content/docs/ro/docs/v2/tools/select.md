---
title: Selectare
---

Folosește unealta Selectare pentru a alege unul sau mai multe elemente de pe pânză, apoi mută-le, redimensionează-le sau deschide [meniul lor contextual](../../context_menu). Alege modul **Dreptunghi** pentru a trasa o selecție dreptunghiulară sau modul **Lasou** pentru a desena în jurul elementelor cu contur neregulat.

După ce selectezi un element, deschide-i proprietățile pentru a edita valori precum poziția și rotația. Meniul contextual oferă acțiuni pentru clipboard, aranjare, straturi, colecții și export. Dacă ții apăsat pe o porțiune goală a pânzei, poți lipi acolo conținutul din clipboard.

## Configurare

| Proprietate                  |     Implicit     | Descriere                                                                                                                   |
| ---------------------------- | :--------------: | --------------------------------------------------------------------------------------------------------------------------- |
| Mod                          |    Dreptunghi    | Modul de selecție. Poți alege Dreptunghi sau Lasou                                                          |
| Mod de detectare a atingerii | Atingeți oriunde | [Modul de selectare a formelor prin atingere](#hit-mode)                                                                    |
| Redimensionare proporțională |         —        | Extinde această secțiune pentru a alege ce părți ale elementelor selectate se redimensionează proporțional. |

Secțiunea **Redimensionare proporțională** conține două opțiuni independente:

| Opţiune                               |  Implicit  | Descriere                                                                                                                                                                            |
| ------------------------------------- | :--------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Păstrați raportul de aspect           | Dezactivat | Păstrează proporțiile elementelor selectate la redimensionare. Când opțiunea este dezactivată, ține apăsată tasta Shift pentru a păstra proporțiile. |
| Redimensionează grosimea contururilor | Dezactivat | Ajustează proporțional grosimea trăsăturilor elementelor la redimensionare.                                                                                          |

Butonul de blocare de pe conturul selecției limitează doar deplasarea. Nu influențează păstrarea raportului de aspect.

### Mod de detectare a atingerii {#hit-mode}

Stabilește ce parte a unui element trebuie atinsă pentru a-l selecta.

Opțiunile Atinge marginile și Atinge oriunde se aplică doar [formelor](../shape)
și [poligoanelor](../polygon).

|                                    Mod | Descriere                                                                                             |
| -------------------------------------: | :---------------------------------------------------------------------------------------------------- |
|                      Selecţie completă | Zona selectată trebuie să cuprindă complet elementul.                                 |
|     Selectează la atingerea marginilor | Forma este selectată când zona de selecție intersectează oricare dintre marginile ei. |
| Selectează la atingerea oricărei părți | Forma este selectată dacă orice parte a ei se află în zona de selecție.               |
