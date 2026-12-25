---
title: Pamięć
sidebar_position: 2
---

Notatki w Butterfly można zapisywać na kilka sposobów.
Wybierz pamięć urządzenia lub chmurę (WebDAV).

## Katalog danych {#data-directory}

W katalogu danych znajdują się dokumenty, szablony i pakiety.
Na komputerze znajdziesz go w `
/Documents/Linwood/Butterfly`.
Na urządzeniu mobilnym znajduje się w `getExternalFilesDir(null)/Linwood/Butterfly`.
Zmienisz to też w [Ustawienia → Dane](../settings/#data-and-connections).

W tym katalogu znajdziesz folder `Documents`, `Templates` i `Packs`.

Zmiana **Ustawienia → Dane → Katalog danych** przenosi istniejące dane aplikacji do nowego katalogu. Aby przeglądać inne foldery bez zmiany tego katalogu, dodaj połączenia lokalne.

## Połączenia lokalne {#local}

W aplikacji natywnej otwórz **Ustawienia → Połączenia → Dodaj połączenie → Lokalne**.
Wybierz nazwę i katalog bazowy, a następnie kliknij **Utwórz**. Dodaj połączenie dla każdej lokalizacji, którą chcesz przeglądać. Użyj **Źródeł** w widoku plików, aby przełączać się między domyślnym magazynem a połączeniami. W ustawieniach możesz też wybrać domyślne połączenie.

Połączenie z katalogiem bazowym `/mnt/data/notes` domyślnie zapisuje notatki w `/mnt/data/notes/Documents`, szablony w `/mnt/data/notes/Templates`, a pakiety w `/mnt/data/notes/Packs`. Otwórz **Zaawansowane**, aby zmienić te katalogi:

| Katalog dokumentów                                          | Miejsce zapisu notatek                  |
| ----------------------------------------------------------- | --------------------------------------- |
| Puste                                                       | Dokumenty wyłączone dla tego połączenia |
| `Documents` (Domyślnie)                  | `/mnt/data/notes/Documents`             |
| `myfolder`                                                  | `/mnt/data/notes/myfolder`              |
| `.`                                                         | Bezpośrednio w `/mnt/data/notes`        |
| `/mnt/other/notes` (ścieżka bezwzględna) | `/mnt/other/notes`                      |

Te same reguły dotyczą pól katalogów szablonów i pakietów. Puste pole wyłącza ten rodzaj katalogu dla połączenia bez tworzenia zastępczego folderu. Użyj `.`, aby zapisywać pliki bezpośrednio w folderze bazowym.
Jeśli pole katalogu bazowego jest puste, każdy włączony katalog musi mieć ścieżkę bezwzględną.
Wybranie katalogu daje do niego dostęp bez importowania ani przenoszenia plików. Istniejące połączenia zachowują skonfigurowaną strukturę katalogów.

Ścieżki **w widoku plików** są względne wobec katalogu Dokumenty wybranego źródła. Na przykład `/myfolder/note.bfly` w połączeniu, którego katalog Dokumenty to `/mnt/data/notes`, oznacza `/mnt/data/notes/myfolder/note.bfly` na dysku.
Nie podawaj pełnej ścieżki urządzenia w widoku plików ani w katalogu notatek szablonu.
Ścieżki urządzenia wpisz w ustawieniach katalogów połączenia.

### Otwieranie i usuwanie połączeń

Gdy otworzysz notatkę przez połączenie, po ścieżce pojawi się `@connection_name` wskazujące źródło. Notatka `.bfly` lub `.tbfly` otwarta w menedżerze plików urządzenia używa ścieżki urządzenia i zapisuje się w tym samym pliku. Nazwa połączenia nie jest potrzebna. Po imporcie innych formatów podczas zapisu powstaje nowa notatka Butterfly.

Usunięcie połączenia usuwa z Butterfly tylko jego konfigurację. Notatki, szablony i pakiety w podłączonych katalogach nie są usuwane ani przenoszone. Aby je przeglądać, dodaj ponownie połączenie. Po usunięciu połączenia nie zapiszesz przez nie otwartego dokumentu. Przywróć połączenie lub wyeksportuj notatkę do innego folderu.

## Web {#web}

Dane aplikacji są przechowywane w przeglądarce. Lek jest przechowywany w miejscu przechowywania.
Otwórz narzędzia deweloperskie w przeglądarce i zobaczysz dane.

## Platformy rodzime

Domyślnie aplikacja zapisuje dane w podfolderze „Linwood/Butterfly” w folderze dokumentów. Folder zostanie utworzony przy pierwszym zapisie danych. Ten folder może zostać zmieniony w ustawieniach.

## Zdalna pamięć {#remote}

:::note

Ta funkcja nie jest dostępna w sieci.

:::

Dane aplikacji można przechowywać na zdalnym serwerze. Jest to przydatne, jeśli chcesz udostępnić dane innym osobom lub jeśli masz wiele komputerów. Obecnie obsługiwany jest tylko protokół `WebDAV`.

Aby dodać zdalny serwer, otwórz [Ustawienia → Połączenia](../settings/#data-and-connections) i dodaj połączenie.
Dodaj adres URL zdalnego serwera oraz nazwę użytkownika i hasło. Następnie możesz określić folder, w którym przechowywane są dane.

Adres URL WebDAV znajdziesz w dokumentacji:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (np. `https://nextcloud.example.com/remote.php/dav/files/username/`, zastąp `username` i `nextcloud.example.com` właściwymi wartościami)

### Instrukcje dotyczące Nextcloud

#### Jak uzyskać adres URL

1. Przejdź do sekcji `Pliki`
  ![](@assets/img/webDAV/URLstep1.png)
2. Kliknij `Ustawienia plików` u dołu panelu bocznego
  ![](@assets/img/webDAV/URLstep2.png)
3. Przewiń do sekcji `WebDAV` i skopiuj cały widoczny adres URL
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Wróć do Butterfly i wklej adres w polu URL
  ![](@assets/img/webDAV/URLstep5.png)

#### Jak uzyskać hasło i nazwę użytkownika

1. Kliknij zdjęcie profilowe w rogu, aby otworzyć dane konta Nextcloud.
2. Kliknij `Ustawienia`
  ![](@assets/img/webDAV/Name1.png)
3. Na karcie Bezpieczeństwo przewiń do sekcji `Urządzenia i sesje`.
4. Wpisz dowolną nazwę aplikacji.
   - „Połączenie Butterfly” to jasna i łatwa do rozpoznania nazwa.
5. Kliknij `Utwórz nowe hasło aplikacji`
  ![](@assets/img/webDAV/Name2.png)
6. Po uwierzytelnieniu skopiuj nazwę użytkownika wyświetloną przy haśle aplikacji i wklej ją w polu nazwy użytkownika w Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Na koniec skopiuj hasło i wklej je w polu hasła w Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Kończenie konfiguracji połączenia

Następnie kliknij `Połącz`.

Jeśli wszystko się zgadza, u dołu okna pojawią się nowe pola.
![U dołu okna pojawiają się dwa nowe pola](@assets/img/webDAV/Directory1.jpg)

W polu `Nazwa` wpisz dowolną nazwę połączenia.

W polu `Katalog` wskaż, gdzie Butterfly ma zapisywać dane w chmurze.

Jeśli w polu `Katalog` wpiszesz `ButterflyDocs`, Butterfly zapisze wszystkie pliki w folderze `ButterflyDocs` w chmurze.

:::note

- Dla bezpieczeństwa unikaj znaków specjalnych w nazwach folderów.
- Jeśli folder nie istnieje, Butterfly go utworzy.
:::

Po wpisaniu nazwy folderu na notatki Butterfly kliknij `Utwórz`.

Gotowe! Synchronizacja z chmurą powinna już działać. 🎉

### Synchronizacja offline {#offline}

Ta funkcja pozwala na edycję plików na serwerach zdalnych, gdy jesteś offline.
Otwórz menu wyskakujące w pliku lub folderze i kliknij na `Sync`. Spowoduje to pobranie pliku lub folderu i zapisanie go lokalnie. Aby zsynchronizować cały katalog główny, kliknij znacznik wyboru w oknie utwórz lub kliknij na pilota w ustawieniach i kliknij na znacznik wyboru w sekcji zarządzania.

Istnieje kilka ograniczeń:

- Nie można usunąć pliku lub folderu, gdy jesteś offline.
- Nie możesz dodawać, edytować ani usuwać szablonów, gdy jesteś offline.

## Inne metody przechowywania

Jeśli jesteś na natywnym urządzeniu, możesz również zsynchronizować katalog aplikacji z ulubioną platformą.
Dysk Google ma [oficjalną aplikację](https://www.google.com/drive/download/) dla Windows, a w Sklepie Play są dostępne aplikacje nieoficjalne.
W Linuksie możesz też użyć wbudowanej obsługi zdalnego magazynu. Wskaż go jako katalog danych lub dodaj magazyn zewnętrzny przyciskiem Dodaj połączenie.

## Obsługiwane typy plików {#supported-file-types}

Butterfly obsługuje import SVG, notatek Butterfly (.bfly) i surowych notatek Butterfly (.tbfly).

Wstawianie plików do dokumentu i tworzenie plików wynikowych opisano w sekcjach [Importowanie](../importing/) i [Eksportowanie](../exporting/).

### Notatka Butterfly (.bfly)

To zalecany format zapisu notatek.

To archiwum ZIP z danymi notatki, głównie w plikach JSON.
Surowe pliki JSON w archiwum nie są sformatowane z myślą o czytelności dla ludzi.

### Surowa notatka Butterfly (.tbfly)

Ten format jest zalecany do systemów kontroli wersji, takich jak Git.

To **nie** jest archiwum ZIP, tylko plik _JSON_.
Wszystkie dane notatki znajdują się w jednym czytelnie sformatowanym pliku JSON. Wczytuje się wolniej niż zwykła notatka Butterfly.

### SVG

Ten format nie zapisuje informacji o notatce!
Butterfly importuje ten plik jako pojedynczy obraz.

Użyj tego formatu _TYLKO_ wtedy, gdy notatka nie powinna być zmieniana w Butterfly.
