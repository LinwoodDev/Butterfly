---
title: Współpraca
---

:::caution[🧪 Funkcja eksperymentalna]

Aby korzystać z tej funkcji, włącz odpowiednią opcję eksperymentalną. Więcej informacji znajdziesz [tutaj](/community/nightly#experiments).
Wszystkie informacje w tej sekcji mogą się zmienić.

:::

## Wprowadzanie

Od wersji 2.0 beta Butterfly obsługuje współpracę. Dzięki temu kilka osób może jednocześnie edytować ten sam plik. Przydaje się to podczas wspólnej pracy nad dokumentem.

## Opcje współpracy

Otwórz **Opcje współpracy** w **Ustawienia → Zachowanie** lub użyj koła zębatego podczas rozpoczynania sesji, dołączania do niej lub jej przeglądania. Wybierz **Zapisz jako domyślne** dla przyszłych sesji lub **Zapisz dla tej sesji**, aby zmienić ustawienia tylko dla bieżącego połączenia.

- **Synchronizuj pasek narzędzi** udostępnia zmiany na pasku. Domyślnie ta opcja jest wyłączona.
- **Synchronizuj bieżącą stronę** pozwala śledzić zmiany stron. Domyślnie ta opcja jest wyłączona, aby uczestnicy mogli pracować na różnych stronach. Zmiany nadal trafiają na stronę, na której je wprowadzono.
- **Synchronizuj bieżący obszar** śledzi zmiany obszaru, gdy włączono **Synchronizuj bieżącą stronę**. Domyślnie ta opcja jest wyłączona.
- Opcje **Pokaż kursory współpracowników** i **Pokaż podgląd na żywo** określają widoczność działań innych osób na bieżącej stronie. Obie opcje są domyślnie włączone. Ukrycie podglądu na żywo może poprawić wydajność wolniejszych urządzeń.

Aby synchronizować pasek narzędzi, stronę lub obszar, zarówno nadawca, jak i odbiorca muszą włączyć odpowiednią opcję. Ustawienia sesji przestają obowiązywać po rozłączeniu.

## Swamp

Swamp to protokół do udostępniania dokumentu innym osobom za pomocą zdalnego serwera. To przydatne, gdy druga osoba korzysta z innej sieci. Serwer tylko pośredniczy w połączeniu. Szyfrowanie end-to-end uniemożliwia mu odczyt danych.

### Konfiguracja Swamp

Utwórz serwer Swamp na [stronie Swamp](https://swamp.linwood.dev).
Wpisz adres URL serwera w widoku współpracy. Adres URL powinien mieć format `wss://example.com` lub `ws://example.com`. W wersji internetowej dozwolone są tylko bezpieczne połączenia. Upewnij się też, że serwer jest dostępny przez internet.

Kliknij `Uruchom`, aby uruchomić serwer. Udostępnij dokument innym osobom za pomocą otrzymanego linku. Wystarczy, że wpiszą link w oknie połączenia i klikną `Połącz`. Połączą się z serwerem i będą mogli edytować dokument.

Po kliknięciu **Połącz** lub otwarciu linku z zaproszeniem Butterfly próbuje dołączyć jako gość. Jeśli serwer wymaga uwierzytelnienia, Butterfly otworzy okno do wpisania tokenu dostępu.

Prowadzenie sesji może wymagać tokenu z uprawnieniami do tworzenia pokoi. Aby wymagać tokenu od gospodarza, ale wpuszczać gości, skonfiguruj źródło uwierzytelniania i ustaw `SWAMP_AUTH_REQUIRE_CONNECTION=false` oraz `SWAMP_AUTH_REQUIRE_CREATE=true`. Zobacz [ustawienia uwierzytelniania Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Zaznacz **Zapamiętaj token tego serwera**, aby po udanym połączeniu zapisać token w bezpiecznym magazynie. Butterfly osobno zapamiętuje tokeny prowadzenia sesji i dołączania do niej. Aby usunąć token, odznacz pole przy następnym połączeniu z jego użyciem. Linki z zaproszeniami nie zawierają tokenów dostępu.

## WebSocket

Butterfly używa serwera WebSocket uruchomionego na Twoim komputerze. Serwer musi być dostępny przez internet lub w sieci lokalnej. Klient połączy się z tym serwerem. Serwer synchronizuje wszystkie zmiany i zdarzenia ze wszystkimi klientami.

### Konfiguracja serwera

:::note

Funkcja serwera jest niedostępna w wersji internetowej.

:::

Najpierw włącz eksperymentalną funkcję współpracy w ustawieniach. Następnie otwórz dokument, który chcesz udostępnić. Kliknij przycisk udostępniania w lewym górnym rogu, po prawej stronie tytułu. Otworzy się okno dialogowe. Kliknij `Uruchom serwer`.

Domyślnie serwer nasłuchuje na porcie `28005` na wszystkich interfejsach. Możesz to zmienić w oknie dialogowym. Upewnij się, że klient ma dostęp do serwera.
W sieci lokalnej powinno to działać bez dodatkowej konfiguracji. Aby uzyskać dostęp do serwera przez internet, skonfiguruj przekierowanie portu na routerze. Więcej informacji znajdziesz [tutaj](https://en.wikipedia.org/wiki/Port_forwarding/).

Jeśli nie możesz przekierować portu, skorzystaj z usługi takiej jak [ngrok](https://ngrok.com/). Utworzy to tunel do serwera lokalnego. Ułatwia to udostępnianie dokumentu innym osobom.

Przykładowe polecenie dla ngrok:

```bash
ngrok http 28005
```

### Łączenie z serwerem

Teraz połącz się z serwerem. Na stronie głównej kliknij przycisk z plusem, tak jak przy tworzeniu nowego dokumentu. W menu pojawi się nowa opcja `Połącz`.

Kliknij ją, aby otworzyć okno dialogowe. Wpisz tutaj adres URL połączenia.
W tej samej sieci możesz użyć lokalnego adresu IP komputera z serwerem.
Adres URL powinien mieć format `ws://{ip}:28005`. Zastąp `{ip}` adresem IP komputera. Adres IP sprawdzisz poleceniem `ipconfig` w Windows lub `ifconfig` w Linuksie. W Androidzie adres IP znajdziesz w ustawieniach Wi-Fi.

Jeśli korzystasz z innej sieci, użyj publicznego adresu IP komputera. Wpisz `jaki jest mój adres IP` w ulubionej wyszukiwarce. Użyj powyższego formatu adresu URL, podając publiczny adres IP.

Konfiguracja z ngrok wygląda nieco inaczej. Zastąp `https` przez `wss` i dodaj na końcu port `:28005`. Adres URL powinien mieć format `wss://{random}:28005`. Zastąp losową część wartością otrzymaną od ngrok.
