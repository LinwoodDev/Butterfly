---
title: Col·laboració
---

:::caution[🧪 Experiment]

Per fer servir aquesta funció, cal activar l’experiment corresponent. Més informació [aquí](/community/nightly#experiments).
Tot el que es descriu en aquesta secció pot canviar.

:::

## Introducció

Butterfly permet col·laborar des de la versió beta 2.0. Això vol dir que diverses persones podeu editar el mateix fitxer alhora. És útil per treballar conjuntament en un document.

## Opcions de col·laboració

Obre **Opcions de col·laboració** des de **Configuració → Comportament** o prem l’engranatge quan iniciïs una sessió de col·laboració, t’hi uneixis o la consultis. Tria **Desa com a valors predeterminats** per aplicar les opcions en sessions futures o **Desa per a aquesta sessió** per canviar-les només per a la connexió actual.

- **Sincronitza la barra d’eines** comparteix els canvis de la barra d’eines. Per defecte està desactivada.
- **Sincronitza la pàgina actual** permet seguir els canvis de pàgina. Per defecte està desactivada perquè els participants puguin treballar en pàgines diferents. Els canvis sempre s’apliquen a la pàgina on s’han fet.
- **Sincronitza l’àrea actual** permet seguir els canvis d’àrea si s’ha activat **Sincronitza la pàgina actual**. Per defecte està desactivada.
- **Mostra els cursors dels col·laboradors** i **Mostra les previsualitzacions en directe** determinen quina activitat dels altres participants veus a la pàgina actual. Totes dues estan activades per defecte. Amagar les previsualitzacions en directe pot millorar el rendiment als dispositius més lents.

Per sincronitzar la barra d’eines, la pàgina o l’àrea, tant qui envia els canvis com qui els rep han d’activar l’opció corresponent. Els ajustos específics de la sessió deixen d’aplicar-se quan et desconnectes.

## Swamp

Swamp és un protocol que et permet compartir el document amb altres persones mitjançant un servidor remot. És útil si l’altra persona no és a la mateixa xarxa que tu. El servidor només fa d’intermediari de la connexió i no pot llegir les dades perquè es xifren d’extrem a extrem.

### Configura Swamp

Crea un servidor de Swamp des del [lloc web de Swamp](https://swamp.linwood.dev).
Ara introdueix l’URL del servidor a la vista de col·laboració. L’URL ha de tenir aquest format: `wss://example.com` o `ws://example.com`. Tingues en compte que la versió web només admet connexions segures. Assegura’t també que es pugui accedir al servidor des d’internet.

Ara només cal que facis clic a `Start` per iniciar el servidor. Pots compartir el document amb altres persones mitjançant l’enllaç que obtindràs. Només cal que introdueixin l’enllaç al quadre de diàleg de connexió i facin clic a `Connect`. Així es connectaran al servidor i podran editar el document.

Butterfly prova d’entrar com a convidat quan fas clic a **Connecta** o obres un enllaç d’invitació. Si el servidor requereix autenticació, Butterfly obre un quadre de diàleg per demanar-te el testimoni d’accés.

Per allotjar una sessió pot caldre un testimoni amb permís per crear sales. Per exigir un testimoni a qui allotja la sessió i permetre que s’hi uneixin convidats, configura una font d’autenticació i estableix `SWAMP_AUTH_REQUIRE_CONNECTION=false` i `SWAMP_AUTH_REQUIRE_CREATE=true`. Consulta la [configuració de l’autenticació de Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Activa **Recorda el testimoni per a aquest servidor** per desar-lo de manera segura quan s’hagi establert la connexió. Butterfly recorda per separat els testimonis per allotjar sessions i per unir-s’hi. Per oblidar un testimoni, desmarca la casella la pròxima vegada que el facis servir per connectar-te. Els enllaços d’invitació no inclouen testimonis d’accés.

## WebSocket

Butterfly fa servir un servidor WebSocket que s’executarà al teu ordinador. Cal poder accedir a aquest servidor des d’internet o des de la xarxa local. El client es connectarà a aquest servidor. El servidor sincronitza tots els canvis i esdeveniments amb tots els clients.

### Configura el servidor

:::note

La funció de servidor no està disponible a la versió web.

:::

Primer, activa l’experiment de col·laboració a la configuració. Després, obre el document que vulguis compartir. Fes clic al botó de compartir de la cantonada superior esquerra, a la dreta del títol. S’obrirà un quadre de diàleg. Fes clic a `Start server`.

Per defecte, el servidor escolta al port `28005` de totes les interfícies. Ho pots canviar al quadre de diàleg. Assegura’t que el client pugui accedir al servidor.
A la xarxa local hauria de funcionar sense haver de configurar res. Per accedir al servidor des d’internet, cal redirigir el port a l’encaminador. En trobaràs més informació [aquí](https://en.wikipedia.org/wiki/Port_forwarding/).

Si no pots redirigir el port, pots fer servir un servei com ara [ngrok](https://ngrok.com/). Així es crearà un túnel cap al servidor local. És útil per compartir el document amb altres persones.

En el cas d’ngrok, l’ordre seria aquesta:

```bash
ngrok http 28005
```

### Connecta’t al servidor

Ara cal connectar-se al servidor. Ves a la pàgina d’inici i prem el botó amb el signe més com si volguessis crear un document. Hi veuràs una opció de menú nova anomenada `Connect`.

Fes-hi clic per obrir un quadre de diàleg. Introdueix aquí l’URL de connexió.
Si sou a la mateixa xarxa, pots fer servir l’adreça IP local de l’ordinador on s’executa el servidor.
L’URL ha de tenir aquest format: `ws://{ip}:28005`. Substitueix `{ip}` per l’adreça IP de l’ordinador. Pots esbrinar l’adreça IP amb l’ordre `ipconfig` al Windows o `ifconfig` al Linux. A l’Android trobaràs l’adreça IP a la configuració de la Wi-Fi.

Si sou en xarxes diferents, cal fer servir l’adreça IP pública de l’ordinador. La pots trobar cercant `what is my IP` al teu cercador preferit. L’URL ha de tenir el mateix format que l’anterior, però amb l’adreça IP pública.

Si fas servir ngrok, la configuració és una mica diferent. Substitueix `https` per `wss` i afegeix el port `:28005` al final. L’URL ha de tenir aquest format: `wss://{random}:28005`. Substitueix la part aleatòria per la que et doni ngrok.
