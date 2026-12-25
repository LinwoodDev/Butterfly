---
title: Spolupráce
---

:::caution[🧪 Experiment]

Funkci je třeba zapnout v experimentálních nastaveních. Více se dozvíte [zde](/community/nightly#experiments).
Vše v této části se může změnit.

:::

## Úvod

Od verze 2.0 beta podporuje Butterfly spolupráci. Stejný soubor tak může upravovat několik lidí současně. To se hodí při společné práci na dokumentu.

## Možnosti spolupráce

Otevřete **Možnosti spolupráce** v **Nastavení → Chování** nebo použijte ozubené kolo při zahájení, připojení či zobrazení relace. Volbou **Uložit jako výchozí** použijete nastavení i příště, volbou **Uložit pro tuto relaci** jen pro aktuální připojení.

- **Synchronizovat lištu nástrojů** sdílí změny lišty. Ve výchozím stavu je volba vypnutá.
- **Synchronizovat aktuální stránku** sleduje přechody mezi stránkami. Volba je standardně vypnutá, aby účastníci mohli pracovat na různých stránkách. Změny se vždy projeví na stránce, kde byly provedeny.
- **Synchronizovat aktuální oblast** sleduje změny oblasti při zapnuté volbě **Synchronizovat aktuální stránku**. Ve výchozím stavu je volba vypnutá.
- **Zobrazit kurzory spolupracovníků** a **Zobrazit živé náhledy** určují, jakou aktivitu ostatních uvidíte na aktuální stránce. Obě volby jsou standardně zapnuté. Skrytí živých náhledů může zlepšit výkon pomalejších zařízení.

Synchronizaci lišty, stránky či oblasti musí zapnout odesílatel i příjemce. Nastavení relace přestane platit po odpojení.

## Swamp

Swamp je protokol pro sdílení dokumentu s ostatními přes vzdálený server. To se hodí, pokud druhá osoba není ve stejné síti. Server pouze zprostředkovává spojení. Díky koncovému šifrování všech dat je nemůže číst.

### Nastavení Swamp

Vytvořte server Swamp na [webu Swamp](https://swamp.linwood.dev).
V zobrazení spolupráce zadejte adresu URL serveru. Adresa má mít tvar `wss://example.com` nebo `ws://example.com`. Webová verze povoluje pouze zabezpečená připojení. Ověřte také dostupnost serveru z internetu.

Server spustíte kliknutím na `Spustit`. Pomocí získaného odkazu sdílejte dokument s ostatními. Stačí, když odkaz zadají v okně připojení a kliknou na `Připojit`. Připojí se k serveru a budou moci upravovat dokument.

Po kliknutí na **Připojit** nebo otevření pozvánky se Butterfly zkusí připojit jako host. Pokud server vyžaduje ověření, Butterfly otevře okno pro zadání přístupového tokenu.

Hostování může vyžadovat token s oprávněním vytvářet místnosti. Chcete-li vyžadovat token od pořadatele a umožnit přístup hostům, nastavte zdroj ověřování a hodnoty `SWAMP_AUTH_REQUIRE_CONNECTION=false` a `SWAMP_AUTH_REQUIRE_CREATE=true`. Viz [nastavení ověřování Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Volbou **Zapamatovat token pro tento server** uložíte token po úspěšném připojení do bezpečného úložiště. Butterfly ukládá tokeny pro hostování a připojení zvlášť. Token zapomenete zrušením zaškrtnutí při příštím připojení s tímto tokenem. Zvací odkazy neobsahují přístupové tokeny.

## WebSocket

Butterfly používá server WebSocket spuštěný na vašem počítači. Server musí být dostupný z internetu nebo z místní sítě. Klient se připojí k tomuto serveru. Server synchronizuje všechny změny a události se všemi klienty.

### Nastavení serveru

:::note

Ve webové verzi není funkce serveru dostupná.

:::

Nejprve v nastavení zapněte experimentální funkci spolupráce. Pak otevřete dokument, který chcete sdílet. V levém horním rohu klikněte na tlačítko sdílení vpravo od názvu. Otevře se dialogové okno. Klikněte na `Spustit server`.

Ve výchozím nastavení server naslouchá na portu `28005` na všech rozhraních. V dialogovém okně to můžete změnit. Ověřte, že se klient může k serveru připojit.
V místní síti by to mělo fungovat bez dalšího nastavení. Pro přístup z internetu nastavte na směrovači přesměrování portu. Více se dozvíte [zde](https://en.wikipedia.org/wiki/Port_forwarding/).

Pokud port nelze přesměrovat, můžete využít službu jako [ngrok](https://ngrok.com/). Tím vytvoříte tunel k místnímu serveru. To usnadní sdílení dokumentu s ostatními.

Pro ngrok by příkaz vypadal takto:

```bash
ngrok http 28005
```

### Připojení k serveru

Nyní se připojte k serveru. Na úvodní stránce klikněte na tlačítko plus jako při vytváření dokumentu. V nabídce uvidíte novou položku `Připojit`.

Kliknutím na ni otevřete dialogové okno. Sem zadejte adresu URL připojení.
Jste-li ve stejné síti, použijte místní IP adresu počítače se serverem.
Adresa má mít tvar `ws://{ip}:28005`. Místo `{ip}` zadejte IP adresu počítače. IP adresu zjistíte příkazem `ipconfig` ve Windows nebo `ifconfig` v Linuxu. V Androidu najdete IP adresu v nastavení Wi-Fi.

Pokud nejste ve stejné síti, použijte veřejnou IP adresu počítače. Ve svém vyhledávači zadejte `jaká je moje IP adresa`. Použijte výše uvedený formát adresy s veřejnou IP adresou.

Při použití ngrok se nastavení trochu liší. Nahraďte `https` za `wss` a na konec přidejte port `:28005`. Adresa má mít tvar `wss://{random}:28005`. Náhodnou část nahraďte hodnotou od ngrok.
