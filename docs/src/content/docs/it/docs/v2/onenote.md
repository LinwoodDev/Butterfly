---
title: Importare da Microsoft OneNote
---

:::note
Questa funzione è disponibile da Butterfly 2.6.0-beta.1 in poi.
:::

Butterfly può convertire sezioni e blocchi appunti di Microsoft OneNote salvati come pacchetti in documenti Butterfly.

## Tipi di file supportati

Butterfly supporta i seguenti formati di OneNote.

- `.one` — una singola sezione di OneNote
- `.onepkg` — un blocco appunti di OneNote in un pacchetto con più sezioni e gruppi di sezioni

Per trasferire un intero blocco appunti, il formato `.onepkg` è di solito il più comodo. Usa `.one` per trasferire una sola sezione.

Per ora Butterfly non importa direttamente i singoli file `.onetoc2` o gli archivi ZIP scaricati da OneNote per il web.

:::note
Conserva i file originali di OneNote finché non hai verificato il documento importato.
L’importazione comporta una conversione e alcune funzioni di OneNote non si possono riprodurre esattamente in Butterfly.
:::

## Esportare dall’app desktop di OneNote

Le istruzioni seguenti si applicano all’app desktop OneNote per Windows inclusa in Microsoft 365 e nelle versioni desktop recenti di Microsoft Office.

Prima di esportare, attendi che OneNote finisca di sincronizzare il blocco appunti. È particolarmente importante per i blocchi appunti salvati in OneDrive o SharePoint.

### Esportare un intero blocco appunti

1. Apri il blocco appunti nell’app desktop di OneNote.
2. Seleziona **File** in alto a sinistra.
3. Seleziona **Esporta**.
4. In **Esporta elemento corrente**, scegli **Blocco appunti**.
5. In **Seleziona formato**, scegli **Pacchetto OneNote (`*.onepkg`)**.
6. Seleziona **Esporta**.
7. Scegli una cartella locale e assegna un nome al file da esportare.
8. Seleziona **Salva**.

Ora puoi importare in Butterfly il file `.onepkg` ottenuto.

Il pacchetto contiene le sezioni e i gruppi di sezioni del blocco appunti. Butterfly usa questa struttura per assegnare i nomi alle pagine importate e organizzarle.

:::note
I formati disponibili possono variare a seconda della versione di OneNote. Se non compare **Pacchetto OneNote (`*.onepkg`)**, esporta le singole sezioni come file `.one` seguendo le istruzioni riportate di seguito.
:::

### Esportare una singola sezione

1. Apri il blocco appunti nell’app desktop di OneNote.

2. Seleziona la sezione da esportare.

3. Seleziona **File**.

4. Seleziona **Esporta**.

5. In **Esporta elemento corrente**, scegli **Sezione**.

6. In **Seleziona formato**, scegli **Sezione OneNote (`*.one`)**.

   A seconda della versione di OneNote, l’opzione può chiamarsi **Sezione OneNote 2010–2016 (`*.one`)**.

7. Seleziona **Esporta**.

8. Scegli una cartella locale e assegna un nome alla sezione.

9. Seleziona **Salva**.

Ripeti i passaggi per ogni sezione che vuoi trasferire in Butterfly.

L’esportazione delle singole sezioni non conserva l’intera gerarchia del blocco appunti in un solo file. Ogni file `.one` viene importato separatamente.

### Evita il PDF per l’importazione da OneNote

OneNote offre anche formati di esportazione come PDF e XPS. Questi formati conservano l’aspetto delle pagine senza la struttura originale di OneNote.

Scegli `.one` o `.onepkg` per consentire a Butterfly di convertire contenuti modificabili come testo, scrittura a mano, immagini, tabelle e allegati.

Importa un PDF solo se ti basta una riproduzione visiva non modificabile delle pagine di OneNote.

## Scaricare un blocco appunti da OneNote per il web

Microsoft consente anche di scaricare un blocco appunti tramite OneNote per il web.

Al momento il metodo funziona solo per i blocchi appunti salvati in un account OneDrive personale. Non è disponibile per gli account OneDrive aziendali o degli istituti di istruzione né per SharePoint.

1. Apri OneNote per il web in un browser.
2. Individua il blocco appunti nell’elenco.
3. Fai clic con il pulsante destro del mouse sul blocco appunti.
4. Seleziona **Esporta blocco appunti**.
5. Conferma l’esportazione.
6. Attendi il completamento del download.
7. Estrai il contenuto dell’archivio ZIP scaricato.

Il blocco appunti estratto contiene di solito un file `.one` per sezione e un file di indice `.onetoc2`.

Butterfly non può ancora importare direttamente l’archivio ZIP scaricato o il file `.onetoc2`. Importa i file di sezione `.one` uno alla volta.

Per importare l’intero blocco appunti conservando meglio la gerarchia, preferisci l’esportazione `.onepkg` dall’app desktop per Windows, se disponibile.

## Importare il file in Butterfly

1. Apri Butterfly.
2. Apri un documento Butterfly esistente o creane uno nuovo.
3. Apri la finestra **Aggiungi**.
4. Seleziona **OneNote**.
5. Scegli il file `.one` o `.onepkg` esportato.
6. Attendi che Butterfly legga e converta il file.
7. Se compaiono finestre relative alle stampe XPS incorporate, segui le istruzioni.
8. Controlla le pagine importate.

Un file `.one` corrisponde a una sezione. Un file `.onepkg` può contenere più sezioni e gruppi di sezioni.

Butterfly crea una pagina per ogni pagina OneNote supportata e cerca di conservare i contenuti seguenti.

