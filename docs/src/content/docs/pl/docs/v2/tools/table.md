---
title: Tabela
---

Użyj narzędzia Tabela, aby dodać do płótna siatkę komórek. Dodaj narzędzie przez **Dodaj → Powierzchnia**, wybierz je, a następnie stuknij lub kliknij puste miejsce, aby utworzyć tabelę. Domyślna tabela ma trzy wiersze i trzy kolumny. Jej początkowe wymiary zależą od liczby wierszy i kolumn, chyba że we właściwościach narzędzia ustawisz stałą szerokość lub wysokość.

## Konfiguracja narzędzia

Ponownie wybierz narzędzie Tabela, aby otworzyć jego właściwości. Możesz ustawić liczbę wierszy i kolumn, szerokość i wysokość, kolor obramowania, grubość i styl linii, kolor wypełnienia oraz zależność wyglądu tabeli od powiększenia. Wybierz kolory obramowania i wypełnienia w [oknie wyboru koloru](../../colors/). Ustawienia te dotyczą tabel tworzonych tym narzędziem.

## Edycja istniejącej tabeli

- Zaznacz komórkę narzędziem Tabela. Przeciągnij po kilku komórkach, aby zaznaczyć zakres.
- Menu kontekstowe komórki pozwala wstawić wiersz powyżej lub poniżej, dodać kolumnę przed nią lub za nią albo usunąć jej wiersz lub kolumnę. Tabela musi zachować co najmniej jeden wiersz i jedną kolumnę.
- W menu kontekstowym otwórz **Właściwości**, aby zmienić wypełnienie, obramowanie, wysokość wiersza lub szerokość kolumny zaznaczonej komórki. Zmiana wysokości lub szerokości dotyczy całego odpowiedniego wiersza lub kolumny.
- Zaznacz linię obramowania, aby edytować ją w całości. Zaznacz tę samą linię ponownie, aby wybrać pojedynczy odcinek. Otwórz **Właściwości**, aby zmienić kolor, grubość lub styl linii.
- Przeciągnij wewnętrzną krawędź, aby zmienić rozmiar sąsiednich wierszy lub kolumn.

Aby zmodyfikować całą tabelę, zaznacz ją i w jej właściwościach zmień liczbę wierszy i kolumn, obramowanie oraz wypełnienie. Użyj [narzędzia zaznaczania](../select/), aby przenieść tabelę lub rozmieścić ją względem pozostałych elementów płótna.

Narzędzie Tabela tworzy wizualną siatkę. Nie obsługuje formuł arkusza kalkulacyjnego ani edycji tekstu w komórkach. Aby umieścić tekst na tabeli, dodaj osobne [etykiety](../label/).

## Konfiguracja

Te ustawienia dotyczą nowych tabel. Zaznacz istniejącą tabelę, aby zmienić jej właściwości.

| Własność                                                                                                                                                                                   | Domyślny                       | Opis                                                                                                                                                 |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------- |
| Wiersze                                                                                                                                                                                    | 3                              | Początkowa liczba wierszy.                                                                                                           |
| Kwota, którą należy zgłosić w kolumnie 060 tego wiersza: pierwotne odliczenie, art. 36 ust. 1 lit. b) CRR. | 3                              | Początkowa liczba kolumn.                                                                                                            |
| Szerokość                                                                                                                                                                                  | 0                              | Stała szerokość tabeli. Przy wartości `0` domyślna szerokość zależy od liczby kolumn.                                |
| Wysokość                                                                                                                                                                                   | 0                              | Stała wysokość tabeli. Przy wartości `0` domyślna wysokość zależy od liczby wierszy.                                 |
| Obramowanie                                                                                                                                                                                | Czarna linia ciągła, grubość 1 | Kolor, grubość i styl linii obramowania tabeli. Dla linii przerywanych możesz też ustawić długość kresek i odstępów. |
| Wypełnij                                                                                                                                                                                   | Przezroczysty                  | Kolor tła tabeli i wartość kanału alfa.                                                                                              |
| Zależny od powiększenia                                                                                                                                                                    | Wyłączony                      | Dostosowuje początkowy rozmiar tabeli do powiększenia.                                                                               |
