---
title: Tabulka
---

Nástrojem Tabulka přidáte na plátno mřížku buněk. Přidejte ho přes **Přidat → Plochy**, vyberte ho a klepnutím nebo kliknutím na prázdné místo vytvořte tabulku. Výchozí tabulka má tři řádky a tři sloupce. Pokud ve vlastnostech nástroje nezadáte pevnou šířku nebo výšku, počáteční velikost závisí na počtu řádků a sloupců.

## Nastavení nástroje

Opětovným výběrem nástroje Tabulka otevřete jeho vlastnosti. Můžete nastavit počet řádků a sloupců, šířku a výšku, barvu ohraničení, tloušťku a styl čar, barvu výplně i to, zda se vzhled mění s přiblížením. Barvy ohraničení a výplně nastavíte pomocí [výběru barvy](../../colors/). Tato nastavení se použijí na tabulky vytvořené tímto nástrojem.

## Úprava existující tabulky

- Nástrojem Tabulka vyberte buňku. Tažením přes buňky vyberte rozsah.
- V kontextovém menu buňky můžete vložit řádek nad ni nebo pod ni, sloupec vlevo nebo vpravo, případně odstranit její řádek nebo sloupec. V tabulce musí zůstat alespoň jeden řádek a jeden sloupec.
- V kontextovém menu otevřete **Vlastnosti** a upravte výplň či ohraničení vybrané buňky, výšku řádku nebo šířku sloupce. Změny výšky řádku a šířky sloupce se projeví v celém příslušném řádku nebo sloupci.
- Výběrem čáry ohraničení můžete upravit celou čáru. Opětovným výběrem stejné čáry vyberete jen jeden úsek. Otevřete **Vlastnosti** a změňte barvu, tloušťku nebo styl čáry.
- Přetažením vnitřního ohraničení změníte velikost sousedních řádků nebo sloupců.

Chcete-li upravit celou tabulku, vyberte ji a ve vlastnostech změňte počet řádků a sloupců, ohraničení a výplň. K přesunutí či uspořádání tabulky spolu s ostatními prvky plátna použijte [nástroj Výběr](../select/).

Nástroj Tabulka vytváří vizuální mřížku. Nepodporuje vzorce ani úpravy textu v buňkách. Text přes tabulku přidáte pomocí samostatných [popisků](../label/).

## Konfigurace

Tato nastavení se použijí na nové tabulky. Výběrem existující tabulky můžete upravit její vlastnosti.

| Majetek            | Výchozí                      | Popis                                                                                                                                     |
| ------------------ | ---------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| Řádky              | 3                            | Počáteční počet řádků.                                                                                                    |
| Sloupce            | 3                            | Počáteční počet sloupců.                                                                                                  |
| Šířka              | 0                            | Pevná šířka tabulky. Při hodnotě `0` se použije výchozí šířka podle počtu sloupců.                        |
| Výška              | 0                            | Pevná výška tabulky. Při hodnotě `0` se použije výchozí výška podle počtu řádků.                          |
| Ohraničení         | Černá, plná čára, tloušťka 1 | Barva, tloušťka a styl čar ohraničení tabulky. U přerušovaných čar můžete nastavit i délku čárek a mezer. |
| Vyplnit            | Průhledný                    | Barva pozadí tabulky a hodnota alfa.                                                                                      |
| Přiblížení závislé | Vypnuto                      | Mění počáteční velikost tabulky podle úrovně přiblížení.                                                                  |
