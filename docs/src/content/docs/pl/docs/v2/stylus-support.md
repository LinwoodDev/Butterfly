---
title: Obsługa rysika
---

Na tej stronie opisano, jak obecnie działa obsługa rysika w Butterfly.

## Obsługiwane platformy

- **Android i urządzenia mobilne** – Na tych platformach rysik działa najlepiej i ma obecnie najpełniejsze wsparcie.
- **Komputery (Linux)** – Obsługę rysika ogranicza obecnie sposób przetwarzania danych wejściowych przez Flutter.
- **Wersja internetowa** – Często sprawdza się, gdy rysik działa niestabilnie w aplikacji na komputer.

## Ustawienia rysika

Opcje rysika znajdziesz w sekcji **Ustawienia → Urządzenia wejściowe → Rysik**.

Pozostałe opcje wprowadzania danych i widoku opisano w rozdziale [Ustawienia](../settings/#inputs-and-view).

- Opcja **Tylko rysik** (zmieniona w wersji 2.5) pomaga uniknąć przypadkowych śladów po dotknięciu ekranu palcami podczas rysowania rysikiem.
- **Pokaż przełącznik trybu Tylko rysik** – Po wykryciu rysika pojawi się przełącznik szybkiego włączania tego trybu. Możesz go wyłączyć w sekcji **Ustawienia → Urządzenia wejściowe → Rysik**.
- Opcja **Ignoruj nacisk** przydaje się przy niewiarygodnych odczytach nacisku. Pomaga na przykład wtedy, gdy Firefox błędnie odczytuje nacisk przy pierwszym dotknięciu.
- **Test wskaźnika** pokazuje, jakie zdarzenia wskaźnika i rysika zgłasza urządzenie.

## Skróty rysika i test wskaźnika

Butterfly obsługuje skróty rysika. Przypisanie przycisków może się różnić zależnie od urządzenia i systemu. Jeśli skróty nie działają zgodnie z oczekiwaniami, otwórz najpierw **test wskaźnika** i sprawdź wartości przycisków.

Do przycisków możesz przypisać [aktywowanie narzędzi i działania na dokumencie](../shortcuts/#tool-activators).

- **Przycisk główny** ma zwykle wartość `10` (`2`).
- **Przycisk dodatkowy** ma zwykle wartość `100` (`4`) lub `100000` (`32`).

Wartości te odpowiadają bitom przypisanym przyciskom urządzenia wskazującego.

## Znane ograniczenia frameworka Flutter

Niektóre problemy z rysikiem wynikają ze sposobu obsługi wejścia przez Flutter.

- Problem ze śledzeniem rysika S Pen na Androidzie – [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problem z rysikiem w systemie Linux – [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Jeśli problem dotyczy Twojego urządzenia, zgłoś go też w systemie śledzenia błędów Butterfly, podając platformę, model urządzenia i wersję aplikacji.
