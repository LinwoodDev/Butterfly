---
title: Archiviazione
sidebar_position: 2
---

Butterfly offre diversi modi per salvare le note.
Puoi salvarle sul dispositivo o nel cloud (WebDAV).

## Cartella dati {#data-directory}

La cartella dei dati contiene documenti, modelli e pacchetti.
Sul computer si trova in `
/Documents/Linwood/Butterfly`.
Sul cellulare è in `getExternalFilesDir(null)/Linwood/Butterfly`.
Puoi cambiarlo anche in [Impostazioni → Dati](../settings/#data-and-connections).

In questa directory troverai una cartella `Documenti`, `Templates` e `Packs`.

Se modifichi **Impostazioni → Dati → Cartella dei dati**, i dati esistenti dell’app vengono spostati nella nuova cartella. Per esplorare altre cartelle mantenendo questa, aggiungi connessioni locali.

## Connessioni locali {#local}

Nell’app nativa, apri **Impostazioni → Connessioni → Aggiungi connessione → Locale**.
Scegli un nome e una cartella di base, poi seleziona **Crea**. Aggiungi una connessione per ogni posizione di archiviazione che vuoi esplorare. Usa **Origini** nella vista dei file per passare dall’archivio predefinito alle tue connessioni e viceversa. Puoi anche scegliere una connessione predefinita nelle impostazioni.

Per impostazione predefinita, una connessione con cartella di base `/mnt/data/notes` salva le note in `/mnt/data/notes/Documents`, i modelli in `/mnt/data/notes/Templates` e i pacchetti in `/mnt/data/notes/Packs`. Apri **Avanzate** per modificare queste cartelle:

| Percorso documenti                                        | Dove vengono salvate le note                          |
| --------------------------------------------------------- | ----------------------------------------------------- |
| Vuoto                                                     | Cartella Documenti disattivata per questa connessione |
| `Documents` (Predefinito)              | `/mnt/data/notes/Documents`                           |
| `myfolder`                                                | `/mnt/data/notes/myfolder`                            |
| `.`                                                       | Direttamente in `/mnt/data/notes`                     |
| `/mnt/other/notes` (percorso assoluto) | `/mnt/other/notes`                                    |

Le stesse regole si applicano ai campi delle cartelle dei modelli e dei pacchetti. Un campo vuoto disattiva quel tipo di cartella per la connessione senza creare una cartella sostitutiva. Usa `.` per salvare i file direttamente nella cartella di base.
Se lasci vuota la cartella di base, specifica un percorso assoluto per ogni cartella attiva.
La scelta di una cartella ne consente l’accesso senza importare né spostare i file che contiene. Le connessioni esistenti mantengono la struttura delle cartelle configurata.

I percorsi **nella vista dei file** sono relativi alla cartella Documenti dell’origine selezionata. Ad esempio, `/myfolder/note.bfly` in una connessione la cui cartella Documenti è `/mnt/data/notes` corrisponde a `/mnt/data/notes/myfolder/note.bfly` sul disco.
Non inserire il percorso completo del dispositivo nella vista dei file o nel campo della cartella delle note di un modello.
Inserisci i percorsi del dispositivo nelle impostazioni delle cartelle della connessione.

### Aprire e rimuovere connessioni

Per le note aperte da una connessione, dopo il percorso compare `@connection_name` per indicare l’origine. Una nota `.bfly` o `.tbfly` aperta dal gestore dei file del dispositivo usa il proprio percorso sul dispositivo e viene salvata nello stesso file. Non serve un nome di connessione. Se importi altri formati, al salvataggio viene creata una nuova nota di Butterfly.

Quando rimuovi una connessione, viene eliminata solo la relativa configurazione da Butterfly. Le note, i modelli e i pacchetti nelle cartelle collegate non vengono eliminati né spostati. Aggiungi di nuovo la connessione per accedervi. Se rimuovi la connessione di un documento aperto, non potrai più salvarlo tramite quella connessione. Ripristina la connessione o esporta la nota in un’altra cartella.

## Web {#web}

I dati dell'applicazione sono memorizzati nel browser. È conservato in un deposito locale.
Apri gli strumenti di sviluppo nel tuo browser e vedrai i dati.

## Piattaforme native

Per impostazione predefinita l’app salva i dati nella sottocartella «Linwood/Butterfly» di Documenti. La cartella viene creata al primo salvataggio. Questa cartella può essere cambiata nelle impostazioni.

## Archivio remoto {#remote}

:::note

Questa funzione non è disponibile sul web.

:::

Puoi salvare i dati dell’app su un server remoto. Questo è utile se si desidera condividere i dati con altre persone o se si dispone di più computer. Attualmente è supportato solo il protocollo `WebDAV`.

Per aggiungere un server remoto, apri [Impostazioni → Connessioni](../settings/#data-and-connections) e aggiungi una connessione.
Aggiunge l'URL del server remoto e il nome utente e la password. Dopo di che è possibile specificare la cartella in cui vengono memorizzati i dati.

Per trovare l’URL WebDAV consulta la documentazione.

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (esempio: `https://nextcloud.example.com/remote.php/dav/files/username/`, sostituendo `username` e `nextcloud.example.com` con i valori corretti)

### Istruzioni per Nextcloud

#### Come ottenere l’URL

1. Apri `File`.
  ![](@assets/img/webDAV/URLstep1.png)
2. Premi `Impostazioni dei file` in fondo alla barra laterale.
  ![](@assets/img/webDAV/URLstep2.png)
3. Scorri fino alla sezione `WebDAV` e copia l’URL completo.
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Torna in Butterfly e incolla l’indirizzo nel campo URL.
  ![](@assets/img/webDAV/URLstep5.png)

#### Come ottenere password e nome utente

1. Premi la foto del profilo nell’angolo dello schermo per accedere al tuo account Nextcloud.
2. Premi `Impostazioni`.
  ![](@assets/img/webDAV/Name1.png)
3. Nella scheda Sicurezza scorri fino a `Dispositivi e sessioni`.
4. Inserisci il nome che preferisci nel campo del nome dell’app.
   - Un nome come «Connessione Butterfly» consente di riconoscerla facilmente.
5. Premi `Crea nuova password per app`.
  ![](@assets/img/webDAV/Name2.png)
6. Dopo l’autenticazione, copia il nome utente associato alla password dell’app e incollalo nel campo Nome utente di Butterfly.
  ![](@assets/img/webDAV/Name3.png)
7. Infine copia la password e incollala nel campo Password di Butterfly.
  ![](@assets/img/webDAV/Name4.png)

#### Completare la configurazione della connessione

Ora premi `Connetti`.

Se la connessione riesce, in fondo alla finestra compaiono nuovi campi.
![Due nuovi campi in fondo alla finestra](@assets/img/webDAV/Directory1.jpg)

Nel campo `Nome` inserisci il nome che preferisci per questa connessione.

Nel campo `Cartella` indica dove Butterfly deve salvare i file nel cloud.

Se inserisci `ButterflyDocs` nel campo `Cartella`, Butterfly salverà tutti i file nella cartella `ButterflyDocs` del cloud.

:::note

- Per precauzione evita i simboli nei nomi delle cartelle.
- Se la cartella non esiste, Butterfly la crea.
:::

Dopo aver indicato la cartella in cui Butterfly deve salvare le note, premi `Crea`.

La configurazione è completa. Ora la sincronizzazione con il cloud dovrebbe funzionare. 🎉

### Sincronizzazione offline {#offline}

Questa funzione consente di modificare i file su server remoti mentre sei offline.
Aprire il menu a comparsa su un file o una cartella e fare clic su `Sync`. Questo scaricherà il file o la cartella e lo salverà localmente. Per sincronizzare l'intera directory root, fare clic sul segno di spunta nella finestra di dialogo di creazione o fare clic sul remoto nell'impostazione e fare clic sul segno di spunta nella sezione di gestione.

Ci sono alcune limitazioni:

- Non è possibile eliminare un file o una cartella mentre si è offline.
- Non puoi aggiungere, modificare o eliminare i modelli mentre sei offline.

## Altri metodi di stoccaggio

Se sei su un dispositivo nativo puoi anche sincronizzare la directory dell'applicazione con la tua piattaforma preferita.
Google Drive offre un’[app ufficiale](https://www.google.com/drive/download/) per Windows. Sul Play Store si trovano anche app non ufficiali.
Su Linux puoi anche usare l’archiviazione remota del sistema e spostarvi la cartella dei dati, oppure aggiungere una memoria esterna con il pulsante Aggiungi connessione.

## Tipi di file supportati {#supported-file-types}

Butterfly può importare file SVG, note Butterfly (.bfly) e note Butterfly non compresse (.tbfly).

Per inserire file in un documento o generare file di uscita, consulta [Importazione](../importing/) ed [Esportazione](../exporting/).

### Nota Butterfly (.bfly)

È il formato consigliato per salvare le note.

È un archivio ZIP che contiene i dati della nota, soprattutto in file JSON.
Questi file JSON grezzi non sono ottimizzati per la lettura da parte di persone.

### Nota Butterfly non compressa (.tbfly)

Questo formato è consigliato per i sistemi di controllo delle versioni come Git.

Il file è in formato _JSON_, **non** è un archivio ZIP.
Contiene tutte le informazioni sulla nota in un unico file JSON formattato per facilitarne la lettura. Il caricamento richiede più tempo rispetto a una normale nota di Butterfly.

### SVG

Questo tipo di file non salva le informazioni sulla nota!
Durante l’importazione, Butterfly tratta il file come un’unica immagine.

Usa questo formato _SOLO_ se la nota non deve essere modificata in Butterfly.
