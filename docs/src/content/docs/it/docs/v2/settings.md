---
title: Impostazioni
---

Apri le **Impostazioni** con il pulsante a ingranaggio della schermata iniziale o dal menu di Butterfly in un documento. Usa il campo di ricerca per trovare un’impostazione per nome. Molte pagine delle impostazioni permettono di ripristinare i valori predefiniti della sezione.

## Generali e personalizzazione

**Generali** mostra la versione corrente e i collegamenti alle note di rilascio, all’assistenza, al codice sorgente e alle informazioni sul progetto. **Personalizzazione** regola tema, stile, lingua, densità dell’interfaccia, contrasto elevato e, se disponibile, barra del titolo nativa.

Usa **Copia informazioni di sistema** per copiare la versione di Butterfly, i dettagli disponibili sul dispositivo e sul sistema operativo e la RAM rilevata. **Segnala un bug** permette di controllare questi dati e scegliere se includerli nel modulo di GitHub. Il campo **Relevant log output** contiene le informazioni di sistema, l’errore corrente e la traccia dello stack se disponibili, e al massimo tre avvisi o errori degli ultimi cinque minuti. Le voci lunghe vengono abbreviate. Rimuovi i dati privati dall’anteprima prima di aprire GitHub. Il collegamento trasmette i dati inclusi a Linwood e GitHub.

## Comportamenti

Scegli se salvare automaticamente, attendere un intervallo prima del salvataggio, mantenere visibile il pulsante Salva o salvare manualmente. Se scegli il salvataggio automatico ritardato, imposta qui anche il tempo di attesa. Puoi anche scegliere cosa aprire all’avvio e se avviare l’app a schermo intero.

La pagina **Stati del documento** in Comportamenti stabilisce quali impostazioni dell’editor Butterfly ricorda tra una sessione e l’altra. Può ricordare la pagina corrente, la posizione della fotocamera, i blocchi, lo strumento selezionato e lo stato del navigatore, dei livelli e delle aree. Queste preferenze di visualizzazione e modifica sono separate dal contenuto del documento.

L’**inquadratura automatica delle miniature** stabilisce quale parte dell’ultima pagina attiva acquisisce l’opzione **Aggiorna miniatura alla chiusura**. L’opzione predefinita **Intero contenuto della pagina** adatta tutto il contenuto visibile alle dimensioni della miniatura. Scegli **Ultima vista** per acquisire la vista lasciata sullo schermo. Gli aggiornamenti automatici sono attivi nei nuovi documenti. Acquisire una miniatura a mano li disattiva per quel documento.

Le **opzioni di collaborazione** definiscono il comportamento predefinito di barra degli strumenti, pagina, area, cursori e anteprime in tempo reale per le nuove [sessioni di collaborazione](../collaboration/#collaboration-options).

Altre impostazioni di comportamento regolano la navigazione sulla tela, il rendering e il posizionamento dei contenuti importati. Per esempio, **Dividi in pagine** riguarda i contenuti importati su più pagine, mentre **Scala immagine** cambia le dimensioni delle immagini importate.

### Dimensione cache immagine

In **Impostazioni → Comportamenti → Dimensione cache immagine** puoi limitare la memoria che Butterfly dedica alla cache delle immagini **per ogni documento aperto**. Una cache più grande può rendere più fluido lo scorrimento delle note con molte immagini.

Per impostazione predefinita, la modalità **Automatico** sceglie un limite in base alla RAM indicata dal dispositivo. Il valore può essere leggermente inferiore alla capacità dichiarata.

| RAM tipica del dispositivo | RAM rilevata           | Limite automatico per documento |
| -------------------------- | ---------------------- | ------------------------------: |
| 4 GB o meno                | Meno di 5 GiB          |                         128 MiB |
| 6 GB                       | Da 5 a meno di 7 GiB   |                         192 MiB |
| 8 GB                       | Da 7 a meno di 10 GiB  |                         256 MiB |
| 12 GB                      | Da 10 a meno di 14 GiB |                         384 MiB |
| 16 GB o più                | 14 GiB o più           |                         512 MiB |

Se Butterfly non riesce a rilevare la RAM del dispositivo, usa 128 MiB.

Per impostare un limite personalizzato, trascina il cursore o inserisci un valore esatto in MiB. **Intervallo esteso** permette di raggiungere valori più alti con il cursore senza cambiare la selezione corrente al momento dell’attivazione. Scegli **Automatico** per ripristinare il limite consigliato, quindi seleziona **Salva**.

## Input e visualizzazione {#inputs-and-view}

**Dispositivi di input** contiene pagine distinte per mouse, tocco, tastiera e penna digitale. Configura l’attivazione degli strumenti e le azioni del documento, regola la sensibilità e verifica gli eventi di input con il test del puntatore. Per maggiori dettagli, consulta [Scorciatoie](../shortcuts/) e [Supporto per la penna digitale](../stylus-support/).

**Visualizza** regola i controlli dello zoom, il pannello delle proprietà, la posizione e le dimensioni della barra degli strumenti, la barra di navigazione e le anteprime del navigatore. La sezione Home controlla la visualizzazione delle miniature e delle estensioni dei file. Queste impostazioni si applicano a tutti i documenti. La [scheda Fotocamera delle utilità](../utilities/#camera) cambia la vista del documento corrente.

Per i **controlli della fotocamera** puoi scegliere **Temporaneo sul cellulare** (predefinito), **Nascosto**, **Temporaneo** o **Sempre**. I controlli temporanei compaiono quando cambi lo zoom o ruoti la vista e svaniscono dopo cinque secondi di inattività. Rimangono visibili mentre li usi o modifichi un valore. L’opzione Temporaneo sul cellulare mantiene i controlli sempre visibili sugli schermi più grandi. In Visualizza puoi scegliere separatamente posizione, disposizione e visualizzazione della rotazione.

## Dati e connessioni {#data-and-connections}

**Dati** include le opzioni per i backup e la cartella dei dati, la gestione dei modelli e dei pacchetti, l’esportazione dei file e i comandi per importare, esportare o ripristinare le impostazioni. Prima di cambiare cartella dei dati, consulta [Archiviazione](../storage/#data-directory) per sapere dove Butterfly conserva i documenti e le risorse riutilizzabili.

**Connessioni** permette di gestire l’archiviazione esterna sulle piattaforme native supportate. Aggiungi una connessione, scegli quella predefinita o aprine una per gestirla. Consulta [Archiviazione remota](../storage/#remote) per configurare WebDAV e conoscere il funzionamento della sincronizzazione offline. Le connessioni non sono disponibili nell’app web.

## Esperimenti e registri

**Esperimenti** include funzioni facoltative che possono cambiare, come la [collaborazione](../collaboration/). **Registri** fornisce informazioni diagnostiche per analizzare un problema o segnalare un errore.
