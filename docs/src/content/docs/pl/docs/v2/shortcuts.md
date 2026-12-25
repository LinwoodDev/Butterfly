---
title: Skróty
---

Skróty przypisują określone sposoby wprowadzania danych do działań w edytorze.

## Konfiguracja skrótów {#configure}

Otwórz `Ustawienia` → `Wejścia` i wybierz metodę do skonfigurowania, np. `Mysz`, `Dotyk`, `Klawiatura` lub `Rysik`. Zobaczysz listę dostępnych wejść i przypisanych do nich działań.

Dzielą się one na [aktywatory narzędzi](#tool-activators) i [działania na dokumencie](#document-actions).

**Uwaga:** przypisanie skrótu do podwójnego lub potrójnego stuknięcia buforuje zwykłe działania danego przycisku myszy, dotyku lub rysika. Pojedyncze krótkie stuknięcie jest przetwarzane 500 ms po zwolnieniu. Ruch o ponad 18 pikseli logicznych od punktu początkowego od razu zwalnia buforowane dane, więc możesz rysować bez czekania. Ustaw oba skróty tego wejścia na `Brak`, aby wyłączyć buforowanie. Przytrzymywanie klawiszy i stuknięcia dwoma lub trzema palcami nie włączają buforowania.

## Aktywacja narzędzi {#tool-activators}

Dostosuj sterowanie, przypisując narzędzia do poszczególnych metod wprowadzania.

**Uwaga:** aktywatory narzędzi są ignorowane podczas używania niektórych narzędzi, takich jak Zaznaczanie, Etykieta i Obszar.

- `Brak`: nic się nie dzieje.
- `Aktywne narzędzie`: używa narzędzia wybranego na pasku narzędzi.
- `Dłoń`: używa dłoni jako [narzędzia tymczasowego](../tools#temporary-tools) do przesuwania widoku płótna.
- `Ustawienia wstępne`: wybierz ustawienie z pakietu wbudowanego lub użytkownika jako [narzędzie tymczasowe](../tools#temporary-tools) niezależne od paska. Etykiety skrótów pokazują nazwę narzędzia, a następnie nazwę pakietu. Ustawienia przechowują tylko ścieżkę pakietu i ustawienia wstępnego, więc jego zmiany dotyczą też przypisanego wejścia.
- `Narzędzie z paska`: używa narzędzia ze wskazanej pozycji na pasku jako [narzędzia tymczasowego](../tools#temporary-tools). Pozycje liczy się od lewej, więc `1` wybiera pierwsze narzędzie z lewej. Poniższy zrzut ekranu pokazuje sposób numerowania pozycji. Aby zmienić kolejność narzędzi, zobacz [Dostosowywanie paska narzędzi](../intro/#customizing-the-toolbar).

![pasek narzędzi numerowany](toolbar_numbered.png)

## Operacje na dokumencie {#document-actions}

- `Brak`: nic się nie dzieje.
- `Przytrzymanie`: otwiera [menu kontekstowe](../context_menu).
- `Szukaj`: wyszukuje strony i narzędzia w dokumencie.
- `Cofnij`: uruchamia narzędzie [Cofnij](../tools/undo).
- `Ponów`: uruchamia narzędzie [Ponów](../tools/redo).
- `Tło`: otwiera [okno tła](../background).
- `Zapisz`: zapisuje bieżący stan dokumentu.
- `Zmień ścieżkę`: zmienia miejsce zapisu względem folderu `Documents` w [katalogu danych](../storage/#data-directory).
- `Powiększ`: przybliża płótno w bieżącym miejscu. Zobacz [Kamera](../utilities/#camera).
- `Pomniejsz`: oddala płótno w bieżącym miejscu. Zobacz [Kamera](../utilities/#camera).
- `Obróć w lewo`: obraca płótno w lewo. Zobacz [Kamera](../utilities/#camera).
- `Obróć w prawo`: obraca płótno w prawo. Zobacz [Kamera](../utilities/#camera).
- `Pełny ekran`: przełącza [tryb pełnoekranowy](../tools/full_screen).
- `Ukryj interfejs`: ukrywa wszystko poza płótnem. Aby wyjść z tego widoku, kliknij `Wyjdź` w prawym dolnym rogu.
- `Następna strona`: przechodzi do następnej [strony](../pages).
- `Poprzednia strona`: przechodzi do poprzedniej [strony](../pages).
- `Zaznacz wszystko`: zaznacza wszystkie elementy płótna.
- `Wklej`: wkleja zawartość schowka.
- `Narzędzie 1–10`: aktywuje narzędzie ze wskazanej pozycji na pasku.

Krok obrotu i powiększenia płótna zmienisz w `Ustawienia` → `Zachowanie`.

---

## Mysz

### Ustawienia myszy

|                       Własność | Domyślny | Opis                                                                               |
| -----------------------------: | :------: | :--------------------------------------------------------------------------------- |
| Ukryj kursor podczas rysowania |   true   | Ukrywa wskaźnik myszy podczas rysowania, aby nie zasłaniał kreski. |

### Skróty myszy

**Aktywacja narzędzi**:

- `Lewy`: przytrzymanie lewego przycisku myszy. Domyślnie `Aktywne narzędzie`
- `Środkowy`: przytrzymanie kółka myszy. Domyślnie `Dłoń`
- `Prawy`: przytrzymanie prawego przycisku myszy. Domyślnie `Pozycja 2 na pasku`
- `Wstecz`: kliknięcie czwartego przycisku z boku niektórych myszy.
- `Dalej`: kliknięcie piątego przycisku z boku niektórych myszy.

**Operacje na dokumencie**:

_Domyślnie wszystkie działania myszy na dokumencie mają wartość `Brak`._

- `Podwójny lewy`: dwukrotne kliknięcie lewego przycisku myszy
- `Potrójny lewy`: trzykrotne kliknięcie lewego przycisku myszy
- `Podwójny środkowy`: dwukrotne kliknięcie kółka myszy
- `Potrójny środkowy`: trzykrotne kliknięcie kółka myszy
- `Podwójny prawy`: dwukrotne kliknięcie prawego przycisku myszy
- `Potrójny prawy`: trzykrotne kliknięcie prawego przycisku myszy
- `Podwójny wstecz`: dwukrotne kliknięcie czwartego przycisku bocznego myszy
- `Potrójny wstecz`: trzykrotne kliknięcie czwartego przycisku bocznego myszy
- `Podwójny dalej`: dwukrotne kliknięcie piątego przycisku bocznego myszy
- `Potrójny dalej`: trzykrotne kliknięcie piątego przycisku bocznego myszy

## Dotknij

### Ustawienia dotyku

|           Własność | Domyślny | Opis                                                                                                            |
| -----------------: | :------: | :-------------------------------------------------------------------------------------------------------------- |
|              Gesty |   true   | Umożliwia przesuwanie i powiększanie płótna gestami nawet przy wybranym narzędziu do rysowania. |
| Przesuń po gestach |   true   | Pozwala na przenoszenie gestów z wielu dotyków zamiast interakcji z treścią notatki.            |

### Skróty dotykowe

**Aktywacja narzędzi**:

- `Dotyk`: dotknięcie ekranu. Domyślnie `Aktywne narzędzie`

**Operacje na dokumencie**:

_Domyślnie wszystkie działania dotykowe na dokumencie mają wartość `Brak`._

- `Działanie po dwukrotnym stuknięciu`: dwa stuknięcia
- `Działanie po trzykrotnym stuknięciu`: trzy stuknięcia
- `Stuknięcie dwoma palcami`: jednoczesne dotknięcie dwoma palcami
- `Stuknięcie trzema palcami`: jednoczesne dotknięcie trzema palcami

## Klawiatura {#keyboard}

W **Ustawienia → Wejścia → Klawiatura** użyj **Skrótów przytrzymania** dla aktywatorów narzędzi, **Ogólne** i **Projekt** dla działań na dokumencie oraz **Etykieta** dla [formatowania etykiet](#editing-a-label).

Wybierz działanie i naciśnij nową kombinację klawiszy. Jeśli korzysta z niej inne działanie, najpierw zmień jego skrót. Przyciskiem resetowania przywróć ustawienie domyślne.
Jeśli po aktualizacji nowy skrót domyślny koliduje z zapisanym skrótem własnym, skrót własny nadal działa. Ustawienia klawiatury pokazują oba kolidujące działania.

### Skróty przy przytrzymaniu klawisza

_Brak domyślnej konfiguracji. Do **aktywatorów narzędzi** możesz przypisać dowolne klawisze._

### Ogólny

- `Ctrl` + `N`: Nowy plik
- `Ctrl` + `Shift` + `N`: Nowy plik z szablonu
- `Ctrl` + `Shift` + `S`: Eksportuj
- `Ctrl` + `Shift` + `E`: Eksportuj jako tekst
- `Ctrl` + `Alt` + `Shift` + `E`: Eksportuj jako obraz
- `Ctrl` + `Shift` + `P`: Eksportuj jako PDF
- `Ctrl` + `Alt` + `E`: Eksportuj jako SVG
- `Ctrl` + `Alt` + `P`: Otwórz pakiety
- `Ctrl` + `Alt` + `S`: Otwórz ustawienia
- `Escape`: anuluj

### Projekt

- `Ctrl` + `K`: otwórz wyszukiwanie
- `Ctrl` + `Z`: Cofnij
- `Ctrl` + `Y`: Ponów
- `Ctrl` + `Shift` + `B`: otwórz okno tła
- `Ctrl` + `S`: Zapisz
- `Alt` + `S`: Zmień ścieżkę
- `Ctrl` + `+`: Powiększ
- `Ctrl` + `-`: Pomniejsz
- `Ctrl` + `Shift` + `Left`: Obróć w lewo
- `Ctrl` + `Shift` + `Right`: Obróć w prawo
- Przytrzymaj `Shift` + `Spacja` i przeciągnij myszą lub rysikiem, aby obrócić widok wokół środka płótna (Ustawienia → Wejścia → Klawiatura → Projekt).
- `F11`: Pełny ekran
- `F12`: Ukryj interfejs użytkownika
- `Arrow Right`: Następny slajd
- `Arrow Left`: Poprzedni slajd
- `Page Down`: Następna strona
- `Page Up`: Poprzednia strona
- `Ctrl` + `Space`: Wstrzymaj prezentację
- `Ctrl` + `A`: Zaznacz wszystkie
- `Ctrl` + `V`: Wklej
- `Ctrl` + (`1` - `0`): Przełącz na narzędzie

### Edycja etykiety

Te skróty działają podczas edycji etykiety. W macOS i iOS w domyślnych skrótach etykiet możesz użyć `Command` zamiast `Ctrl`.

| Skrót                       | Tekst sformatowany | Markdown      |
| --------------------------- | ------------------ | ------------- |
| `Ctrl` + `B`                | Pogrubienie        | Pogrubienie   |
| `Ctrl` + `I`                | Kursywa            | Kursywa       |
| `Ctrl` + `U`                | Podkreślenie       | —             |
| `Ctrl` + `Shift` + `X`      | Przekreślenie      | Przekreślenie |
| `Ctrl` + odwrócony apostrof | —                  | Kod w tekście |
| `Ctrl` + `L`                | Wyrównaj do lewej  | —             |
| `Ctrl` + `E`                | Środkowy           | —             |
| `Ctrl` + `R`                | Wyrównaj do prawej | —             |
| `Ctrl` + `J`                | Wyrównaj           | —             |

Zaznacz tekst do sformatowania lub użyj skrótu przed pisaniem. W Markdown skrót otacza zaznaczenie znacznikami lub umieszcza kursor między nimi.

## Rysik

### Ustawienia rysika

|                        Własność |                     Wartości                    | Opis                                                                                                                    |
| ------------------------------: | :---------------------------------------------: | :---------------------------------------------------------------------------------------------------------------------- |
|                     Tylko rysik | Automatyczne, Zawsze włączony, Zawsze wyłączone | Gdy rysowanie jest możliwe tylko rysikiem, zapobiega przypadkowym śladom dłoni lub myszy.               |
| Pokaż przełącznik „Tylko rysik” |                   true, false                   | Pokazuje szybki przełącznik stylu tylko w edytorze po wykryciu stylu Butterfly.                         |
|                  Ignoruj nacisk |             Nigdy, Pierwszy, Zawsze             | Określa wpływ nacisku rysika na kreskę i pozwala obejść niedokładne pomiary nacisku niektórych rysików. |

### Skróty rysika

Domyślnie rysik korzysta z następujących **aktywatorów narzędzi**:

- `Rysik`: zwykłe użycie rysika. Domyślnie `Aktywne narzędzie`
- `Odwrócony rysik`: użycie odwróconego rysika. Domyślnie wbudowana gumka ścieżek. Zapisane przypisania pozostają bez zmian.
- `Pierwszy`: przytrzymanie głównego przycisku, jeśli jest obsługiwany. Domyślnie `Pozycja 3 na pasku` (często gumka ścieżek)
- `Drugi`: przytrzymanie dodatkowego przycisku, jeśli jest obsługiwany. Domyślnie `Pozycja 2 na pasku`

_Domyślnie wszystkie **działania na dokumencie** wykonywane rysikiem mają wartość `Brak`._

- `Dwukrotnie – rysikiem`: dwukrotne stuknięcie rysikiem
- `Trzykrotnie – rysikiem`: trzykrotne stuknięcie rysikiem
- `Dwukrotnie – odwróconym rysikiem`: dwukrotne stuknięcie odwróconym rysikiem
- `Trzykrotnie – odwróconym rysikiem`: trzykrotne stuknięcie odwróconym rysikiem
- `Dwukrotnie – pierwszy przycisk`: dwukrotne stuknięcie rysikiem przy wciśniętym głównym przycisku
- `Trzykrotnie – pierwszy przycisk`: trzykrotne stuknięcie rysikiem przy wciśniętym głównym przycisku
- `Dwukrotnie – drugi przycisk`: dwukrotne stuknięcie rysikiem przy wciśniętym dodatkowym przycisku
- `Trzykrotnie – drugi przycisk`: trzykrotne stuknięcie rysikiem przy wciśniętym dodatkowym przycisku
