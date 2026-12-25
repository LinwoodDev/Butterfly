---
title: Import z Microsoft OneNotu
---

:::note
Tato funkce je dostupná od verze Butterfly 2.6.0-beta.1.
:::

Butterfly umí převést oddíly a zabalené poznámkové bloky Microsoft OneNotu na dokumenty Butterfly.

## Podporované typy souborů

Butterfly podporuje následující formáty OneNotu:

- `.one` — jeden oddíl OneNotu
- `.onepkg` — zabalený poznámkový blok OneNotu obsahující více oddílů a skupin oddílů

K přenosu celého poznámkového bloku je obvykle nejvhodnější formát `.onepkg`. Pokud chcete přenést jen jeden oddíl, použijte `.one`.

Butterfly zatím neumí přímo importovat samostatné soubory `.onetoc2` ani archivy ZIP stažené z OneNotu pro web.

:::note
Původní soubory OneNotu si ponechte, dokud importovaný dokument nezkontrolujete.
Při importu se převádí formát, takže některé funkce OneNotu nelze v Butterfly přesně reprodukovat.
:::

## Export z desktopové aplikace OneNote

Následující pokyny platí pro desktopovou aplikaci OneNote pro Windows, která je součástí Microsoft 365 a novějších desktopových verzí Microsoft Office.

Před exportem počkejte, až OneNote dokončí synchronizaci poznámkového bloku. To je důležité zejména u poznámkových bloků uložených na OneDrivu nebo SharePointu.

### Export celého poznámkového bloku

1. Otevřete poznámkový blok v desktopové aplikaci OneNote.
2. V levém horním rohu vyberte **Soubor**.
3. Vyberte **Exportovat**.
4. V části **Exportovat aktuální** vyberte **Poznámkový blok**.
5. V části **Vybrat formát** vyberte **Balíček OneNotu (`*.onepkg`)**.
6. Vyberte **Exportovat**.
7. Vyberte místní složku a zadejte název exportovaného souboru.
8. Vyberte **Uložit**.

Výsledný soubor `.onepkg` teď můžete importovat do Butterfly.

Balíček obsahuje oddíly a skupiny oddílů poznámkového bloku. Butterfly podle této struktury pojmenovává a uspořádává importované stránky.

:::note
Dostupné formáty se mohou v jednotlivých verzích OneNotu lišit. Pokud se možnost **Balíček OneNotu (`*.onepkg`)** nezobrazuje, exportujte podle následujících pokynů každý oddíl zvlášť jako soubor `.one`.
:::

### Export jednoho oddílu

1. Otevřete poznámkový blok v desktopové aplikaci OneNote.

2. Vyberte oddíl, který chcete exportovat.

3. Vyberte **Soubor**.

4. Vyberte **Exportovat**.

5. V části **Exportovat aktuální** vyberte **Oddíl**.

6. V části **Vybrat formát** vyberte **Oddíl OneNotu (`*.one`)**.

   V některých verzích OneNotu se tato možnost jmenuje **Oddíl OneNotu 2010–2016 (`*.one`)**.

7. Vyberte **Exportovat**.

8. Vyberte místní složku a zadejte název oddílu.

9. Vyberte **Uložit**.

Postup zopakujte pro každý oddíl, který chcete přenést do Butterfly.

Při exportu jednotlivých oddílů se celá hierarchie poznámkového bloku neuloží do jednoho souboru. Každý soubor `.one` se importuje zvlášť.

### K importu z OneNotu nepoužívejte export do PDF

OneNote nabízí při exportu i formáty jako PDF a XPS. Tyto formáty zachovávají vzhled stránek, ale ne původní strukturu OneNotu.

Pokud má Butterfly převést upravitelný obsah, jako je text, rukopis, obrázky, tabulky a přílohy, zvolte `.one` nebo `.onepkg`.

Import PDF použijte jen tehdy, když vám stačí zachovat vzhled stránek OneNotu bez možnosti úprav.

## Další možnost: stažení poznámkového bloku z OneNotu pro web

