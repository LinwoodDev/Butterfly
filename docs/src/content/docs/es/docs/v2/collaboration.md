---
title: Colaboración
---

:::caution[🧪 Experimento]

Para usar esta función hay que activar la opción experimental correspondiente. Más información [aquí](/community/nightly#experiments).
Todo lo descrito en esta sección está sujeto a cambios.

:::

## Introducción

Butterfly admite la colaboración desde la versión beta 2.0. Varias personas pueden editar el mismo archivo al mismo tiempo. Esto resulta útil para trabajar en equipo en un documento.

## Opciones de colaboración

Abre **Opciones de colaboración** en **Ajustes → Comportamientos** o usa el botón del engranaje al iniciar, consultar o unirte a una sesión de colaboración. Elige **Guardar como predeterminado** para usar estos ajustes en futuras sesiones o **Guardar para esta sesión** para aplicarlos solo a la conexión actual.

- **Sincronizar barra de herramientas** comparte los cambios en la barra de herramientas. Esta opción está desactivada de forma predeterminada.
- **Sincronizar página actual** permite seguir los cambios de página. Está desactivada de forma predeterminada para que los participantes puedan trabajar en distintas páginas. Los cambios se siguen aplicando a la página en la que se hicieron.
- **Sincronizar área actual** permite seguir los cambios de área si está activada la opción **Sincronizar página actual**. Esta opción está desactivada de forma predeterminada.
- **Mostrar cursores de colaboradores** y **Mostrar vistas previas en directo** controlan qué actividad de los demás participantes ves en la página actual. Ambas opciones están activadas de forma predeterminada. Ocultar las vistas previas en directo puede mejorar el rendimiento en dispositivos más lentos.

Para sincronizar la barra de herramientas, la página o el área, tanto el emisor como el receptor deben activar la opción correspondiente. Los ajustes específicos de la sesión dejan de aplicarse al desconectarte.

## Swamp

Swamp es un protocolo que permite compartir un documento con otras personas mediante un servidor remoto. Es útil si la otra persona está en otra red. El servidor solo actúa como intermediario y no puede leer los datos porque se cifran de extremo a extremo.

### Configurar Swamp

Crea un servidor Swamp en el [sitio web de Swamp](https://swamp.linwood.dev).
Introduce la URL del servidor en la vista de colaboración. La URL debe tener un formato como `wss://example.com` o `ws://example.com`. La versión web solo admite conexiones seguras. Asegúrate también de que el servidor sea accesible desde internet.

Pulsa `Iniciar` para arrancar el servidor. Usa el enlace proporcionado para compartir el documento. Las demás personas pueden pegar el enlace en el cuadro de conexión y pulsar `Conectar`. Así se conectarán al servidor y podrán editar el documento.

Al hacer clic en **Conectar** o abrir un enlace de invitación, Butterfly intenta entrar como invitado. Si el servidor requiere autenticación, Butterfly abre un cuadro de diálogo para que introduzcas tu token de acceso.

Para alojar una sesión, puede ser necesario un token con permiso para crear salas. Para exigir un token al anfitrión y permitir que entren invitados, configura una fuente de autenticación y establece `SWAMP_AUTH_REQUIRE_CONNECTION=false` y `SWAMP_AUTH_REQUIRE_CREATE=true`. Consulta los [ajustes de autenticación de Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Marca **Recordar token para este servidor** para guardar el token en el almacenamiento seguro una vez establecida la conexión. Butterfly guarda por separado los tokens para alojar sesiones y para unirse a ellas. Para olvidar un token, desmarca la casilla la próxima vez que lo uses para conectarte. Los enlaces de invitación no incluyen tokens de acceso.

## WebSocket

Butterfly usa un servidor WebSocket alojado en tu ordenador. El servidor debe ser accesible desde internet o desde tu red local. El cliente se conectará a este servidor. El servidor sincroniza todos los cambios y eventos con todos los clientes.

### Configurar el servidor

:::note

La función de servidor no está disponible en la versión web.

:::

Primero, activa la función experimental de colaboración en los ajustes. A continuación, abre el documento que quieras compartir. Pulsa el botón de compartir en la esquina superior izquierda, a la derecha del título. Se abrirá un cuadro de diálogo. Haz clic en `Iniciar servidor`.

Por defecto, el servidor escucha en el puerto `28005` de todas las interfaces. Puedes cambiarlo en el cuadro de diálogo. Asegúrate de que el cliente pueda acceder al servidor.
En la red local debería funcionar sin ajustes adicionales. Para acceder al servidor desde internet, configura el reenvío del puerto en el router. Encontrarás más información [aquí](https://en.wikipedia.org/wiki/Port_forwarding/).

Si no puedes redirigir el puerto, puedes usar un servicio como [ngrok](https://ngrok.com/). Esto creará un túnel hasta tu servidor local. Así podrás compartir el documento con otras personas.

Con ngrok, el comando tendría este aspecto.

```bash
ngrok http 28005
```

### Conectarse al servidor

Ahora debes conectarte al servidor. Ve a la página de inicio y pulsa el botón más, igual que para crear un documento. Verás una nueva opción de menú llamada `Conectar`.

Haz clic en ella para abrir un cuadro de diálogo. Introduce aquí la URL de conexión.
Si estás en la misma red, puedes usar la IP local del ordenador que ejecuta el servidor.
La URL debe tener este formato: `ws://{ip}:28005`. Sustituye `{ip}` por la IP del ordenador. Para averiguar la IP, usa el comando `ipconfig` en Windows o `ifconfig` en Linux. En Android, encontrarás la IP en los ajustes de Wi-Fi.

Si estás en otra red, usa la IP pública del ordenador. Para averiguarla, busca `cuál es mi IP` en tu buscador preferido. La URL debe seguir el formato anterior, pero con la IP pública.

Si usas ngrok, la configuración cambia un poco. Sustituye `https` por `wss` y añade el puerto `:28005` al final. La URL debe tener este formato: `wss://{random}:28005`. Sustituye la parte aleatoria por la que proporciona ngrok.
