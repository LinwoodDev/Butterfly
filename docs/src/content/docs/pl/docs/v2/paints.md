---
title: Obrysy i wypełnienia
---

Ustawienia malowania określają wygląd obrysu lub wypełnienia. Narzędzia [Długopis](../tools/pen/), [Kształt](../tools/shape/) i [Wielokąt](../tools/polygon/) umożliwiają zmianę wyglądu obrysu i, w stosownych przypadkach, wypełnienia. We właściwościach narzędzia wybierz w ustawieniach malowania opcję Jednolity kolor, Gradient, Obraz lub SVG.

## Jednolity kolor {#solid-color}

Zastosuj jeden kolor na całej długości obrysu lub powierzchni wypełnienia. Wybierz go za pomocą [okna wyboru koloru](../colors/). Narzędzia pozwalające zamknąć obszar mają początkowo jednolite przezroczyste wypełnienie.

| Własność | Domyślny                                        | Opis                                                                                                                     |
| -------- | ----------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| Kolor    | Czarny dla obrysów, przezroczysty dla wypełnień | Kolor malowanego obszaru.                                                                                |
| Alfa     | 255 dla obrysów, 0 dla wypełnień                | Krycie od pełnej przezroczystości (`0`) do pełnego krycia (`255`). |
| Rozmycie | 0                                               | Zmiękcza krawędź malowanego obszaru.                                                                     |

## Gradient

Tworzy liniowe lub promieniowe przejścia między punktami kolorów. Po zmianie stylu na gradient pierwszy punkt przejmuje bieżący kolor i wartość alfa. Główny suwak **Alfa** zmienia wartość alfa wszystkich punktów. Możesz też edytować je pojedynczo.

| Własność           | Domyślny                                                                                   | Opis                                                                                                                                 |
| ------------------ | ------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------ |
| Przystanki kolorów | Czarny w pozycji `0`, biały w pozycji `1`                                                  | Każdy punkt ma określone położenie, kolor i wartość alfa. Położenie określa, gdzie pojawi się kolor. |
| Alfa               | 255 dla nowego nieprzezroczystego obrysu, 0 po przekształceniu przezroczystego wypełnienia | Zmienia krycie wszystkich punktów w zakresie od `0` do `255`.                                                        |
| Rozmycie           | `0`                                                                                        | Zmiękcza pomalowaną krawędź.                                                                                         |

### Gradient liniowy

Punkt początkowy i końcowy wyznaczają oś gradientu. Współrzędne są względne wobec malowanego elementu. `(0, 0)` oznacza jego lewy górny róg, a `(1, 1)` prawy dolny.

| Własność   | Domyślny | Opis                                    |
| ---------- | -------- | --------------------------------------- |
| Rozpocznij | `(0, 0)` | Początek osi gradientu. |
| Koniec     | `(1, 0)` | Koniec osi gradientu.   |

### Gradient promieniowy

Gradient promieniowy rozchodzi się od punktu wewnętrznego do zewnętrznego okręgu. Położenia są określane względem malowanego elementu, a promienie względem połowy przekątnej jego ramki ograniczającej.

| Własność        | Domyślny                     | Opis                                                                                   |
| --------------- | ---------------------------- | -------------------------------------------------------------------------------------- |
| Środkowy        | `(0.5, 0.5)`                 | Środek zewnętrznego okręgu względem granic elementu.                   |
| Radius          | `0.5`                        | Promień zewnętrznego okręgu.                                           |
| Punkt główny    | Wyłączone, początek w środku | Włącz tę opcję, aby przesunąć wewnętrzny punkt początkowy poza środek. |
| Promień ogniska | `0`                          | Promień wewnętrznego okręgu przy włączonym punkcie ogniskowym.         |

## Obrazy i SVG jako źródło wzoru

Jako źródła wzoru użyj zaimportowanego obrazu rastrowego lub SVG. Wybierz **Obraz** lub **SVG**, a następnie **Importuj** w ustawieniach malowania, aby wskazać plik. Źródło jest zapisywane razem z dokumentem.

| Własność | Domyślny | Opis                                                                                                           |
| -------- | -------- | -------------------------------------------------------------------------------------------------------------- |
| Źródło   | Brak     | Obraz lub SVG do zastosowania w malowanym obszarze.                                            |
| Odcień   | Biały    | Filtr koloru. Biel przy maksymalnej wartości alfa zachowuje oryginalne kolory. |
| Alfa     | 255      | Krycie zabarwionego obrazu źródłowego od `0` do `255`.                                         |
| Skala    | `0.25`   | Rozmiar wzoru źródłowego w malowanym obszarze.                                                 |
| Rozmycie | `0`      | Zmiękcza pomalowaną krawędź.                                                                   |

Umieszczanie obrazu lub SVG na płótnie jako osobnego elementu opisano w rozdziale [Importowanie](../importing/). Aby pokryć prostokątny obszar liniami lub kropkami, użyj [narzędzia Tekstura](../tools/texture/). Wzory obejmujące całą stronę ustawisz w sekcji [Tło](../background/).
