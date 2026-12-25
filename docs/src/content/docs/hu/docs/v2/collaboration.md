---
title: Együttműködés
---

:::caution[🧪 Kísérlet]

A funkciót a kísérleti beállítások között kapcsolhatja be. További részletek [itt](/community/nightly#experiments).
Az itt leírtak még változhatnak.

:::

## Bevezetés

A Butterfly a 2.0-s bétaverzió óta támogatja az együttműködést. Így egyszerre többen is szerkeszthetik ugyanazt a fájlt. Ez akkor hasznos, ha közösen szeretnének dolgozni egy dokumentumon.

## Együttműködési beállítások

Nyissa meg az **Együttműködési beállításokat** a **Beállítások → Viselkedés** menüből, vagy használja a fogaskerék gombot egy munkamenet indításakor, megtekintésekor vagy csatlakozáskor. A **Mentés alapértelmezettként** a későbbi munkamenetekre is érvényesíti a beállításokat, a **Mentés erre a munkamenetre** csak az aktuális kapcsolatra.

- Az **Eszköztár szinkronizálása** megosztja az eszköztár módosításait. Alapértelmezés szerint ki van kapcsolva.
- Az **Aktuális oldal szinkronizálása** követi az oldalváltásokat. Alapértelmezés szerint ki van kapcsolva, így a résztvevők különböző oldalakon dolgozhatnak. A módosítások továbbra is arra az oldalra kerülnek, ahol elvégezték őket.
- Az **Aktuális terület szinkronizálása** követi a területváltásokat, ha az **Aktuális oldal szinkronizálása** be van kapcsolva. Alapértelmezés szerint ki van kapcsolva.
- A **Közreműködők kurzorainak megjelenítése** és az **Élő előnézetek megjelenítése** szabályozza, mit lát a többiek tevékenységéből az aktuális oldalon. Alapértelmezés szerint mindkét beállítás be van kapcsolva. Az élő előnézetek elrejtése javíthatja a teljesítményt lassabb eszközökön.

Az eszköztár, az oldal és a terület szinkronizálásához a küldőnek és a fogadónak is be kell kapcsolnia a megfelelő beállítást. A munkamenetre megadott beállítások a kapcsolat bontásakor érvényüket vesztik.

## Swamp

A Swamp protokoll segítségével távoli szerveren keresztül oszthatja meg dokumentumát másokkal. Ez akkor hasznos, ha a másik fél eltérő hálózathoz csatlakozik. A szerver csak közvetíti a kapcsolatot, és a végpontok közötti titkosításnak köszönhetően nem tudja elolvasni az adatokat.

### A Swamp beállítása

Hozzon létre egy Swamp-szervert a [Swamp webhelyén](https://swamp.linwood.dev).
Most adja meg a szerver URL-címét az együttműködési nézetben. Az URL-cím például így néz ki: `wss://example.com` vagy `ws://example.com`. A webes verzióban csak biztonságos kapcsolatok engedélyezettek. Győződjön meg arról is, hogy a szerver elérhető az internetről.

Most a `Start` gombra kattintva elindíthatja a szervert. A kapott hivatkozással másokkal is megoszthatja a dokumentumot. Nekik csak be kell írniuk a hivatkozást a csatlakozási párbeszédpanelen, majd a `Connect` gombra kell kattintaniuk. Ezzel csatlakoznak a szerverhez, és szerkeszthetik a dokumentumot.

A **Csatlakozás** gombra kattintva vagy meghívóhivatkozást megnyitva a Butterfly vendégként próbál csatlakozni. Ha a szerver hitelesítést kér, a Butterfly megnyit egy párbeszédpanelt a hozzáférési token megadásához.

A munkamenet indításához szobák létrehozására jogosító tokenre lehet szükség. Ha a munkamenet indításához tokent szeretne kérni, de vendégek csatlakozását is engedélyezné, állítson be hitelesítési forrást, és adja meg a következő értékeket: `SWAMP_AUTH_REQUIRE_CONNECTION=false` és `SWAMP_AUTH_REQUIRE_CREATE=true`. Lásd a [Swamp hitelesítési beállításait](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Ha sikeres csatlakozás után biztonságos tárban szeretné megőrizni a tokent, válassza a **Token megjegyzése ehhez a szerverhez** lehetőséget. A Butterfly külön tárolja az indításhoz és a csatlakozáshoz használt tokeneket. Egy token elfelejtéséhez a következő használatakor törölje a jelölést a jelölőnégyzetből. A meghívóhivatkozások nem tartalmaznak hozzáférési tokent.

## WebSocket

A Butterfly az Ön számítógépén futó WebSocket-szervert használ. A szervernek az internetről vagy a helyi hálózatról elérhetőnek kell lennie. A kliens ehhez a szerverhez csatlakozik. A szerver minden módosítást és eseményt szinkronizál az összes klienssel.

### A kiszolgáló beállítása

:::note

A webes verzióban nem indítható ilyen szerver.

:::

Először engedélyezze a kísérleti együttműködési funkciót a beállításokban. Ezután nyissa meg a megosztani kívánt dokumentumot. Kattintson a bal felső sarokban, a címtől jobbra található megosztás gombra. Ekkor megnyílik egy párbeszédpanel. Kattintson a `Start server` gombra.

Alapértelmezés szerint a szerver az összes hálózati csatolón a `28005` számú porton figyel. Ezt a párbeszédpanelen módosíthatja. Győződjön meg róla, hogy a kliens eléri a szervert.
Helyi hálózaton ennek külön beállítás nélkül működnie kell. Ha az internetről is el szeretné érni a szervert, állítson be porttovábbítást az útválasztón. Erről [itt](https://en.wikipedia.org/wiki/Port_forwarding/) olvashat bővebben.

Ha nincs lehetősége porttovábbításra, használhat például [ngrok](https://ngrok.com/) szolgáltatást. Ez alagutat hoz létre a helyi szerverhez. Ez akkor hasznos, ha másokkal is meg szeretné osztani a dokumentumot.

Az ngrok esetében a parancs így néz ki:

```bash
ngrok http 28005
```

### Csatlakozás a kiszolgálóhoz

Most csatlakoznia kell a szerverhez. Ehhez lépjen a kezdőlapra, és kattintson a plusz gombra, mintha új dokumentumot hozna létre. Itt megjelenik egy új, `Connect` nevű menüpont.

Kattintson rá a párbeszédpanel megnyitásához. Itt adja meg a kapcsolat URL-címét.
Ha ugyanazon a hálózaton vannak, használhatja a szervert futtató számítógép helyi IP-címét.
Az URL-cím így néz ki: `ws://{ip}:28005`. Az `{ip}` helyére írja be a számítógép IP-címét. Az IP-címet Windowson az `ipconfig`, Linuxon az `ifconfig` paranccsal kérdezheti le. Androidon a Wi-Fi-beállításokban találja az IP-címet.

Ha különböző hálózaton vannak, a számítógép nyilvános IP-címét kell használnia. Ezt úgy tudhatja meg, hogy rákeres a `what is my IP` kifejezésre a kedvenc keresőjében. Az URL-cím a fentihez hasonló, de a nyilvános IP-címet tartalmazza.

Ha ngrokot használ, a beállítás kissé eltér. A `https` helyére írja be a `wss` értéket, a cím végére pedig a `:28005` portot. Az URL-cím így néz ki: `wss://{random}:28005`. A véletlenszerű részt cserélje az ngrok által megadott értékre.
