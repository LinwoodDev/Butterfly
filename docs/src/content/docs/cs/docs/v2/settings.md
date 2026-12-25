---
title: Nastavení
---

Otevřete **Nastavení** tlačítkem s ozubeným kolem na domovské obrazovce nebo z nabídky Butterfly v dokumentu. Pomocí vyhledávacího pole najdete nastavení podle názvu. Na mnoha stránkách nastavení můžete také obnovit výchozí hodnoty dané části.

## Obecné a přizpůsobení

V části **Obecné** najdete aktuální verzi a odkazy na poznámky k vydání, podporu, zdrojový kód a informace o projektu. V části **Přizpůsobení** nastavíte motiv aplikace, vzhled, jazyk, hustotu rozhraní, režim vysokého kontrastu a případně systémový záhlavní pruh okna.

Pomocí možnosti **Kopírovat informace o systému** zkopírujete verzi Butterfly, dostupné údaje o zařízení a operačním systému a hlášenou velikost RAM. Volba **Nahlásit chybu** umožňuje údaje zkontrolovat a rozhodnout, zda je zahrnout do formuláře na GitHubu. Pole **Relevantní výstup protokolu** obsahuje údaje o systému, aktuální chybu a výpis zásobníku, pokud jsou dostupné, a až tři varování či chyby z posledních pěti minut. Dlouhé položky se zkracují. Před otevřením GitHubu odstraňte z náhledu soukromé údaje. Odkaz odešle zahrnuté údaje společnostem Linwood a GitHub.

## Chování

Vyberte, zda má Butterfly ukládat automaticky, ukládat se zpožděním, stále zobrazovat tlačítko Uložit, nebo vyžadovat ruční ukládání. Pokud zvolíte automatické ukládání se zpožděním, nastavte zde i délku prodlevy. Můžete také vybrat, co se otevře při spuštění a zda se aplikace spustí na celé obrazovce.

Na stránce **Stavy dokumentu** v části Chování určíte, co si má Butterfly ze stavu editoru zapamatovat do příští relace. Může si zapamatovat aktuální stránku, polohu kamery, zámky, vybraný nástroj, navigátor, vrstvy a oblasti. Jde o předvolby zobrazení a úprav, které se ukládají odděleně od obsahu dokumentu.

**Automatický výřez miniatury** určuje, jak funkce **Aktualizovat miniaturu při zavření** zachytí poslední aktivní stránku. Výchozí volba **Celý obsah stránky** přizpůsobí veškerý viditelný obsah velikosti miniatury. Volbou **Poslední zobrazená oblast** zachytíte pohled, který byl na obrazovce při zavření. U nových dokumentů jsou automatické aktualizace zapnuté. Ručním vytvořením miniatury je pro daný dokument vypnete.

V části **Možnosti spolupráce** nastavíte výchozí chování panelu nástrojů, stránky, oblasti, kurzoru a živého náhledu pro nové [relace spolupráce](../collaboration/#collaboration-options).

Další nastavení v části Chování určují pohyb po plátně, vykreslování a umístění importovaných materiálů. Například **Rozdělit na stránky** ovlivňuje import po stránkách, zatímco **Měřítko obrázků** mění velikost importovaných obrázků.

### Velikost mezipaměti obrázku

Volba **Nastavení → Chování → Velikost mezipaměti obrázků** omezuje množství paměti, kterou Butterfly využívá k ukládání obrázků do mezipaměti **pro každý otevřený dokument**. Větší mezipaměť může zajistit plynulejší posouvání poznámek se spoustou obrázků.

Výchozí volba **Automaticky** určí limit podle velikosti paměti RAM, kterou hlásí zařízení. Ta může být o něco menší než udávaná kapacita.

| Obvyklá velikost RAM zařízení | Zjištěná RAM             | Automatický limit na dokument |
| ----------------------------- | ------------------------ | ----------------------------: |
| 4 GB nebo méně                | Méně než 5 GiB           |                       128 MiB |
| 6 GB                          | Od 5 do méně než 7 GiB   |                       192 MiB |
| 8 GB                          | Od 7 do méně než 10 GiB  |                       256 MiB |
| 12 GB                         | Od 10 do méně než 14 GiB |                       384 MiB |
| 16 GB nebo více               | 14 GiB nebo více         |                       512 MiB |

Pokud Butterfly nezjistí velikost paměti RAM, použije 128 MiB.

Vlastní limit nastavíte přetažením posuvníku nebo zadáním přesné hodnoty v MiB. Možnost **Rozšířený rozsah** zpřístupní na posuvníku vyšší hodnoty, aniž změní aktuální výběr. Doporučený limit obnovíte výběrem možnosti **Automaticky** a poté **Uložit**.

## Vstupy a zobrazení {#inputs-and-view}

V části **Vstupy** jsou samostatné stránky pro myš, dotyk, klávesnici a stylus. Přiřaďte způsoby aktivace nástrojů a akce dokumentu, upravte citlivost vstupu a pomocí testu ukazatele zkontrolujte vstupní události. Podrobnosti o ovládání najdete v částech [Zkratky](../shortcuts/) a [Podpora stylusu](../stylus-support/).

V části **Zobrazení** můžete upravit rozložení editoru: ovládání přiblížení, panel vlastností, polohu a velikost panelu nástrojů, navigační lištu a náhledy v navigátoru. V podčásti Domovská obrazovka nastavíte miniatury souborů a zobrazení přípon. Tato nastavení ovlivňují rozhraní ve všech dokumentech. Zobrazení aktuálního dokumentu upravíte na [kartě Kamera v Nástrojích](../utilities/#camera).

Pro **Ovládání kamery** můžete zvolit **Dočasně na mobilu** (výchozí), **Skrýt**, **Dočasně** nebo **Vždy**. Dočasné ovládací prvky se zobrazí při přiblížení nebo otočení a po pěti sekundách nečinnosti postupně zmizí. Během používání ovládacích prvků nebo úpravy hodnoty zůstávají viditelné. Při volbě Dočasně na mobilu jsou ovládací prvky na větších obrazovkách viditelné stále. V části Zobrazení můžete zvlášť nastavit jejich polohu, rozložení a způsob zobrazení otočení.

## Data a připojení {#data-and-connections}

V části **Data** najdete zálohování, nastavení datové složky, správu šablon a balíčků, export souborů a možnosti importu, exportu nebo obnovení nastavení. Před změnou datové složky si v části [Úložiště](../storage/#data-directory) přečtěte, kam Butterfly ukládá dokumenty a opakovaně použitelné zdroje.

V části **Připojení** můžete na podporovaných platformách v nativní aplikaci spravovat externí úložiště. Přidejte připojení, vyberte výchozí připojení nebo otevřete existující připojení a upravte ho. Nastavení WebDAV a fungování synchronizace offline popisuje část [Vzdálené úložiště](../storage/#remote). Ve webové aplikaci nejsou připojení dostupná.

## Experimenty a protokoly

V části **Experimenty** najdete volitelné funkce, které se mohou změnit, například [Spolupráci](../collaboration/). Část **Protokoly** obsahuje diagnostické údaje pro řešení potíží a hlášení chyb.
