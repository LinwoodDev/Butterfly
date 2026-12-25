---
title: Scorciatoie
---

Le scorciatoie associano un input a un’azione dell’editor.

## Configurare le scorciatoie {#configure}

Apri `Impostazioni` → `Input` e scegli il metodo da configurare, ad esempio `Mouse`, `Tocco`, `Tastiera` o `Stilo`. L’elenco mostra gli input configurabili e le azioni assegnate.

Le azioni si dividono in [attivazione degli strumenti](#tool-activators) e [azioni sul documento](#document-actions).

**Nota:** se assegni una scorciatoia a un doppio o triplo tocco, Butterfly mette temporaneamente in attesa gli input normali del pulsante del mouse, del touchscreen o della penna interessati. Un singolo tocco breve viene elaborato 500 ms dopo il rilascio. Se ti sposti di oltre 18 pixel logici dal punto iniziale, l’input viene elaborato subito e puoi disegnare senza attendere. Per eliminare questa attesa, imposta entrambe le scorciatoie di quell’input su `Nessuna`. Le scorciatoie attivate tenendo premuto un tasto o toccando con due o tre dita non introducono questa attesa.

## Attivazione degli strumenti {#tool-activators}

Personalizza i comandi cambiando gli strumenti associati a ciascun input.

**Nota:** I comandi di attivazione vengono ignorati quando sono selezionati alcuni strumenti, tra cui Seleziona, Etichetta e Area.

- `Nessuno` non esegue alcuna azione.
- `Strumento attivo` usa lo strumento selezionato nella barra degli strumenti.
- `Mano` attiva la mano come [strumento temporaneo](../tools#temporary-tools) per spostare la tela.
- `Preimpostazioni`: scegli una preimpostazione da un pacchetto integrato o dell’utente per usarla come [strumento temporaneo](../tools#temporary-tools), indipendentemente dalla barra degli strumenti. Le etichette delle scorciatoie mostrano il nome dello strumento seguito da quello del pacchetto. Le impostazioni salvano solo il percorso del pacchetto e della preimpostazione, quindi le modifiche alla preimpostazione si applicano anche all’input.
- `Strumento della barra` attiva come [strumento temporaneo](../tools#temporary-tools) quello nella posizione indicata. Le posizioni si contano da sinistra. La posizione `1` corrisponde al primo strumento a sinistra. La schermata seguente mostra come vengono numerate le posizioni. Per riordinare gli strumenti, consulta [Personalizzare la barra degli strumenti](../intro/#customizing-the-toolbar).

![Barra degli strumenti numerata](toolbar_numbered.png)

## Azioni sul documento {#document-actions}

- `Nessuno` non esegue alcuna azione.
- `Pressione prolungata` apre il [menu contestuale](../context_menu).
- `Cerca` cerca pagine e strumenti nel documento.
- `Annulla` attiva lo [strumento Annulla](../tools/undo).
- `Ripristina` attiva lo [strumento Ripristina](../tools/redo).
- `Sfondo` apre la [finestra Sfondo](../background).
- `Salva` salva lo stato del documento.
- `Cambia percorso` modifica la posizione del documento rispetto alla cartella `Documents` nella [cartella dei dati](../storage/#data-directory).
- `Ingrandisci` ingrandisce la tela nella posizione corrente. Consulta [Fotocamera](../utilities/#camera).
- `Riduci` riduce la tela nella posizione corrente. Consulta [Fotocamera](../utilities/#camera).
- `Ruota a sinistra` ruota la tela in senso antiorario. Consulta [Fotocamera](../utilities/#camera).
- `Ruota a destra` ruota la tela in senso orario. Consulta [Fotocamera](../utilities/#camera).
- `Schermo intero` attiva o disattiva la [modalità a schermo intero](../tools/full_screen).
- `Nascondi interfaccia` lascia visibile solo la tela. Per uscire da questa vista, fai clic su `Esci` in basso a destra.
- `Pagina successiva` apre la [pagina](../pages) successiva.
- `Pagina precedente` apre la [pagina](../pages) precedente.
- `Seleziona tutto` seleziona tutti gli elementi della tela.
- `Incolla` inserisce il contenuto degli appunti.
- `Strumento 1–10` attiva lo strumento nella posizione indicata sulla barra.

Regola gli incrementi di rotazione e zoom della tela in `Impostazioni` → `Comportamento`.

---

## Mouse

### Impostazioni del mouse

|                              Proprietà | Predefinito | Descrizione                                                                               |
| -------------------------------------: | :---------: | :---------------------------------------------------------------------------------------- |
| Nascondi il cursore durante il disegno |     true    | Nasconde il puntatore del mouse mentre disegni per non coprire il tratto. |

### Scorciatoie del mouse

**Attivazione degli strumenti**:

- `Sinistro`: tieni premuto il pulsante sinistro. Per impostazione predefinita, `Strumento attivo`.
- `Centrale`: tieni premuta la rotellina. Per impostazione predefinita, `Mano`.
- `Destro`: tieni premuto il pulsante destro. Per impostazione predefinita, `Posizione 2 sulla barra degli strumenti`.
- `Indietro`: clic sul quarto pulsante, sul lato di alcuni mouse.
- `Avanti`: clic sul quinto pulsante, sul lato di alcuni mouse.

**Azioni sul documento**:

_Per impostazione predefinita, tutte le azioni del mouse sul documento sono impostate su `Nessuna`._

- `Doppio clic sinistro`: doppio clic sul pulsante sinistro.
- `Triplo clic sinistro`: triplo clic sul pulsante sinistro.
- `Doppio clic centrale`: doppio clic sulla rotellina.
- `Triplo clic centrale`: triplo clic sulla rotellina.
- `Doppio clic destro`: doppio clic sul pulsante destro.
- `Triplo clic destro`: triplo clic sul pulsante destro.
- `Doppio clic indietro`: doppio clic sul quarto pulsante del mouse, posto sul lato.
- `Triplo clic indietro`: triplo clic sul quarto pulsante del mouse, posto sul lato.
- `Doppio clic avanti`: doppio clic sul quinto pulsante del mouse, posto sul lato.
- `Triplo clic avanti`: triplo clic sul quinto pulsante del mouse, posto sul lato.

## Tocco

### Impostazioni touch

|       Proprietà | Predefinito | Descrizione                                                                                                                            |
| --------------: | :---------: | :------------------------------------------------------------------------------------------------------------------------------------- |
|           Gesti |     true    | Consente di spostare la tela e regolare lo zoom con gesti tattili anche quando è selezionato uno strumento di disegno. |
| Sposta al gesto |     true    | Permette ai gesti multi-touch di spostare la tela invece di interagire con il contenuto delle note.                    |

### Scorciatoie touch

**Attivazione degli strumenti**:

- `Tocco`: tocca lo schermo. Per impostazione predefinita, `Strumento attivo`.

**Azioni sul documento**:

_Per impostazione predefinita, tutte le azioni tattili sul documento sono impostate su `Nessuna`._

- `Doppia pressione`: tocca due volte.
- `Tripla pressione`: tocca tre volte.
- `Tocco con due dita`: tocca lo schermo con due dita contemporaneamente.
- `Tocco con tre dita`: tocca lo schermo con tre dita contemporaneamente.

## Tastiera {#keyboard}

In **Impostazioni → Input → Tastiera**, usa **Scorciatoie con pressione prolungata** per attivare gli strumenti, **Generale** e **Progetto** per le azioni sul documento ed **Etichetta** per la [formattazione delle etichette](#editing-a-label).

Seleziona un’azione e premi la nuova combinazione di tasti. Se un’altra azione usa già quella combinazione, modifica prima la relativa scorciatoia. Usa il pulsante di ripristino per ripristinare la scorciatoia predefinita.
Se dopo un aggiornamento una nuova scorciatoia predefinita entra in conflitto con una personalizzata già salvata, quella personalizzata continua a funzionare. Le impostazioni della tastiera mostrano entrambe le azioni in conflitto.

### Scorciatoie con pressione prolungata

_Non c’è una configurazione predefinita. Puoi assegnare i tasti che preferisci all’**attivazione degli strumenti**._

### Generale

- `Ctrl` + `N`: Nuovo file
- `Ctrl` + `Shift` + `N`: Nuovo file dal modello
- `Ctrl` + `Shift` + `S`: Esporta
- `Ctrl` + `Shift` + `E`: Esporta come testo
- `Ctrl` + `Alt` + `Shift` + `E`: Esporta come immagine
- `Ctrl` + `Shift` + `P`: Esporta come PDF
- `Ctrl` + `Alt` + `E`: Esporta come SVG
- `Ctrl` + `Alt` + `P`: Apri pacchetti
- `Ctrl` + `Alt` + `S`: Apri le impostazioni
- `Escape`: Esci

### Progetto

- `Ctrl` + `K`: apri la ricerca
- `Ctrl` + `Z`: Annulla
- `Ctrl` + `Y`: Ripeti
- `Ctrl` + `Maiusc` + `B`: apre la finestra di dialogo dello sfondo
- `Ctrl` + `S`: Salva
- `Alt` + `S`: Cambia percorso
- `Ctrl` + `+`: Zoom avanti
- `Ctrl` + `-`: Zoom indietro
- `Ctrl` + `Shift` + `Left`: Ruota a sinistra
- `Ctrl` + `Shift` + `Right`: Ruota a destra
- Tieni premuti `Maiusc` + `Spazio` e trascina il mouse o la penna per ruotare attorno al centro della tela (configurabile in Impostazioni → Input → Tastiera → Progetto).
- `F11`: Schermo intero
- `F12`: Nascondi UI
- `Arrow Right`: Diapositiva successiva
- `Arrow Left`: Diapositive precedente
- `Page Down`: Pagina successiva
- `Page Up`: Pagina precedente
- `Ctrl` + `Space`: Pausa presentazione
- `Ctrl` + `A`: Seleziona tutto
- `Ctrl` + `V`: Incolla
- `Ctrl` + (`1` - `0`): Passa allo strumento

### Modificare un’etichetta

Queste scorciatoie funzionano durante la modifica di un’etichetta. Su macOS e iOS puoi anche usare `Comando` al posto di `Ctrl` per le scorciatoie predefinite delle etichette.

| Scorciatoia             | Testo formattato   | Markdown        |
| ----------------------- | ------------------ | --------------- |
| `Ctrl` + `B`            | Grassetto          | Grassetto       |
| `Ctrl` + `I`            | Corsivo            | Corsivo         |
| `Ctrl` + `U`            | Sottolinea         | —               |
| `Ctrl` + `Maiusc` + `X` | Barrato            | Barrato         |
| `Ctrl` + accento grave  | —                  | Codice in linea |
| `Ctrl` + `L`            | Allinea a sinistra | —               |
| `Ctrl` + `E`            | Centro             | —               |
| `Ctrl` + `R`            | Allinea a destra   | —               |
| `Ctrl` + `J`            | Giustifica         | —               |

Seleziona il testo da formattare oppure usa una scorciatoia prima di scrivere. In Markdown, la scorciatoia racchiude la selezione tra marcatori o posiziona il cursore tra di essi.

## Penna digitale

### Impostazioni dello stilo

|                                   Proprietà |                  Valori                  | Descrizione                                                                                                                |
| ------------------------------------------: | :--------------------------------------: | :------------------------------------------------------------------------------------------------------------------------- |
|                         Solo penna digitale | Automatico, Sempre acceso, Sempre spento | Quando solo lo stilo può disegnare, evita segni involontari della mano o del mouse.                        |
| Mostra l’interruttore «Solo penna digitale» |                true, false               | Mostra un rapido interruttore solo stilo nell'editor dopo che Butterfly rileva uno stilo.                  |
|                            Ignora pressione |            Mai, Primo, Sempre            | Stabilisce se la pressione dello stilo modifica il tratto e compensa le letture imprecise di alcuni stili. |

### Scorciatoie dello stilo

Per impostazione predefinita lo stilo usa i seguenti comandi di **attivazione degli strumenti**.

- `Stilo`: uso normale dello stilo. Per impostazione predefinita, `Strumento attivo`.
- `Stilo capovolto`: uso dell’altra estremità dello stilo. Usa per impostazione predefinita la preimpostazione integrata della gomma per tracciati (le associazioni già salvate vengono mantenute).
- `Primo`: tieni premuto il pulsante principale, se disponibile. Per impostazione predefinita, `Posizione 3 sulla barra degli strumenti` (spesso la gomma per tracciati).
- `Secondo`: tieni premuto il pulsante secondario, se disponibile. Per impostazione predefinita, `Posizione 2 sulla barra degli strumenti`.

_Per impostazione predefinita tutte le **azioni sul documento** dello stilo sono impostate su `Nessuna`._

- `Doppio tocco con stilo`: tocca due volte con lo stilo.
- `Triplo tocco con stilo`: tocca tre volte con lo stilo.
- `Doppio tocco con stilo capovolto`: tocca due volte con lo stilo capovolto.
- `Triplo tocco con stilo capovolto`: tocca tre volte con lo stilo capovolto.
- `Doppio tocco, primo pulsante`: tocca due volte con lo stilo tenendo premuto il pulsante principale.
- `Triplo tocco, primo pulsante`: tocca tre volte con lo stilo tenendo premuto il pulsante principale.
- `Doppio tocco, secondo pulsante`: tocca due volte con lo stilo tenendo premuto il pulsante secondario.
- `Triplo tocco, secondo pulsante`: tocca tre volte con lo stilo tenendo premuto il pulsante secondario.