Microsoft umožňuje stáhnout poznámkový blok také prostřednictvím OneNotu pro web.

Tento postup zatím funguje jen pro poznámkové bloky uložené v osobním účtu OneDrivu. Pro poznámkové bloky uložené v pracovním či školním účtu OneDrivu nebo na SharePointu není dostupný.

1. V prohlížeči otevřete OneNote pro web.
2. V seznamu poznámkových bloků najděte požadovaný blok.
3. Klikněte na něj pravým tlačítkem myši.
4. Vyberte **Exportovat poznámkový blok**.
5. Potvrďte export.
6. Počkejte, až se poznámkový blok stáhne.
7. Rozbalte stažený archiv ZIP.

Rozbalený poznámkový blok obvykle obsahuje soubory `.one` pro jednotlivé oddíly a soubor `.onetoc2` s obsahem bloku.

Butterfly zatím neumí přímo importovat stažený archiv ZIP ani soubor `.onetoc2`. Importujte jednotlivé soubory oddílů `.one` z archivu jeden po druhém.

Chcete-li importovat celý poznámkový blok a co nejlépe zachovat jeho hierarchii, použijte pokud možno export do `.onepkg` v desktopové aplikaci pro Windows.

## Import souboru do Butterfly

1. Otevřete Butterfly.
2. Otevřete stávající dokument Butterfly nebo vytvořte nový.
3. Otevřete dialog **Přidat**.
4. Vyberte **OneNote**.
5. Vyberte exportovaný soubor `.one` nebo `.onepkg`.
6. Počkejte, až Butterfly soubor načte a převede.
7. Pokud se zobrazí dialogy pro vložené výtisky XPS, postupujte podle pokynů.
8. Zkontrolujte importované stránky.

Ze souboru `.one` se importuje jeden oddíl. Soubor `.onepkg` může obsahovat více oddílů a skupin oddílů.

Butterfly vytvoří pro každou podporovanou stránku OneNotu novou stránku a pokusí se zachovat podporovaný obsah, například:

- Text a základní formátování textu
- Rukopis a tahy pera
- Obrázky
- Tabulky
- Přiložené soubory
- Stránky výtisků dokumentů, pokud lze jejich data XPS převést do PDF

Názvy oddílů a skupin oddílů se stanou součástí cest k importovaným stránkám v Butterfly.

## Omezení importu

OneNote a Butterfly používají odlišné modely dokumentů. Při importu proto nelze zaručit přesné zachování vzhledu každé stránky ani možnost upravit veškerý obsah.

Po importu zkontrolujte zejména:

- Umístění a zalamování textu
- Písma, která na tomto zařízení nejsou nainstalovaná
- Složité formátování
- Tabulky a vnořený obsah
- Rovnice a méně obvyklé objekty OneNotu
- Vložené soubory
- Pozadí stránek
- Tištěné dokumenty
- Vnitřní odkazy mezi stránkami OneNotu
- Oddíly chráněné heslem nebo šifrované oddíly

Nepodporované nebo neznámé objekty OneNotu mohou být vynechány. S importovaným dokumentem nebo stránkou se mohou uložit také upozornění z analýzy souboru.

Import velkých poznámkových bloků může chvíli trvat. Bloky s mnoha obrázky, přílohami nebo výtisky dokumentů také vyžadují více paměti a místa na disku.

## Výtisky dokumentů a soubory XPS

OneNote může vložené výtisky souborů ukládat jako soubory XPS. Butterfly zobrazuje tyto výtisky jako prvky PDF, takže data XPS je nutné nejprve převést do PDF.

### Automatický převod

V nativní desktopové aplikaci se Butterfly nejprve pokusí spustit tento příkaz:

```text
xpstopdf
```

Automatický převod funguje, jen když je nainstalovaný nástroj `xpstopdf` a je dostupný prostřednictvím systémové proměnné `PATH`.

Pokud příkaz chybí nebo převod selže, Butterfly vás provede ručním převodem.

