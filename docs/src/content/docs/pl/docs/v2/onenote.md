---
title: Importowanie z programu Microsoft OneNote
---

:::note
Funkcja jest dostępna od wersji 2.6.0-beta.1 aplikacji Butterfly.
:::

Butterfly może przekształcać sekcje i notesy zapisane jako pakiety programu Microsoft OneNote w dokumenty Butterfly.

## Obsługiwane typy plików

Butterfly obsługuje następujące formaty programu OneNote.

- `.one` — pojedyncza sekcja programu OneNote
- `.onepkg` — pakiet notesu OneNote z wieloma sekcjami i grupami sekcji

Do przeniesienia całego notesu zwykle najwygodniejszy jest format `.onepkg`. Użyj `.one`, jeśli chcesz przenieść tylko jedną sekcję.

Butterfly nie importuje jeszcze bezpośrednio pojedynczych plików `.onetoc2` ani archiwów ZIP pobranych z internetowej wersji programu OneNote.

:::note
Zachowaj oryginalne pliki OneNote do czasu sprawdzenia zaimportowanego dokumentu.
Import wiąże się z konwersją, a niektórych funkcji programu OneNote nie da się dokładnie odwzorować w Butterfly.
:::

## Eksportowanie z klasycznej aplikacji OneNote

Poniższe instrukcje dotyczą klasycznej aplikacji OneNote dla systemu Windows dostępnej w Microsoft 365 i nowszych wersjach pakietu Microsoft Office na komputery.

Przed eksportem poczekaj, aż OneNote zakończy synchronizację notesu. Jest to szczególnie ważne w przypadku notesów przechowywanych w usługach OneDrive lub SharePoint.

### Eksportowanie całego notesu

1. Otwórz notes w klasycznej aplikacji OneNote.
2. W lewym górnym rogu wybierz **Plik**.
3. Wybierz **Eksportuj**.
4. W sekcji **Eksportuj bieżący element** wybierz **Notes**.
5. W sekcji **Wybierz format** wybierz **Pakiet programu OneNote (`*.onepkg`)**.
6. Wybierz **Eksportuj**.
7. Wybierz folder lokalny i podaj nazwę eksportowanego pliku.
8. Wybierz **Zapisz**.

Możesz teraz zaimportować utworzony plik `.onepkg` do Butterfly.

Pakiet zawiera sekcje i grupy sekcji notesu. Butterfly korzysta z tej struktury do nazywania i porządkowania zaimportowanych stron.

:::note
Dostępne formaty mogą się różnić w zależności od wersji programu OneNote. Jeśli brakuje opcji **Pakiet programu OneNote (`*.onepkg`)**, wyeksportuj sekcje jako oddzielne pliki `.one` zgodnie z poniższą instrukcją.
:::

### Eksportowanie pojedynczej sekcji

1. Otwórz notes w klasycznej aplikacji OneNote.

2. Wybierz sekcję do wyeksportowania.

3. Wybierz **Plik**.

4. Wybierz **Eksportuj**.

5. W sekcji **Eksportuj bieżący element** wybierz **Sekcja**.

6. W sekcji **Wybierz format** wybierz **Sekcja programu OneNote (`*.one`)**.

   W zależności od wersji programu ta opcja może mieć nazwę **Sekcja programu OneNote 2010–2016 (`*.one`)**.

7. Wybierz **Eksportuj**.

8. Wybierz folder lokalny i podaj nazwę sekcji.

9. Wybierz **Zapisz**.

Powtórz te kroki dla każdej sekcji, którą chcesz przenieść do Butterfly.

Oddzielne eksportowanie sekcji nie zachowuje całej hierarchii notesu w jednym pliku. Każdy plik `.one` jest importowany osobno.

### Przy imporcie z OneNote unikaj eksportu do PDF

OneNote oferuje też inne formaty eksportu, w tym PDF i XPS. Zapisują one wygląd stron bez ich oryginalnej struktury z programu OneNote.

Wybierz `.one` lub `.onepkg`, aby Butterfly mógł przekształcić edytowalne treści, takie jak tekst, pismo odręczne, obrazy, tabele i załączniki.

Importuj PDF tylko wtedy, gdy wystarczy Ci nieedytowalna kopia wyglądu stron OneNote.

