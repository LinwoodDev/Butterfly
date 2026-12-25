---
title: Často kladené otázky
---

Zde jsou některé často kladené otázky.

## Webová

### Jak nainstaluji webovou verzi?

Webovou verzi nainstalujete kliknutím na tlačítko instalace v záhlaví okna.
Poté můžete aplikaci používat i bez připojení k internetu.

### Butterfly se nenačte na Hrobe

Pokud máte v prohlížeči Brave v nastavení štítů zapnuté agresivní blokování digitálních otisků, přepněte na standardní režim nebo na běžné blokování digitálních otisků.
Nastavení změníte kliknutím na ikonu štítu v adresním řádku.
Zkuste aktualizovat prohlížeč na nejnovější verzi.

## Mobil

### S Pen nebyl rozpoznán

> [#270](https://github.com/LinwoodDev/Butterfly/issues/270)

Aktuální chování a náhradní řešení popisuje [Podpora stylusu](/docs/v2/stylus-support/).

Používám zpracování vstupu, které nabízí framework Flutter.
Průběh řešení můžete sledovat v hlášení [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846).

### Butterfly je pomalý

Butterfly optimalizujeme s každou aktualizací, někdy je ale problém v zařízení.

1. Nejprve v zařízení vypněte úsporný režim.
2. Pak nastavte nejvyšší dostupnou obnovovací frekvenci obrazovky, pokud to zařízení podporuje.

Butterfly tak může rychleji překreslovat obraz a pohotověji reagovat.

Pokud to nepomůže, nahlaste problém na Matrixu (doporučeno), Discordu nebo GitHubu.

### Butterfly se na pozadí restartuje

Vypněte optimalizaci baterie pro Butterfly.  
Optimalizace baterie omezuje běh aplikací na pozadí, aby šetřila energii.

Samsung a další výrobci často výrazně omezují spotřebu aplikací, které padají nebo přehřívají zařízení.

Pokud nevíte, jak vypnout optimalizaci baterie pro Butterfly, zkuste [Don’t kill my app!](https://dontkillmyapp.com/).

### Podpora iOS

> [#244](https://github.com/LinwoodDev/Butterfly/issues/244)

Butterfly je pro iOS k dispozici ve zkušební verzi. Stáhněte si ji [zde](https://butterfly.linwood.dev/downloads/ios). [Zde](https://github.com/LinwoodDev/Butterfly/issues/244#issuecomment-1935460878) najdete vysvětlení, proč není v App Storu.

## Stolní počítače

### Stylus vstup nebyl rozpoznán

> [#238](https://github.com/LinwoodDev/Butterfly/issues/238)

Aktuální chování, nastavení a odkazy na hlášení najdete v části [Podpora stylusu](/docs/v2/stylus-support/).

Používám zpracování vstupu, které nabízí framework Flutter.
Problém můžete sledovat v existujících hlášeních:
Linux: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Tato hlášení jsou už trochu starší. Webová verze by teď měla fungovat bez problémů.
