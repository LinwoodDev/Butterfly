---
title: Podpora dotykového pera
---

Tato stránka shrnuje, jak v současnosti funguje zadávání stylusem v Butterfly.

## Podporované platformy

- **Android / mobilní zařízení:** Zde funguje stylus nejlépe a tato zařízení mají v současnosti nejširší podporu.
- **Počítače (Linux):** Možnosti stylusu zatím omezuje podpora vstupu ve Flutteru.
- **Web:** Pokud stylus v desktopové aplikaci nefunguje spolehlivě, často pomůže webová verze.

## Nastavení stylusu

Možnosti stylusu najdete v části **Nastavení → Vstup → Stylus**:

Další možnosti vstupu a zobrazení najdete v části [Nastavení](../settings/#inputs-and-view).

- **Vstup pouze stylusem** (změněno ve verzi 2.5): pomáhá zabránit nechtěným tahům při dotyku prstem během kreslení stylusem.
- **Přepínač režimu „Pouze stylus“ při rozpoznání stylusu:** Při rozpoznání stylusu se aktivuje rychlý přepínač tohoto režimu. Vypnout ho můžete v části **Nastavení → Vstup → Stylus**.
- **Ignorovat přítlak:** Hodí se při nespolehlivých údajích o přítlaku. Tato možnost pomáhá i v případech, kdy Firefox při prvním dotyku hlásí nesprávný přítlak.
- **Test vstupu:** Umožňuje ověřit, jaké události ukazatele nebo stylusu zařízení právě hlásí.

## Zkratky stylusu a test ukazatele

Butterfly podporuje zkratky stylusu. Přiřazení tlačítek se může lišit podle zařízení a operačního systému. Pokud zkratky nefungují podle očekávání, nejprve otevřete **Test vstupu** a zkontrolujte hodnoty tlačítek:

Tlačítkům můžete přiřadit [aktivaci nástrojů a akce dokumentu](../shortcuts/#tool-activators).

- **Hlavní tlačítko** se obvykle zobrazuje jako `10` (`2`).
- **Vedlejší tlačítko** se obvykle zobrazuje jako `100` (`4`) nebo `100000` (`32`).

Tyto hodnoty odpovídají bitům příznaků tlačítek ukazatele.

## Známá omezení frameworku

Některé potíže se stylusem způsobuje zpracování vstupu ve Flutteru, nikoli přímo Butterfly.

- Problém se sledováním pera S Pen v Androidu: [flutter/flutter#42846](https://github.com/flutter/flutter/issues/42846)
- Problém se stylusem v Linuxu: [flutter/flutter#63209](https://github.com/flutter/flutter/issues/63209)

Pokud se vás problém týká, nahlaste ho prosím i v projektu Butterfly. Uveďte platformu, model zařízení a verzi aplikace.
