---
title: Zkratky
---

Zkratky přiřazují konkrétním vstupům akce v editoru.

## Nastavení zkratek {#configure}

Otevřete `Nastavení` → `Vstupy` a vyberte způsob zadávání, například `Myš`, `Dotyk`, `Klávesnice` nebo `Stylus`. Zobrazí se seznam nastavitelných vstupů a aktuálně přiřazených akcí.

Akce se dělí na [aktivátory nástrojů](#tool-activators) a [akce dokumentu](#document-actions).

**Poznámka:** Přiřazení zkratky dvojímu či trojímu klepnutí dočasně pozdrží běžný vstup příslušného tlačítka myši, dotyku či stylusu. Krátké klepnutí se zpracuje 500 ms po uvolnění. Pohyb o více než 18 logických pixelů od výchozího bodu vstup ihned uvolní, takže s kreslením nemusíte čekat. Prodlevu vypnete nastavením obou zkratek pro daný vstup na `Žádná`. Podržení klávesy ani klepnutí dvěma či třemi prsty prodlevu nezapíná.

## Aktivace nástrojů {#tool-activators}

Ovládání si přizpůsobíte přiřazením nástrojů k jednotlivým vstupům.

**Poznámka:** Při použití některých nástrojů, například Vybrat, Štítek a Oblast, se aktivátory nástrojů ignorují.

- `Žádná`: nic se nestane.
- `Aktivní nástroj`: vstup použije nástroj vybraný na liště.
- `Ruka`: použije ruku jako [dočasný nástroj](../tools#temporary-tools) k pohybu po plátně.
- `Předvolby`: vyberte předvolbu ze základního či vlastního balíčku jako [dočasný nástroj](../tools#temporary-tools) nezávislý na liště. Popisky zkratek uvádějí název nástroje a pak název balíčku. Nastavení ukládá jen cestu k balíčku a předvolbě, takže změny předvolby platí i pro daný vstup.
- `Konkrétní nástroj na liště`: použije nástroj na zadané pozici jako [dočasný nástroj](../tools#temporary-tools). Pozice se počítají zleva. Pozice `1` tedy vybere první nástroj vlevo. Příklad číslování pozic najdete na snímku obrazovky níže. Změnu pořadí nástrojů popisuje [Přizpůsobení lišty nástrojů](../intro/#customizing-the-toolbar).

![Panel nástrojů s čísly](toolbar_numbered.png)

## Akce dokumentu {#document-actions}

- `Žádná`: nic se nestane.
- `Dlouhé stisknutí`: otevře [místní nabídku](../context_menu).
- `Hledat`: vyhledá stránky a nástroje v dokumentu.
- `Zpět`: spustí [nástroj Zpět](../tools/undo).
- `Znovu`: spustí [nástroj Znovu](../tools/redo).
- `Pozadí`: otevře [okno Pozadí](../background).
- `Uložit`: uloží aktuální stav dokumentu.
- `Změnit cestu`: změní místo uložení vzhledem ke složce `Documents` v [datovém adresáři](../storage/#data-directory).
- `Přiblížit`: přiblíží plátno v aktuálním místě. Viz [Kamera](../utilities/#camera).
- `Oddálit`: oddálí plátno v aktuálním místě. Viz [Kamera](../utilities/#camera).
- `Otočit doleva`: otočí plátno proti směru hodinových ručiček. Viz [Kamera](../utilities/#camera).
- `Otočit doprava`: otočí plátno po směru hodinových ručiček. Viz [Kamera](../utilities/#camera).
- `Celá obrazovka`: přepne [režim celé obrazovky](../tools/full_screen).
- `Skrýt rozhraní`: skryje vše kromě plátna. Zobrazení opustíte tlačítkem `Ukončit` vpravo dole.
- `Další stránka`: přejde na další [stránku](../pages).
- `Předchozí stránka`: přejde na předchozí [stránku](../pages).
- `Vybrat vše`: vybere všechny prvky na plátně.
- `Vložit`: vloží obsah schránky.
- `Nástroj 1–10`: aktivuje nástroj na dané pozici na liště.

Krok otočení a přiblížení plátna změníte v `Nastavení` → `Chování`.

---

## Myš

### Nastavení myši

|                   Majetek | Výchozí | Popis                                                                  |
| ------------------------: | :-----: | :--------------------------------------------------------------------- |
| Skrýt kurzor při kreslení |   true  | Při kreslení skryje ukazatel myši, aby nezakrýval tah. |

### Zkratky myši

**Aktivace nástrojů**:

- `Levé`: při podržení levého tlačítka myši. Výchozí je `Aktivní nástroj`.
- `Prostřední`: při podržení kolečka myši. Výchozí je `Ruka`.
- `Pravé`: při podržení pravého tlačítka myši. Výchozí je `Pozice 2 na liště`.
- `Zpět`: kliknutí na čtvrté tlačítko na boku některých myší.
- `Vpřed`: kliknutí na páté tlačítko na boku některých myší.

**Akce dokumentu**:

_Všechny akce dokumentu pro myš mají výchozí hodnotu `Žádná`._

- `Dvojklik – levé`: dvě kliknutí levým tlačítkem myši
- `Trojklik – levé`: tři kliknutí levým tlačítkem myši
- `Dvojklik – prostřední`: dvě kliknutí kolečkem myši
- `Trojklik – prostřední`: tři kliknutí kolečkem myši
- `Dvojklik – pravé`: dvě kliknutí pravým tlačítkem myši
- `Trojklik – pravé`: tři kliknutí pravým tlačítkem myši
- `Dvojklik – zpět`: dvě kliknutí čtvrtým tlačítkem na boku myši
- `Trojklik – zpět`: tři kliknutí čtvrtým tlačítkem na boku myši
- `Dvojklik – vpřed`: dvě kliknutí pátým tlačítkem na boku myši
- `Trojklik – vpřed`: tři kliknutí pátým tlačítkem na boku myši

## Dotkněte se

### Nastavení dotyku

|          Majetek | Výchozí | Popis                                                                                                    |
| ---------------: | :-----: | :------------------------------------------------------------------------------------------------------- |
|            Gesta |   true  | Umožní posouvat a přibližovat plátno gesty i při aktivním kreslicím nástroji.            |
| Přesunout gestem |   true  | Umožňuje vícenásobné dotykové gesta přesunout plátno místo interakce s obsahem poznámek. |

### Dotykové zkratky

**Aktivace nástrojů**:

- `Dotyk`: při dotyku obrazovky. Výchozí je `Aktivní nástroj`.

**Akce dokumentu**:

_Všechny dotykové akce dokumentu mají výchozí hodnotu `Žádná`._

- `Akce při poklepání`: dvě klepnutí
- `Akce při trojím klepnutí`: tři klepnutí
- `Klepnutí dvěma prsty`: současné klepnutí dvěma prsty
- `Klepnutí třemi prsty`: současné klepnutí třemi prsty

## Klávesnice {#keyboard}

V **Nastavení → Vstupy → Klávesnice** použijte **Zkratky podržením** pro aktivaci nástrojů, **Obecné** a **Projekt** pro akce dokumentu a **Štítek** pro [formátování štítků](#editing-a-label).

Vyberte akci a stiskněte novou kombinaci kláves. Pokud ji už používá jiná akce, nejdřív změňte její zkratku. Výchozí zkratku obnovíte tlačítkem pro obnovení.
Pokud po aktualizaci nová výchozí zkratka koliduje s uloženou vlastní zkratkou, vlastní zkratka funguje dál. V nastavení klávesnice uvidíte obě konfliktní akce.

### Zkratky při podržení klávesy

_Není nastaveno žádné výchozí přiřazení. K **aktivátorům nástrojů** můžete přiřadit libovolné klávesy._

### Obecná ustanovení

- `Ctrl` + `N`: Nový soubor
- `Ctrl` + `Shift` + `N`: Nový soubor ze šablony
- `Ctrl` + `Shift` + `S`: Exportovat
- `Ctrl` + `Shift` + `E`: Exportovat jako text
- `Ctrl` + `Alt` + `Shift` + `E`: Exportovat jako obrázek
- `Ctrl` + `Shift` + `P`: Exportovat do PDF
- `Ctrl` + `Alt` + `E`: Exportovat jako SVG
- `Ctrl` + `Alt` + `P`: Otevřít balíčky
- `Ctrl` + `Alt` + `S`: Otevřít nastavení
- `Escape`: zrušit

### Projekt

- `Ctrl` + `K`: Otevřít hledání
- `Ctrl` + `Z`: Vrátit zpět
- `Ctrl` + `Y`: Znovu
- `Ctrl` + `Shift` + `B`: Otevřít dialog pozadí
- `Ctrl` + `S`: Uložit
- `Alt` + `S`: Změna cesty
- `Ctrl` + `+`: Přiblížení
- `Ctrl` + `-`: Oddálit
- `Ctrl` + `Shift` + `Left`: Otočit vlevo
- `Ctrl` + `Shift` + `Right`: Otočit vpravo
- Podržte `Shift` + `Mezerník` a tažením myši nebo stylusu otočte pohled kolem středu plátna (Nastavení → Vstupy → Klávesnice → Projekt).
- `F11`: Celá obrazovka
- `F12`: Skrýt uživatelské rozhraní
- `Arrow Right`: Další snímek
- `Arrow Left`: Předchozí snímek
- `Page Down`: Další stránka
- `Page Up`: Předchozí stránka
- `Ctrl` + `Space`: Pozastavit prezentaci
- `Ctrl` + `A`: Vybrat vše
- `Ctrl` + `V`: Vložit
- `Ctrl` + (`1` - `0`): Přepnout na nástroj

### Úprava štítku

Tyto zkratky fungují při úpravě štítku. V macOS a iOS lze u výchozích zkratek štítků použít `Command` místo `Ctrl`.

| Zkratka                    | Formátovaný text | Markdown    |
| -------------------------- | ---------------- | ----------- |
| `Ctrl` + `B`               | Tučný            | Tučný       |
| `Ctrl` + `I`               | Kurzíva          | Kurzíva     |
| `Ctrl` + `U`               | Podtrhnout       | —           |
| `Ctrl` + `Shift` + `X`     | Přeškrtnutí      | Přeškrtnutí |
| `Ctrl` + obrácený apostrof | —                | Řádkový kód |
| `Ctrl` + `L`               | Zarovnat doleva  | —           |
| `Ctrl` + `E`               | Uprostřed        | —           |
| `Ctrl` + `R`               | Zarovnat doprava | —           |
| `Ctrl` + `J`               | Zarovnat         | —           |

Vyberte text k formátování nebo použijte zkratku před psaním. V Markdownu zkratka obalí výběr značkami nebo mezi ně umístí kurzor.

## Dotykové pero

### Nastavení stylusu

|                               Majetek |                 Hodnoty                 | Popis                                                                                              |
| ------------------------------------: | :-------------------------------------: | :------------------------------------------------------------------------------------------------- |
|                     Pouze vstup perem | Automaticky, Vždy zapnuto, Vždy vypnuto | Povolí kreslení pouze stylusem, aby ruka nebo myš nezanechala nechtěné stopy.      |
| Zobrazit přepínač režimu „Pouze pero“ |               true, false               | Zobrazí rychlý přepínač v editoru po rozpoznání stylu Butterfly .                  |
|                 Ignorovat sílu stisku |            Nikdy, První, Vždy           | Určuje vliv přítlaku na tah a pomáhá při nepřesném měření tlaku některými stylusy. |

### Zkratky stylusu

Stylus má standardně nastavené tyto **aktivátory nástrojů**:

- `Stylus`: běžné použití stylusu. Výchozí je `Aktivní nástroj`.
- `Obrácený stylus`: použití stylusu v obrácené poloze. Výchozí je vestavěná guma cest. Uložená přiřazení zůstanou zachována.
- `První`: při podržení hlavního tlačítka, je-li podporováno. Výchozí je `Pozice 3 na liště` (často guma cest).
- `Druhé`: při podržení vedlejšího tlačítka, je-li podporováno. Výchozí je `Pozice 2 na liště`.

_Všechny **akce dokumentu** pro stylus mají výchozí hodnotu `Žádná`._

- `Dvojí klepnutí – stylus`: dvakrát klepněte stylusem
- `Trojí klepnutí – stylus`: třikrát klepněte stylusem
- `Dvojí klepnutí – obrácený stylus`: dvakrát klepněte obráceným stylusem
- `Trojí klepnutí – obrácený stylus`: třikrát klepněte obráceným stylusem
- `Dvojí klepnutí – první tlačítko`: dvakrát klepněte stylusem při podržení hlavního tlačítka
- `Trojí klepnutí – první tlačítko`: třikrát klepněte stylusem při podržení hlavního tlačítka
- `Dvojí klepnutí – druhé tlačítko`: dvakrát klepněte stylusem při podržení vedlejšího tlačítka
- `Trojí klepnutí – druhé tlačítko`: třikrát klepněte stylusem při podržení vedlejšího tlačítka
