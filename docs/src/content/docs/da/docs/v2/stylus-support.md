---
title: Understøttelse af digital pen
---

Denne side beskriver, hvordan penneinput fungerer i Butterfly i øjeblikket.

## Understøttede platforme

- **Android / mobil:** Penneinput fungerer bedst her og understøttes i øjeblikket primært på disse platforme.
- **Skrivebord (Linux):** Penneinput er i øjeblikket begrænset af Flutters understøttelse af input.
- **Web:** Ofte et godt alternativ, når pennen opfører sig ustabilt i skrivebordsappen.

## Indstillinger for pen

Du finder indstillingerne for pen under **Indstillinger → Input → Pen**:

Se [Indstillinger](../settings/#inputs-and-view) for de øvrige indstillinger for input og visning.

- **Kun penneinput** (ændret i 2.5): Hjælper med at undgå utilsigtede streger, hvis du rører skærmen med fingrene, mens du tegner med pennen.
- **Genvej til “Kun pen”, når en pen registreres:** Når en pen registreres, aktiveres en genvej til at slå “Kun pen” til og fra. Du kan stadig deaktivere den under **Indstillinger → Input → Pen**.
- **Ignorer tryk:** Nyttig, når trykdata ikke er pålidelige. Denne indstilling hjælper, når Firefox registrerer et forkert tryk ved første berøring.
- **Inputtest:** Viser, hvilke markør- og pennehændelser enheden aktuelt rapporterer.

## Pennegenveje og markørtest

Butterfly understøtter pennegenveje. Knappernes funktion afhænger af enheden og operativsystemet. Hvis genvejene ikke fungerer som forventet, skal du først åbne **Inputtest** og kontrollere knapværdierne:

Du kan knytte knapperne til [aktivering af værktøjer og dokumenthandlinger](../shortcuts/#tool-activators).

- **Primær knap** vises normalt som `10` (`2`).
- **Sekundær knap** vises normalt som `100` (`4`) eller `100000` (`32`).

Værdierne svarer til de enkelte bit i markørknappernes flag.

## Kendte begrænsninger i frameworket

Nogle problemer med pennen skyldes Flutters håndtering af input frem for selve Butterfly.

- Problem med registrering af S Pen på Android: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problem med pen på Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Hvis du oplever disse problemer, bedes du også rapportere dem i Butterflys fejlsporingssystem og angive platform, enhedsmodel og appversion.