## Pobieranie notesu z internetowej wersji programu OneNote

Microsoft umożliwia też pobranie notesu z internetowej wersji programu OneNote.

Obecnie ta metoda działa tylko w przypadku notesów na osobistym koncie OneDrive. Nie jest dostępna dla notesów na służbowym lub szkolnym koncie OneDrive ani w SharePoint.

1. Otwórz internetową wersję programu OneNote w przeglądarce.
2. Znajdź notes na liście.
3. Kliknij notes prawym przyciskiem myszy.
4. Wybierz **Eksportuj notes**.
5. Potwierdź eksport.
6. Poczekaj na zakończenie pobierania.
7. Rozpakuj pobrane archiwum ZIP.

Rozpakowany notes zawiera zwykle osobne pliki `.one` dla poszczególnych sekcji i plik spisu treści `.onetoc2`.

Butterfly nie może jeszcze bezpośrednio zaimportować pobranego archiwum ZIP ani pliku `.onetoc2`. Zaimportuj po kolei zawarte w archiwum pliki sekcji `.one`.

Aby podczas importu całego notesu zachować więcej elementów hierarchii, w miarę możliwości wyeksportuj go do formatu `.onepkg` w klasycznej aplikacji dla systemu Windows.

## Importowanie pliku do Butterfly

1. Otwórz Butterfly.
2. Otwórz istniejący dokument Butterfly lub utwórz nowy.
3. Otwórz okno **Dodaj**.
4. Wybierz **OneNote**.
5. Wybierz wyeksportowany plik `.one` lub `.onepkg`.
6. Poczekaj, aż Butterfly odczyta i przekonwertuje plik.
7. Jeśli pojawią się okna dotyczące osadzonych wydruków XPS, postępuj zgodnie z instrukcjami.
8. Sprawdź zaimportowane strony.

Plik `.one` odpowiada jednej sekcji. Plik `.onepkg` może zawierać wiele sekcji i grup sekcji.

Butterfly tworzy stronę dla każdej obsługiwanej strony OneNote i próbuje zachować następujące elementy.

- Tekst i podstawowe formatowanie
- Pismo odręczne i pociągnięcia pióra
- Obrazy
- Tabele
- Załączone pliki
- Strony wydrukowanych dokumentów, których dane XPS można przekonwertować do formatu PDF

Nazwy sekcji i grup sekcji wchodzą w skład ścieżek zaimportowanych stron w Butterfly.

## Ograniczenia importu

OneNote i Butterfly korzystają z różnych modeli dokumentów. Dlatego po imporcie nie każda strona będzie odwzorowana co do piksela lub w pełni edytowalna.

Po imporcie sprawdź w szczególności poniższe elementy.

- Położenie i zawijanie tekstu
- Czcionki niezainstalowane na bieżącym urządzeniu
- Złożone formatowanie
- Tabele i zagnieżdżona zawartość
- Równania i nietypowe obiekty OneNote
- Osadzone pliki
- Tła stron
- Wydrukowane dokumenty
- Linki wewnętrzne między stronami OneNote
- Sekcje zaszyfrowane lub chronione hasłem

Nieobsługiwane lub nieznane obiekty OneNote mogą zostać pominięte. Ostrzeżenia parsera mogą zostać zapisane wraz z zaimportowanym dokumentem lub stroną.

Importowanie dużych notesów może trochę potrwać. Notesy z wieloma obrazami, załącznikami lub wydrukami wymagają też więcej pamięci operacyjnej i miejsca na dysku.

## Wydruki dokumentów i pliki XPS

OneNote może przechowywać wstawione wydruki jako pliki XPS. Butterfly wyświetla te wydruki jako elementy PDF, dlatego najpierw musi przekształcić dane XPS w PDF.

### Konwersja automatyczna

W aplikacji na komputer Butterfly najpierw próbuje uruchomić poniższe polecenie.

```text
xpstopdf
```

Automatyczna konwersja wymaga zainstalowania `xpstopdf` i udostępnienia go przez zmienną systemową `PATH`.

Jeśli polecenie jest niedostępne lub konwersja się nie powiedzie, Butterfly otworzy okno ręcznej konwersji.

W internetowej wersji Butterfly automatyczna konwersja XPS nie jest dostępna.

