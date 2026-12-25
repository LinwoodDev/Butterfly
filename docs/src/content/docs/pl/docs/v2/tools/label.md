---
title: Narzędzie «Etykieta»
---

Dodaj tekst, Markdown lub wzory matematyczne do nieskończonego płótna.

## Tryby

Narzędzie etykiet ma kilka trybów:

|     Tryb | Opis                                                      |
| -------: | :-------------------------------------------------------- |
|    Tekst | Dodaje etykiety ze sformatowanym tekstem. |
| Markdown | Dodaje sformatowane etykiety Markdown.    |

## Skróty

Użyj `Ctrl+B`, aby pogrubić, `Ctrl+I`, aby pochylić, i `Ctrl+Shift+X`, aby przekreślić tekst.
W trybie Tekst użyj `Ctrl+U`, aby podkreślić tekst. Wyrównanie, Markdown i zmianę przypisań opisano w sekcji [Skróty etykiet](../../shortcuts/#editing-a-label).

## Matematyka

Narzędzie etykiet tekstowych pozwala wpisywać wzory matematyczne zamiast je rysować.

Narzędzie etykiet tekstowych obsługuje **LaTeX** do zapisu wzorów matematycznych.

## Czym jest LaTeX?

LaTeX to język znaczników o wielu możliwościach. Pozwala **zapisywać** wzory matematyczne w Butterfly.

### Po co wpisywać równania, skoro mogę je narysować?

Wybór należy do Ciebie, ale czasem sformatowany wzór jest czytelniejszy od odręcznego zapisu.

## Jak zastosować LaTeX?

Zaznacz wpisany tekst i naciśnij symbol matematyczny na pasku narzędzi, aby zastosować LaTeX.

Wymaga to poprawnej składni LaTeX.

## Składnia LaTeX

Najpierw poznaj składnię LaTeX.

Każde polecenie LaTeX zaczyna się od ukośnika odwrotnego (`\`), który oznacza polecenie.

Na przykład polecenie `\int_{7}^{6}` wyświetla symbol całki:

$$
\int_{7}^{6}
$$

### Przydatne polecenia

| Polecenie                                  | Opis                                                                                                | Przykład                                                            | Przykładowe polecenie                     |
| ------------------------------------------ | --------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                           | Pierwiastek kwadratowy lub n-tego stopnia                                                           | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                         | Ułamek z licznikiem i mianownikiem                                                                  | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                         | Umieszcza `a` nad `b`                                                                               | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` i `\right<delimiter>` | Skalowane ograniczniki. Każdemu `\left` musi odpowiadać `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                    | Symbol sumy z granicami                                                                             | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                    | Kreska pionowa oznaczająca podzielność lub warunek                                                  | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                   | Symbol iloczynu z granicami                                                                         | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                            | Całka z granicami                                                                                   | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` i `\rangle`                    | Nawiasy kątowe dla iloczynów skalarnych lub krotek                                                  | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` i `\notin`                         | Przynależność lub brak przynależności do zbioru                                                     | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` i `\exists`                    | Kwantyfikatory ogólne lub egzystencjalne                                                            | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                     | Strzałka w prawo dla funkcji lub granic                                                             | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Konfiguracja

|                Własność | Domyślny | Opis                                                                               |
| ----------------------: | :------: | :--------------------------------------------------------------------------------- |
|                    Tryb |   Tekst  | Tryb etykiety. Dostępne tryby to Tekst i Markdown. |
|           Pierwszy plan |  Czarny  | Kolor tekstu.                                                      |
|                    Alfa |    255   | Krycie koloru pierwszego planu.                                    |
|                   Skala |     2    | Skala etykiety.                                                    |
| Zależny od powiększenia |   false  | Dostosowuje rozmiar etykiety do powiększenia.                      |
|           Arkusz stylów |   Brak   | Arkusz stylów używany przez etykietę.                              |
