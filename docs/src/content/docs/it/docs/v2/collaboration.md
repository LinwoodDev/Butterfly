---
title: Collaborazione
---

:::caution[🧪 Esperimento]

Per usare questa funzione occorre attivare l’opzione sperimentale corrispondente. Per saperne di più, fai clic [qui](/community/nightly#experiments).
Tutto ciò che è descritto in questa sezione può cambiare.

:::

## Introduzione

Butterfly supporta la collaborazione dalla versione beta 2.0. Più persone possono modificare lo stesso file contemporaneamente. È utile per lavorare insieme a un documento.

## Opzioni di collaborazione

Apri **Opzioni di collaborazione** in **Impostazioni → Comportamenti** oppure usa il pulsante a forma di ingranaggio quando avvii o visualizzi una sessione di collaborazione o vi partecipi. Scegli **Salva come predefinite** per usare queste opzioni nelle sessioni future oppure **Salva per questa sessione** per applicarle solo alla connessione corrente.

- **Sincronizza barra degli strumenti** condivide le modifiche alla barra degli strumenti. L’opzione è disattivata per impostazione predefinita.
- **Sincronizza pagina corrente** permette di seguire i cambi di pagina. È disattivata per impostazione predefinita per consentire ai partecipanti di lavorare su pagine diverse. Le modifiche continuano a essere applicate alla pagina in cui sono state apportate.
- **Sincronizza area corrente** permette di seguire i cambi di area se è attiva l’opzione **Sincronizza pagina corrente**. L’opzione è disattivata per impostazione predefinita.
- **Mostra cursori dei collaboratori** e **Mostra anteprime in tempo reale** determinano quali attività degli altri partecipanti vedi nella pagina corrente. Entrambe le opzioni sono attive per impostazione predefinita. Nascondere le anteprime in tempo reale può migliorare le prestazioni sui dispositivi più lenti.

Per sincronizzare la barra degli strumenti, la pagina o l’area, sia il mittente sia il destinatario devono attivare l’opzione corrispondente. Le impostazioni specifiche della sessione scadono alla disconnessione.

## Swamp

Swamp è un protocollo per condividere un documento con altre persone tramite un server remoto. È utile se l’altra persona si trova su una rete diversa. Il server fa solo da intermediario e non può leggere i dati perché sono protetti da crittografia end-to-end.

### Configurare Swamp

Crea un server Swamp dal [sito di Swamp](https://swamp.linwood.dev).
Inserisci l’URL del server nella vista di collaborazione. L’URL deve avere un formato come `wss://example.com` o `ws://example.com`. La versione web accetta solo connessioni sicure. Verifica anche che il server sia raggiungibile da Internet.

Fai clic su `Avvia` per avviare il server. Usa il link ottenuto per condividere il documento. Le altre persone possono incollare il link nella finestra di connessione e fare clic su `Connetti`. In questo modo si connetteranno al server e potranno modificare il documento.

Quando fai clic su **Connetti** o apri un link di invito, Butterfly prova a partecipare come ospite. Se il server richiede l’autenticazione, Butterfly apre una finestra di dialogo in cui inserire il token di accesso.

Per ospitare una sessione potrebbe essere necessario un token che consenta di creare stanze. Per richiedere un token a chi ospita una sessione e consentire l’accesso agli ospiti, configura un’origine di autenticazione e imposta `SWAMP_AUTH_REQUIRE_CONNECTION=false` e `SWAMP_AUTH_REQUIRE_CREATE=true`. Consulta le [impostazioni di autenticazione di Swamp](https://swamp.linwood.dev/docs/v1/setup/#authentication).

Seleziona **Ricorda il token per questo server** per conservare il token in un archivio sicuro dopo aver stabilito la connessione. Butterfly memorizza separatamente i token per ospitare le sessioni e per parteciparvi. Per dimenticare un token, deseleziona la casella la prossima volta che lo usi per connetterti. I link di invito non contengono token di accesso.

## WebSocket

Butterfly usa un server WebSocket ospitato sul tuo computer. Il server deve essere raggiungibile da Internet o dalla rete locale. Il client si connetterà a questo server. Il server sincronizza tutte le modifiche e gli eventi con tutti i client.

### Configurare il server

:::note

La funzione server non è disponibile nella versione web.

:::

Per prima cosa, attiva la funzione sperimentale di collaborazione nelle impostazioni. Poi apri il documento da condividere. Fai clic sul pulsante di condivisione in alto a sinistra, a destra del titolo. Si aprirà una finestra di dialogo. Fai clic su `Avvia server`.

Per impostazione predefinita il server è in ascolto sulla porta `28005` di tutte le interfacce. Puoi modificarlo nella finestra di dialogo. Assicurati che il client possa raggiungere il server.
Sulla rete locale dovrebbe funzionare senza ulteriori configurazioni. Per accedere al server da Internet, configura l’inoltro della porta sul router. Trovi maggiori informazioni [qui](https://en.wikipedia.org/wiki/Port_forwarding/).

Se non puoi inoltrare la porta, puoi usare un servizio come [ngrok](https://ngrok.com/). In questo modo crei un tunnel verso il server locale. È utile per condividere il documento con altre persone.

Con ngrok il comando sarebbe simile al seguente.

```bash
ngrok http 28005
```

### Connettersi al server

Ora devi connetterti al server. Vai alla pagina iniziale e premi il pulsante più, come per creare un documento. Vedrai la nuova voce di menu `Connetti`.

Selezionala per aprire una finestra di dialogo. Inserisci qui l’URL di connessione.
Se sei nella stessa rete, puoi usare l’indirizzo IP locale del computer che ospita il server.
L’URL deve avere questo formato: `ws://{ip}:28005`. Sostituisci `{ip}` con l’indirizzo IP del computer. Per trovare l’indirizzo IP usa il comando `ipconfig` su Windows o `ifconfig` su Linux. Su Android trovi l’indirizzo IP nelle impostazioni Wi-Fi.

Se ti trovi su un’altra rete, usa l’indirizzo IP pubblico del computer. Per trovarlo cerca `qual è il mio IP` nel motore di ricerca che preferisci. L’URL ha lo stesso formato di prima, ma con l’indirizzo IP pubblico.

Se usi ngrok, la configurazione è leggermente diversa. Sostituisci `https` con `wss` e aggiungi la porta `:28005` alla fine. L’URL deve avere questo formato: `wss://{random}:28005`. Sostituisci la parte casuale con quella fornita da ngrok.