### Konwersja ręczna

Gdy Butterfly poprosi o ręczne przekonwertowanie wydruku XPS, wykonaj poniższe kroki.

1. Wybierz **Convert manually** (Konwertuj ręcznie).
2. Wybierz **Export XPS** (Eksportuj XPS).
3. Zapisz wyeksportowany plik `.xps` w miejscu, w którym łatwo go odnajdziesz.
4. Przekonwertuj plik XPS na PDF za pomocą zewnętrznej aplikacji.
5. Wróć do Butterfly.
6. Wybierz **Select converted PDF** (Wybierz przekonwertowany PDF).
7. Wskaż odpowiedni plik PDF.

Przed wznowieniem importu Butterfly sprawdza, czy wybrany plik wygląda na prawidłowy dokument PDF.

Anulowanie wyboru pliku powoduje powrót do okna konwersji bez przerywania całego importu z OneNote.

Dostępne są też następujące opcje.

- **Skip this file** — pomiń tylko bieżący wydruk
- **Skip all XPS files** — pomiń pozostałe wydruki XPS i zaimportuj resztę notesu
- **Export XPS again** — zapisz kolejną kopię bieżącego pliku XPS

Po pominięciu wydruku XPS Butterfly nadal importuje powiązaną stronę OneNote i resztę notesu. Pomijany jest wyłącznie dany wydruk.

:::caution[MuPDF i pliki XPS z OneNote]
MuPDF nie przetwarza poprawnie plików XPS utworzonych lub osadzonych przez OneNote.

Nie używaj narzędzi opartych na MuPDF, w tym `mutool`, do konwersji tych plików.
Wybierz inny program do konwersji XPS na PDF.
:::

Gdy kilka stron wydruku OneNote odwołuje się do tego samego dokumentu XPS, Butterfly ponownie wykorzystuje przekonwertowany PDF bez powtarzania prośby o konwersję.

## Rozwiązywanie problemów

### Brak opcji OneNote w Butterfly

Upewnij się, że używana wersja Butterfly obsługuje import z OneNote. Importer przyjmuje pliki z rozszerzeniami `.one` i `.onepkg`.

### OneNote nie oferuje formatu `.onepkg`

Dostępne formaty eksportu zależą od wydania programu OneNote i konfiguracji konta.

W takim przypadku wyeksportuj każdą sekcję jako plik `.one`. Notes z osobistego konta OneDrive możesz też pobrać z internetowej wersji OneNote, rozpakować archiwum i zaimportować pliki `.one` osobno.

### Butterfly prosi o `xpstopdf`

Notes zawiera jeden lub więcej wydruków zapisanych w formacie XPS.

Zainstaluj `xpstopdf` i sprawdź, czy jest dostępny przez `PATH`, albo skorzystaj z konwersji ręcznej.

### Przekonwertowany PDF zostaje odrzucony

Sprawdź, czy wybrany został wynik konwersji do PDF, a nie oryginalny plik XPS lub plik ze zmienioną nazwą.

Zmiana rozszerzenia z `.xps` na `.pdf` nie konwertuje dokumentu.

### Po imporcie brakuje wydruku

Konwersja XPS mogła się nie udać lub plik został pominięty. Ponownie zaimportuj notes i wskaż przekonwertowany PDF, gdy Butterfly wyświetli okno konwersji.

### Brakuje części treści lub zmieniło się formatowanie

Parser OneNote lub model dokumentu Butterfly może jeszcze nie obsługiwać danego obiektu. Zachowaj oryginalny notes OneNote i porównaj go z wynikiem importu.

## Potwierdzenia

Do importowania z OneNote Butterfly używa interfejsów Dart i Flutter opartych na [onenote.rs](https://github.com/msiemens/onenote.rs), otwartym parserze plików Microsoft OneNote napisanym w języku Rust.

Szczególne podziękowania należą się Matthiasowi Siemensowi oraz wszystkim osobom rozwijającym `onenote.rs` za pracę nad poznaniem i implementacją formatów plików OneNote.
To dzięki ich projektowi Butterfly może bezpośrednio importować pliki OneNote.

`onenote.rs` jest niezależnym projektem o otwartym kodzie źródłowym, niezwiązanym z firmą Microsoft i bez jej oficjalnego wsparcia.
