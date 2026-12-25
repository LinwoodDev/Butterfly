---
title: Nástroj «Tužka»
---

Tímto nástrojem můžete kreslit tahy na nekonečném plátně!

Tahy jsou čáry, které kreslíte tužkou.

Ve vlastnostech nástroje vyberte pro tah a výplň jednolitou barvu, přechod, obrázek nebo SVG. Nastavení jednotlivých typů najdete v části [Nátěry](../../paints/).

Tužka má mnoho nastavení. Můžete z ní udělat i zvýrazňovač!

## Jak používat ~~pero~~ zvýrazňovač

Tužku můžete použít i jako zvýrazňovač!

### Postupujte podle těchto kroků nebo videa níže

Nejprve přidejte na lištu novou tužku.

1. Stiskněte tlačítko + na liště.
2. Přidejte tužku.
3. Přesuňte novou tužku podržením její ikony.
   - Poznámka: Po přesunu nástroje upravte nastavení na kartě Chování, aby každý vstup aktivoval správný nástroj.

Nyní upravte novou tužku.

1. Opětovným stisknutím tužky otevřete panel vlastností.
2. Poklepáním na název nástroje tužku přejmenujete.
3. Po přejmenování tužky na zvýrazňovač klepněte na ikonu a zvolte ikonu zvýrazňovače.

Vzhled nástroje máte nyní upravený. Je čas změnit vlastnosti!

1. Nastavte velkou šířku tahu, například 50.
   Zvýrazňovač přece kreslí široké čáry.
2. Nastavte ztenčení na 0.  
   Zvýrazňovač má stálou šířku tahu.
3. Také vyhlazení nastavte na 0.  
   Zvýrazňovač tahy nevyhlazuje.
4. Nastavte stabilizaci tahu na maximum (1), aby zvýrazňovač kreslil rovnější čáry :]
5. Nastavte [hodnotu alfa nátěru](../../paints/#solid-color) přibližně na 50.
   Tahy pod zvýrazněním tak zůstanou viditelné.

### Video ukazuje postup popsaný výše

<video controls width="600">
  <source src="/vid/How2Highlighter.mp4" type="video/mp4" />
  
  Váš prohlížeč nepodporuje značku video.
</video>

**Blahopřejeme, máte zvýrazňovač!**

## Konfigurace

|            Majetek |                           Výchozí                          | Popis                                                                                                         |
| -----------------: | :--------------------------------------------------------: | :------------------------------------------------------------------------------------------------------------ |
| Přiblížení závislé |                            false                           | Šířka tahu se mění podle úrovně přiblížení.                                                   |
|   Kombinovat cesty |                            false                           | Sloučí všechny dotčené tahy do jedné cesty.                                                   |
|      Detekce tvarů | false (prodleva: 0,5 s) | Při kreslení se pokusí rozpoznat tvary. Rozpoznaný tvar nahradí ruční kresbu. |
|         Šířka tahu |                              5                             | Šířka tahu                                                                                                    |
|         Ztenčování |                     0.4                    | Vliv přítlaku na šířku tahu.                                                                  |
|        Vyhlazování |                     0.5                    | Vyhladí okraje tahu.                                                                          |
|   Stabilizace tahu |                     0.3                    | Jak přesně tužka sleduje pohyb myši.                                                          |
|                Tah |         Jednolitá barva (černá)         | [Nátěr](../../paints/) použitý podél tahu tužky.                                              |
|            Vyplnit |       Jednolitá barva (průhledná)       | [Nátěr](../../paints/) použitý uvnitř uzavřené cesty.                                         |