Webová verze Butterfly automatický převod XPS nepodporuje.

### Ruční převod

Když vás Butterfly požádá o ruční převod výtisku XPS:

1. Vyberte **Převést ručně**.
2. Vyberte **Exportovat XPS**.
3. Uložte exportovaný soubor `.xps` na místo, kde ho snadno najdete.
4. V jiné aplikaci převeďte soubor XPS do PDF.
5. Vraťte se do Butterfly.
6. Klikněte na **Vybrat převedené PDF**.
7. Vyberte odpovídající soubor PDF.

Než bude Butterfly pokračovat v importu, ověří, zda má vybraný soubor formát PDF.

Zrušením výběru souboru se vrátíte do dialogu převodu. Celý import z OneNotu se tím nezruší.

K dispozici jsou i další možnosti:

- **Přeskočit tento soubor** — vynechá pouze aktuální výtisk
- **Přeskočit všechny soubory XPS** — vynechá všechny zbývající výtisky XPS a naimportuje zbytek poznámkového bloku
- **Znovu exportovat XPS** — uloží další kopii aktuálního souboru XPS

Přeskočením výtisku XPS se nevynechá stránka OneNotu ani nezruší import zbytku poznámkového bloku. Vynechá se jen příslušný výtisk dokumentu.

:::caution[MuPDF a soubory XPS z OneNotu]
MuPDF nedokáže správně zpracovat soubory XPS vytvořené nebo vložené v OneNotu.

K převodu těchto souborů nepoužívejte nástroje založené na MuPDF, včetně `mutool`.
Použijte jiný nástroj pro převod XPS do PDF.
:::

Pokud se několik stránek výtisku v OneNotu odkazuje na stejný dokument XPS, Butterfly znovu použije převedené PDF, takže převod nemusíte opakovat.

## Řešení problémů

### V Butterfly chybí možnost OneNote

Ověřte, že používáte verzi Butterfly, která podporuje import z OneNotu. Importovat lze soubory s příponami `.one` a `.onepkg`.

### OneNote nenabízí formát `.onepkg`

Dostupné formáty exportu závisí na edici OneNotu a nastavení účtu.

Místo toho exportujte každý oddíl jako soubor `.one`. Bloky z osobního OneDrivu můžete také stáhnout přes OneNote pro web, rozbalit archiv a importovat soubory `.one` jednotlivě.

### Butterfly vyžaduje `xpstopdf`

Poznámkový blok obsahuje jeden nebo více výtisků uložených ve formátu XPS.

Nainstalujte `xpstopdf` a ověřte, že je dostupný přes `PATH`, nebo proveďte převod ručně.

### Butterfly odmítá převedené PDF

Zkontrolujte, že jste vybrali skutečně převedené PDF, nikoli původní soubor XPS nebo jen přejmenovaný soubor.

Pouhá změna přípony z `.xps` na `.pdf` dokument nepřevede.

### Po importu chybí výtisk

Převod XPS mohl selhat nebo jste soubor přeskočili. Importujte poznámkový blok znovu a v dialogu převodu v Butterfly vyberte převedené PDF.

### Část obsahu chybí nebo má jiné formátování

Analyzátor souborů OneNotu nebo model dokumentů Butterfly možná tento objekt zatím nepodporuje. Původní poznámkový blok OneNotu si ponechte a porovnejte ho s výsledkem importu.

## Poděkování

Pro import z OneNotu používá Butterfly rozhraní pro Dart a Flutter založená na [onenote.rs](https://github.com/msiemens/onenote.rs), open source analyzátoru souborů Microsoft OneNotu napsaném v Rustu.

Zvláštní poděkování patří Matthiasu Siemensovi a všem přispěvatelům projektu `onenote.rs` za jejich práci na prozkoumání a implementaci formátů souborů OneNotu.
Bez jejich projektu by přímý import souborů OneNotu do Butterfly nebyl možný.

`onenote.rs` je nezávislý open source projekt. Se společností Microsoft není nijak spojený a nemá její oficiální podporu.
