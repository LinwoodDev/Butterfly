---
title: Nástroj «Oblast»
---

Nástroj Oblast umožňuje vytvářet, upravovat a odstraňovat oblasti.

Přehled práce s oblastmi najdete v části [Oblasti](../../areas).

## Akce

| Myš                          | Dotkněte se               | Akce                                |
| :--------------------------- | :------------------------ | :---------------------------------- |
| Tažení z prázdného místa     | Tažení z prázdného místa  | Vytvořit novou oblast               |
| Tažení uvnitř oblasti        | Tažení uvnitř oblasti     | Přesunout oblast i s obsahem        |
| Kliknutí na oblast           | Klepnutí na oblast        | Zobrazit úchyty pro změnu velikosti |
| Tažení za úchyt              | Tažení za úchyt           | Změnit velikost oblasti             |
| Tažení prostředním tlačítkem | Dva prsty                 | Posunout plátno                     |
| **Ctrl** + tažení            | Podržení prstu a tažení   | Vytvořit oblast uvnitř jiné oblasti |
| Kliknutí pravým tlačítkem    | Podržení a zvednutí prstu | Upravit oblast                      |

## Nastavení {#configuration}

|         Majetek |   Výchozí   | L 343, 22.12.2009, s. 1).                                                                                                                                                                                                                                              |
| --------------: | :---------: | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Požádat o název |    false    | Zda se před vytvořením zobrazí výzva k zadání názvu.                                                                                                                                                                                                                                                                   |
|           Barva | Nenastaveno | Volitelná barva pro zobrazení oblasti.                                                                                                                                                                                                                                                                                 |
|       Předvolby |    žádný    | Předvolby rozměrů a poměru stran v nastavení velikosti oblasti.                                                                                                                                                                                                                                                        |
|           Šířka |     `0`     | Pevná šířka nových oblastí. Hodnota `0` toto nastavení vypne.                                                                                                                                                                                                                                          |
|           Výška |     `0`     | Pevná výška nových oblastí. Hodnota `0` toto nastavení vypne.                                                                                                                                                                                                                                          |
|     Poměr stran |     `0`     | Pevný poměr stran nových oblastí. Vyberte předvolbu v přepínači nebo zadejte vlastní hodnotu do pole. Poměr stran je šířka dělená výškou. Při hodnotě pod `1` je oblast vyšší než širší, nad `1` je širší než vyšší. Hodnota `0` toto nastavení vypne. |

Jsou zde tři předvolby poměru:

- Čtverce (1:1)
- Stránka na výšku (1/sqrt(2)) – výchozí poměr stran A4 na výšku.
- Stránka na šířku (sqrt(2)) – výchozí poměr stran A4 na šířku.