- Testo e formattazione di base
- Scrittura a mano e tratti di inchiostro
- Immagini
- Tabelle
- File allegati
- Pagine di documenti stampati i cui dati XPS si possono convertire in PDF

I nomi delle sezioni e dei gruppi di sezioni entrano a far parte dei percorsi delle pagine importate in Butterfly.

## Limiti dell’importazione

OneNote e Butterfly utilizzano modelli di documento diversi. L’importazione non garantisce quindi una copia di ogni pagina identica al pixel o interamente modificabile.

Dopo l’importazione, controlla soprattutto gli aspetti seguenti.

- Posizione del testo e interruzioni di riga
- Caratteri non installati sul dispositivo in uso
- Formattazione complessa
- Tabelle e contenuti annidati
- Equazioni e oggetti OneNote poco comuni
- File incorporati
- Sfondi delle pagine
- Documenti stampati
- Collegamenti interni tra pagine di OneNote
- Sezioni protette da password o cifrate

Gli oggetti OneNote sconosciuti o non supportati potrebbero essere omessi. Il documento o la pagina importata potrebbero includere anche avvisi del parser.

L’importazione di blocchi appunti di grandi dimensioni può richiedere tempo. I blocchi ricchi di immagini, allegati o stampe richiedono anche più memoria e spazio su disco.

## Documenti stampati e file XPS

OneNote può salvare le stampe inserite come file XPS. Butterfly visualizza queste stampe come elementi PDF, quindi deve prima convertire i dati XPS in PDF.

### Conversione automatica

Nelle app desktop native, Butterfly prova innanzitutto a eseguire il comando seguente.

```text
xpstopdf
```

La conversione automatica funziona solo se `xpstopdf` è installato e accessibile tramite la variabile di sistema `PATH`.

Se il comando non è disponibile o la conversione non riesce, Butterfly apre la finestra di conversione manuale.

La versione web di Butterfly non offre la conversione automatica dei file XPS.

### Conversione manuale

Quando Butterfly chiede di convertire manualmente una stampa XPS, procedi così.

1. Seleziona **Convert manually** (Converti manualmente).
2. Seleziona **Export XPS** (Esporta XPS).
3. Salva il file `.xps` esportato in una posizione facile da ritrovare.
4. Converti il file XPS in PDF con un’applicazione esterna.
5. Torna in Butterfly.
6. Seleziona **Select converted PDF** (Seleziona il PDF convertito).
7. Scegli il file PDF corrispondente.

Prima di proseguire con l’importazione, Butterfly verifica che il file selezionato sembri un PDF valido.

Se annulli la selezione del file, torni alla finestra di conversione senza annullare tutta l’importazione da OneNote.

Sono disponibili anche le opzioni seguenti.

- **Skip this file** — salta solo la stampa corrente
- **Skip all XPS files** — salta tutte le stampe XPS rimanenti e importa il resto del blocco appunti
- **Export XPS again** — salva un’altra copia del file XPS corrente

Se salti una stampa XPS, Butterfly importa comunque la relativa pagina OneNote e il resto del blocco appunti. Viene omessa solo la stampa interessata.

:::caution[MuPDF e i file XPS di OneNote]
MuPDF non gestisce correttamente i file XPS prodotti o incorporati da OneNote.

Non usare strumenti basati su MuPDF, compreso `mutool`, per convertire questi file.
Usa un altro convertitore da XPS a PDF.
:::

Se più pagine stampate di OneNote fanno riferimento allo stesso documento XPS, Butterfly riutilizza il PDF convertito senza chiedere di nuovo la conversione.

## Risoluzione dei problemi

### L’opzione OneNote non compare in Butterfly

Verifica di usare una versione di Butterfly che supporti l’importazione da OneNote. Sono accettati i file con estensione `.one` e `.onepkg`.

### OneNote non propone il formato `.onepkg`

I formati di esportazione dipendono dall’edizione di OneNote e dalla configurazione dell’account.

In questo caso esporta ogni sezione come file `.one`. Per i blocchi appunti di OneDrive personale puoi anche scaricare il blocco da OneNote per il web, estrarre l’archivio e importare separatamente i file `.one`.

### Butterfly richiede `xpstopdf`

Il blocco appunti contiene una o più stampe salvate come XPS.

Installa `xpstopdf` e verifica che sia accessibile tramite `PATH` oppure esegui la conversione manuale.

### Il PDF convertito viene rifiutato

Verifica di avere selezionato il PDF convertito e non il file XPS originale o un file semplicemente rinominato.

Cambiare l’estensione da `.xps` a `.pdf` non converte il documento.

### Dopo l’importazione manca una stampa

La conversione XPS potrebbe non essere riuscita oppure il file potrebbe essere stato saltato. Importa di nuovo il blocco appunti e scegli il PDF convertito quando Butterfly apre la finestra di conversione.

### Alcuni contenuti mancano o hanno una formattazione diversa

Il parser OneNote o il modello di documento di Butterfly potrebbero non supportare ancora l’oggetto. Conserva il blocco appunti originale di OneNote e confrontalo con il risultato dell’importazione.

## Riconoscimenti

Per importare i file OneNote, Butterfly utilizza interfacce Dart e Flutter basate su [onenote.rs](https://github.com/msiemens/onenote.rs), un parser open source per i file di Microsoft OneNote scritto in Rust.

Un ringraziamento speciale a Matthias Siemens e a tutte le persone che hanno contribuito a `onenote.rs` per il lavoro di analisi e implementazione dei formati di file OneNote.
Il loro progetto rende possibile l’importazione nativa dei file OneNote in Butterfly.

`onenote.rs` è un progetto open source indipendente, senza affiliazione o sostegno ufficiale da parte di Microsoft.
