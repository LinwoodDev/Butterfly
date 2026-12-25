---
title: Narzędzie «Obszar»
---

Narzędzie Obszar pozwala tworzyć, edytować i usuwać obszary.

Opis działania obszarów znajdziesz w sekcji [Obszary](../../areas).

## Akcje

| Mysz                                                 | Dotknij                             | Akcja                                 |
| :--------------------------------------------------- | :---------------------------------- | :------------------------------------ |
| Przeciągnij od pustego miejsca                       | Przeciągnij od pustego miejsca      | Utwórz nowy obszar                    |
| Zacznij przeciągać wewnątrz obszaru                  | Zacznij przeciągać wewnątrz obszaru | Przesuń obszar wraz z zawartością     |
| Kliknij obszar                                       | Dotknij obszaru                     | Pokaż uchwyty zmiany rozmiaru         |
| Przeciągnij uchwyt                                   | Przeciągnij uchwyt                  | Zmień rozmiar obszaru                 |
| Przeciągnij z wciśniętym środkowym przyciskiem myszy | Dwa palce                           | Przesuń płótno                        |
| Przytrzymaj **Ctrl** i przeciągnij                   | Przytrzymaj palec i przeciągnij     | Utwórz obszar wewnątrz innego obszaru |
| Prawy przycisk myszy                                 | Przytrzymaj palec i unieś go        | Edytuj obszar                         |

## Ustawienia {#configuration}

|               Własność |    Domyślny   | Opis                                                                                                                                                                                                                                                                                                                                                                                      |
| ---------------------: | :-----------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|        Zapytaj o nazwę |     false     | Czy przed utworzeniem pojawi się pytanie o nazwę.                                                                                                                                                                                                                                                                                                                         |
|                  Kolor | Nie ustawiono | Opcjonalny kolor wyświetlania obszaru.                                                                                                                                                                                                                                                                                                                                    |
|             Ustawienia |      brak     | Gotowe wymiary i proporcje w ustawieniach rozmiaru obszaru.                                                                                                                                                                                                                                                                                                               |
|              Szerokość |      `0`      | Stała szerokość nowych obszarów. Wartość `0` wyłącza to ustawienie.                                                                                                                                                                                                                                                                                       |
|               Wysokość |      `0`      | Stała wysokość nowych obszarów. Wartość `0` wyłącza to ustawienie.                                                                                                                                                                                                                                                                                        |
| Współczynnik proporcji |      `0`      | Stałe proporcje nowych obszarów. Wybierz gotowe ustawienie w przełączniku segmentowym lub wpisz własną wartość w polu. Proporcje to szerokość podzielona przez wysokość. Przy wartości poniżej `1` obszar jest wyższy niż szerszy, a powyżej `1` – szerszy niż wyższy. Wartość `0` wyłącza to ustawienie. |

Istnieją trzy presety proporcji proporcji:

- Kwadrat (1:1)
- Strona pionowa (1/sqrt(2)) – domyślne proporcje pionowej strony A4.
- Strona pozioma (sqrt(2)) – domyślne proporcje poziomej strony A4.
