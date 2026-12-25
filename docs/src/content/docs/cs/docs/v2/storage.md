---
title: Úložiště
sidebar_position: 2
---

V Butterfly můžete ukládat poznámky několika způsoby.
Použijte úložiště zařízení nebo cloudové úložiště (WebDAV).

## Datový adresář {#data-directory}

Datový adresář obsahuje dokumenty, šablony a balíčky.
Na počítači ho najdete v `
/Documents/Linwood/Butterfly`.
Na mobilu je v `getExternalFilesDir(null)/Linwood/Butterfly`.
Změnit ho můžete také v části [Nastavení → Data](../settings/#data-and-connections).

V tomto adresáři najdete složku `Documents`, `Templates` a `Packs`.

Změna **Nastavení → Data → Datový adresář** přesune stávající data aplikace do nového adresáře. Pro přístup k dalším složkám bez změny adresáře přidejte místní připojení.

## Místní připojení {#local}

V nativní aplikaci otevřete **Nastavení → Připojení → Přidat připojení → Místní**.
Zvolte název a základní adresář a vyberte **Vytvořit**. Pro každé úložiště, které chcete procházet, přidejte připojení. Mezi výchozím úložištěm a připojeními přepínejte přes **Zdroje** v zobrazení souborů. V nastavení můžete také vybrat výchozí připojení.

Připojení se základním adresářem `/mnt/data/notes` standardně ukládá poznámky do `/mnt/data/notes/Documents`, šablony do `/mnt/data/notes/Templates` a balíčky do `/mnt/data/notes/Packs`. Adresáře změníte v části **Pokročilé**:

| Adresář dokumentů                                       | Umístění poznámek                         |
| ------------------------------------------------------- | ----------------------------------------- |
| Prázdné                                                 | Dokumenty jsou pro toto připojení vypnuté |
| `Documents` (Výchozí hodnota)        | `/mnt/data/notes/Documents`               |
| `myfolder`                                              | `/mnt/data/notes/myfolder`                |
| `.`                                                     | Přímo v `/mnt/data/notes`                 |
| `/mnt/other/notes` (absolutní cesta) | `/mnt/other/notes`                        |

Stejná pravidla platí pro pole adresářů šablon a balíčků. Prázdné pole vypne tento typ adresáře pro připojení bez vytvoření náhradní složky. Hodnotou `.` uložíte soubory přímo do základní složky.
Pokud základní adresář nevyplníte, musí mít každý povolený adresář absolutní cestu.
Výběr adresáře zpřístupní složku, aniž by importoval či přesunul její soubory. Stávající připojení si zachovají nastavenou strukturu adresářů.

Cesty **v zobrazení souborů** jsou relativní vůči adresáři Documents vybraného zdroje. Například `/myfolder/note.bfly` v připojení s adresářem Documents nastaveným na `/mnt/data/notes` odpovídá na disku cestě `/mnt/data/notes/myfolder/note.bfly`.
V zobrazení souborů ani v adresáři poznámek šablony nezadávejte celou cestu v zařízení.
Cesty v zařízení zadávejte v nastavení adresářů připojení.

### Otevírání a odstraňování připojení

Poznámka otevřená přes připojení uvádí za cestou `@connection_name` pro rozpoznání zdroje. Poznámka `.bfly` nebo `.tbfly` otevřená ze správce souborů používá cestu zařízení a ukládá se do stejného souboru. Název připojení nepotřebuje. Při importu jiných formátů vznikne uložením nová poznámka Butterfly.

Odebráním připojení odstraníte z Butterfly pouze jeho nastavení. Poznámky, šablony a balíčky v připojených složkách se nesmažou ani nepřesunou. Pro přístup k nim přidejte připojení znovu. Po odebrání připojení do něj nelze uložit otevřený dokument. Obnovte připojení nebo poznámku exportujte do jiné složky.

## Web {#web}

Data aplikace jsou uložena ve vašem prohlížeči. Je uložen v místním úložišti.
Otevřete nástroje vývojáře ve vašem prohlížeči a uvidíte data.

## Domácí nástupiště

Aplikace standardně ukládá data do podsložky „Linwood/Butterfly“ ve složce dokumentů. Složka se vytvoří při prvním uložení dat. Tuto složku lze změnit v nastavení.

## Vzdálené úložiště {#remote}

:::note

Tato funkce není dostupná na webu.

:::

Data aplikace můžete ukládat na vzdálený server. To je užitečné, pokud chcete sdílet data s ostatními lidmi nebo pokud máte více počítačů. V současné době je podporován pouze protokol `WebDAV`.

Vzdálený server přidáte vytvořením připojení v části [Nastavení → Připojení](../settings/#data-and-connections).
Přidejte URL vzdáleného serveru a uživatelské jméno a heslo. Poté můžete specifikovat složku, kde jsou data uložena.

Adresu WebDAV najdete v dokumentaci:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (např. `https://nextcloud.example.com/remote.php/dav/files/username/`, nahraďte `username` a `nextcloud.example.com` správnými hodnotami)

### Pokyny pro Nextcloud

#### Jak získat adresu URL

1. Přejděte do části `Soubory`
  ![](@assets/img/webDAV/URLstep1.png)
2. Dole na postranním panelu klikněte na `Nastavení souborů`
  ![](@assets/img/webDAV/URLstep2.png)
3. Přejděte dolů do části `WebDAV` a zkopírujte celou zobrazenou adresu URL
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Přejděte do Butterfly a vložte adresu do pole URL
  ![](@assets/img/webDAV/URLstep5.png)

#### Jak získat heslo a uživatelské jméno

1. Kliknutím na profilovou fotku v rohu otevřete údaje účtu Nextcloud.
2. Pak klikněte na `Nastavení`
  ![](@assets/img/webDAV/Name1.png)
3. Na kartě Zabezpečení přejděte k části `Zařízení a relace`.
4. Zadejte libovolný název aplikace.
   - Například „Připojení Butterfly“ je jasné a snadno rozpoznatelné.
5. Klikněte na `Vytvořit nové heslo aplikace`
  ![](@assets/img/webDAV/Name2.png)
6. Po ověření zkopírujte uživatelské jméno u hesla aplikace a vložte ho do pole uživatelského jména v Butterfly
  ![](@assets/img/webDAV/Name3.png)
7. Nakonec zkopírujte heslo a vložte ho do pole hesla v Butterfly
  ![](@assets/img/webDAV/Name4.png)

#### Dokončení nastavení připojení

Poté klikněte na `Připojit`.

Pokud je vše správně, ve spodní části okna se objeví nová pole.
![Dole v okně se objeví dvě nová pole](@assets/img/webDAV/Directory1.jpg)

Do pole `Název` zadejte libovolný název připojení.

Do pole `Adresář` zadejte, kam má Butterfly ukládat data v cloudu.

Pokud do pole `Adresář` zadáte `ButterflyDocs`, Butterfly uloží všechny soubory do složky `ButterflyDocs` v cloudu.

:::note

- Pro jistotu v názvech složek nepoužívejte zvláštní znaky.
- Pokud složka neexistuje, Butterfly ji vytvoří.
:::

Po zadání názvu složky pro poznámky Butterfly klikněte na `Vytvořit`.

Hotovo. Synchronizace s cloudem by teď měla fungovat. 🎉

### Offline synchronizace {#offline}

Tato funkce umožňuje upravit soubory na vzdálených serverech, když jste v režimu offline.
Otevřete vyskakovací menu v souboru nebo složce a klikněte na "Synchronizovat". Toto stáhne soubor nebo složku a uloží ji lokálně. Synchronizovat celý kořenový adresář, klikněte na zaškrtávací značku v dialogovém okně pro vytvoření nebo klikněte na ovladač v nastavení a klikněte na zaškrtávací značku v sekci Správa záznamů.

Existuje několik omezení:

- Nelze odstranit soubor nebo složku, pokud jste v režimu offline.
- Nemůžete přidávat, upravovat nebo odstraňovat šablony, když jste offline.

## Jiné metody skladování

Pokud jste na nativním zařízení, můžete také synchronizovat adresář aplikace s vaší oblíbenou platformou.
Disk Google má pro Windows [oficiální aplikaci](https://www.google.com/drive/download/), v Obchodě Play najdete i neoficiální aplikace.
V Linuxu můžete také použít vestavěnou podporu vzdáleného úložiště. Nastavte ho jako datový adresář nebo přidejte externí úložiště přes Přidat připojení.

## Podporované typy souborů {#supported-file-types}

Butterfly podporuje import SVG, poznámek Butterfly (.bfly) a nezpracovaných poznámek Butterfly (.tbfly).

Vkládání souborů do dokumentu a vytváření výstupních souborů popisují části [Import](../importing/) a [Export](../exporting/).

### Poznámka Butterfly (.bfly)

Tento formát doporučujeme k ukládání poznámek.

Jde o archiv ZIP s údaji o poznámce, převážně v souborech JSON.
Obsažené soubory JSON nejsou v původní podobě upravené pro snadné čtení.

### Nezabalená poznámka Butterfly (.tbfly)

Soubor doporučujeme pro systémy správy verzí, jako je Git.

Tento soubor **není** archiv ZIP. Má formát _JSON_.
Veškeré údaje o poznámce obsahuje jediný přehledně formátovaný soubor JSON. Načítá se pomaleji než běžná poznámka Butterfly.

### SVG

Tento formát neukládá informace o poznámce!
Butterfly importuje soubor jako jediný obrázek.

Použijte ho _POUZE_ v případě, že se poznámka nemá upravovat v Butterfly.
