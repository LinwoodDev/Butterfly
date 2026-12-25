---
title: Ustawienia
---

Otwórz **Ustawienia** za pomocą koła zębatego na ekranie głównym lub z menu Butterfly w dokumencie. W polu wyszukiwania wpisz nazwę ustawienia. Na wielu stronach ustawień możesz też przywrócić wartości domyślne danej sekcji.

## Ogólne i personalizacja

Sekcja **Ogólne** zawiera numer bieżącej wersji i linki do informacji o wydaniu, pomocy, kodu źródłowego i informacji o projekcie. W sekcji **Personalizacja** ustawisz motyw, wygląd, język, gęstość interfejsu, wysoki kontrast i, jeśli jest dostępny, systemowy pasek tytułu.

Użyj opcji **Kopiuj informacje systemowe**, aby skopiować wersję Butterfly, dostępne dane urządzenia i systemu operacyjnego oraz zgłaszaną ilość pamięci RAM. Opcja **Zgłoś błąd** pozwala przejrzeć te dane i zdecydować, czy dołączyć je do formularza GitHub. Pole **Relevant log output** zawiera dane systemu, bieżący błąd i ślad stosu, o ile są dostępne, oraz do trzech ostrzeżeń lub błędów z ostatnich pięciu minut. Długie wpisy są skracane. Usuń prywatne dane z podglądu przed otwarciem GitHub. Link przekazuje uwzględnione dane do Linwood i GitHub.

## Zachowania

Wybierz zapis automatyczny, zapis z opóźnieniem, stałe wyświetlanie przycisku Zapisz lub zapis ręczny. Jeśli wybierzesz automatyczny zapis z opóźnieniem, ustaw tutaj również czas oczekiwania. Możesz też wybrać, co ma się otwierać przy uruchomieniu i czy aplikacja ma startować na pełnym ekranie.

Na stronie **Stany dokumentów** w sekcji Zachowania określisz, które ustawienia edytora Butterfly zachowuje między sesjami. Może zapamiętywać bieżącą stronę, położenie kamery, blokady, wybrane narzędzie oraz stan nawigatora, warstw i obszarów. Preferencje widoku i edycji są niezależne od treści dokumentu.

**Automatyczne kadrowanie miniatur** określa, którą część ostatnio aktywnej strony obejmie opcja **Aktualizuj miniaturkę po zamknięciu**. Domyślna opcja **Cała zawartość strony** dopasowuje do miniatury całą widoczną treść. Wybierz **Ostatni widok**, aby zachować kadr widoczny na ekranie w chwili zamykania. Nowe dokumenty mają włączoną automatyczną aktualizację. Ręczne utworzenie miniatury wyłącza ją dla tego dokumentu.

**Opcje współpracy** określają domyślne zachowanie paska narzędzi, strony, obszaru, kursorów i podglądu na żywo w nowych [sesjach współpracy](../collaboration/#collaboration-options).

Pozostałe ustawienia zachowania dotyczą nawigacji po płótnie, renderowania i rozmieszczania importowanej zawartości. Na przykład opcja **Rozdziel na strony** dotyczy importu wielostronicowego, a **Skala obrazu** zmienia rozmiar importowanych obrazów.

### Rozmiar pamięci podręcznej obrazu

W sekcji **Ustawienia → Zachowania → Rozmiar pamięci podręcznej obrazów** określisz limit pamięci na obrazy **dla każdego otwartego dokumentu**. Większa pamięć podręczna może poprawić płynność przewijania notatek z wieloma obrazami.

Domyślna opcja **Automatyczne** dobiera limit na podstawie pamięci RAM zgłaszanej przez urządzenie. Wartość ta może być nieco mniejsza od pojemności podanej przez producenta.

| Typowa pamięć RAM urządzenia | Zgłoszona pamięć RAM    | Automatyczny limit na dokument |
| ---------------------------- | ----------------------- | -----------------------------: |
| 4 GB lub mniej               | Poniżej 5 GiB           |                        128 MiB |
| 6 GB                         | Od 5 do poniżej 7 GiB   |                        192 MiB |
| 8 GB                         | Od 7 do poniżej 10 GiB  |                        256 MiB |
| 12 GB                        | Od 10 do poniżej 14 GiB |                        384 MiB |
| 16 GB lub więcej             | 14 GiB lub więcej       |                        512 MiB |

Jeśli Butterfly nie wykryje ilości pamięci RAM urządzenia, użyje limitu 128 MiB.

Aby ustawić własny limit, przesuń suwak lub wpisz dokładną wartość w MiB. Opcja **Rozszerzony zakres** umożliwia przesunięcie suwaka do wyższych wartości bez zmiany bieżącego ustawienia przy jej włączaniu. Wybierz **Automatyczne**, aby przywrócić zalecany limit, a następnie **Zapisz**.

## Urządzenia wejściowe i widok {#inputs-and-view}

Sekcja **Urządzenia wejściowe** ma osobne strony dla myszy, dotyku, klawiatury i rysika. Przypisz sposoby aktywacji narzędzi i działania na dokumencie, dostosuj czułość i sprawdź zdarzenia wejściowe w teście wskaźnika. Szczegóły znajdziesz w rozdziałach [Skróty](../shortcuts/) i [Obsługa rysika](../stylus-support/).

W sekcji **Widok** zmienisz elementy sterujące powiększeniem, panel właściwości, pozycję i rozmiar paska narzędzi, pasek nawigacji i podglądy w nawigatorze. W części Strona główna możesz ustawić widoczność miniatur i rozszerzeń plików. Ustawienia te dotyczą interfejsu we wszystkich dokumentach. [Karta Kamera w narzędziach pomocniczych](../utilities/#camera) zmienia widok bieżącego dokumentu.

Dla opcji **Sterowanie kamerą** możesz wybrać **Tymczasowe na urządzeniu mobilnym** (domyślnie), **Ukryte**, **Tymczasowe** lub **Zawsze**. Tymczasowe elementy sterujące pojawiają się przy zmianie powiększenia lub obracaniu i znikają po pięciu sekundach bezczynności. Pozostają widoczne, gdy z nich korzystasz lub zmieniasz wartość. Opcja Tymczasowe na urządzeniu mobilnym pozostawia elementy sterujące stale widoczne na większych ekranach. W sekcji Widok możesz osobno wybrać położenie, układ i sposób wyświetlania obrotu.

## Dane i połączenia {#data-and-connections}

Sekcja **Dane** zawiera opcje kopii zapasowych i katalogu danych, zarządzanie szablonami i paczkami, eksport plików oraz import, eksport i resetowanie ustawień. Zanim zmienisz katalog danych, sprawdź w rozdziale [Przechowywanie danych](../storage/#data-directory), gdzie Butterfly zapisuje dokumenty i zasoby wielokrotnego użytku.

Sekcja **Połączenia** pozwala zarządzać pamięcią zewnętrzną na obsługiwanych platformach natywnych. Dodaj połączenie, ustaw połączenie domyślne lub otwórz istniejące, aby nim zarządzać. W rozdziale [Pamięć zdalna](../storage/#remote) opisano konfigurację WebDAV i działanie synchronizacji w trybie offline. Połączenia są niedostępne w aplikacji internetowej.

## Eksperymenty i dzienniki

Sekcja **Eksperymenty** zawiera opcjonalne funkcje, które mogą się zmienić, w tym [współpracę](../collaboration/). **Dzienniki** dostarczają informacji diagnostycznych potrzebnych do analizy problemów lub zgłaszania błędów.
