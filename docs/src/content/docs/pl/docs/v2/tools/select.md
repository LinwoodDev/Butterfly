---
title: Narzędzie «Wybierz»
---

Narzędziem Zaznaczanie wybierz elementy płótna, aby je przesunąć, zmienić ich rozmiar lub otworzyć [menu kontekstowe](../../context_menu). W trybie **Prostokąt** przeciągnij, aby zaznaczyć prostokątny obszar. W trybie **Lasso** obrysuj nieregularne kształty.

Otwórz właściwości zaznaczonego elementu, aby zmienić np. pozycję lub obrót. Menu kontekstowe zawiera działania związane ze schowkiem, kolejnością, warstwami, kolekcjami i eksportem. Przytrzymaj puste miejsce na płótnie, aby wkleić tam zawartość schowka.

## Konfiguracja

| Własność                |          Domyślny         | Opis                                                                                                        |
| ----------------------- | :-----------------------: | ----------------------------------------------------------------------------------------------------------- |
| Tryb                    |         Prostokąt         | Tryb zaznaczania. Dostępne opcje to Prostokąt i Lasso                                       |
| Tryb wykrywania trafień | Dotknij dowolnego miejsca | [Tryb zaznaczania kształtów](#hit-mode)                                                                     |
| Proporcjonalny rozmiar  |             —             | Rozwiń tę sekcję, aby wybrać, które części zaznaczonych elementów skalować proporcjonalnie. |

Sekcja **Proporcjonalna zmiana rozmiaru** zawiera dwie niezależne opcje:

| Opcja                 |  Domyślny | Opis                                                                                                                                                                     |
| --------------------- | :-------: | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Zachowaj proporcje    | Wyłączony | Zachowuje proporcje zaznaczonych elementów podczas zmiany rozmiaru. Gdy opcja jest wyłączona, przytrzymaj Shift, aby zachować proporcje. |
| Skaluj grubość kresek | Wyłączony | Skaluje grubość kresek proporcjonalnie do rozmiaru elementów.                                                                                            |

Kłódka na obramowaniu zaznaczenia ogranicza tylko ruch. Nie wpływa na zachowanie proporcji.

### Tryb wykrywania trafień {#hit-mode}

Określa, której części elementu trzeba dotknąć, aby go zaznaczyć.

Opcje dotykania krawędzi i dowolnego miejsca dotyczą tylko [kształtów](../shape) i [wielokątów](../polygon).

|                                   Tryb | Opis                                                                                            |
| -------------------------------------: | :---------------------------------------------------------------------------------------------- |
|                            Pełny wybór | Zaznaczenie musi w całości obejmować element.                                   |
|     Wybierz podczas dotykania krawędzi | Kształt zostanie zaznaczony, gdy zaznaczenie przetnie dowolną krawędź.          |
| Zaznacz podczas dotykania gdziekolwiek | Kształt zostanie zaznaczony, gdy dowolna jego część znajdzie się w zaznaczeniu. |
