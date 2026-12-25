---
title: Narzędzie «Gumka»
---

Tym narzędziem wymażesz elementy z papieru.

## Konfiguracja

|                   Własność |          Domyślny         | Opis                                                                                                                                                              |
| -------------------------: | :-----------------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|                       Tryb |           Kreska          | `Kreska` wycina dotknięte fragmenty kresek, zachowując pozostałe części. `Ścieżka` usuwa całą dotkniętą ścieżkę lub cały element. |
|            Szerokość skoku |             5             | Grubość kreski                                                                                                                                                    |
|           Wyczyść kształty | Dotknij dowolnego miejsca | [Tryb wymazywania kształtów](#erase-shapes-mode)                                                                                                                  |
| Wyczyść wszystkie elementy |           false           | Pozwala usuwać wszystkie elementy (np. obrazy i kody kreskowe) poza opisanymi w sekcji Wymazywanie kształtów.  |

### Tryb wymazywania kształtów {#erase-shapes-mode}

Określa, której części [kształtu](../shape) lub [wielokąta](../polygon) trzeba dotknąć, aby go wymazać.

|                                   Tryb | Opis                                                                                   |
| -------------------------------------: | :------------------------------------------------------------------------------------- |
|                   Nie usuwaj kształtów | Gumka pomija kształty.                                                 |
|     Wyczyść podczas dotykania krawędzi | Gumka wymazuje kształt po dotknięciu dowolnej krawędzi.                |
| Wyczyść podczas dotykania gdziekolwiek | Gumka wymazuje kształt po dotknięciu dowolnego miejsca wewnątrz niego. |
