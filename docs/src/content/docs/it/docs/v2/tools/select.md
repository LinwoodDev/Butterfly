---
title: Strumento «Seleziona»
---

Con lo strumento Seleziona, scegli uno o più elementi della tela per spostarli, ridimensionarli o aprirne il [menu contestuale](../../context_menu). Scegli **Rettangolo** per tracciare una selezione rettangolare o **Lazo** per circondare contenuti irregolari.

Apri le proprietà dell’elemento selezionato per modificarne posizione, rotazione e altri valori. Il menu contestuale offre azioni per appunti, disposizione, livelli, raccolte ed esportazione. Tieni premuta una parte vuota della tela per incollarvi il contenuto degli appunti.

## Configurazione

| Proprietà                       |  Predefinito  | Descrizione                                                                                                                |
| ------------------------------- | :-----------: | -------------------------------------------------------------------------------------------------------------------------- |
| Modalità                        |   Rettangolo  | Modalità di selezione. Puoi scegliere Rettangolo o Lazo.                                   |
| Modalità di rilevamento         | Tocca ovunque | [Rilevamento delle forme](#hit-mode)                                                                                       |
| Ridimensionamento proporzionale |       —       | Espandi questa sezione per scegliere quali parti degli elementi selezionati ridimensionare in proporzione. |

La sezione **Ridimensionamento proporzionale** contiene due opzioni indipendenti:

| Opzione                             | Predefinito | Descrizione                                                                                                                                                                                     |
| ----------------------------------- | :---------: | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Mantieni proporzioni                | Disattivato | Mantiene le proporzioni degli elementi selezionati durante il ridimensionamento. Se l’opzione è disattivata, tieni premuto Maiusc per mantenere le proporzioni. |
| Ridimensiona lo spessore dei tratti | Disattivato | Adatta in proporzione lo spessore dei tratti durante il ridimensionamento degli elementi.                                                                                       |

Il lucchetto sul contorno della selezione limita solo lo spostamento. Non influisce sul mantenimento delle proporzioni.

### Modalità di rilevamento {#hit-mode}

Definisce quale parte di un elemento bisogna toccare per selezionarlo.

Le opzioni Tocca i bordi e Tocca ovunque si applicano solo a [forme](../shape) e [poligoni](../polygon).

|                              Modalità | Descrizione                                                                                |
| ------------------------------------: | :----------------------------------------------------------------------------------------- |
|                    Selezione completa | La selezione deve racchiudere tutto l’elemento.                            |
| Selezionare quando si toccano i bordi | La forma viene selezionata se la selezione interseca uno dei bordi.        |
|   Selezionare quando si tocca ovunque | La forma viene selezionata se una qualsiasi parte rientra nella selezione. |
