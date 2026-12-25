---
title: Strumento «Etichetta»
---

Aggiungi testo, Markdown o formule matematiche alla tela infinita.

## Modalità

Lo strumento Etichetta offre diverse modalità.

| Modalità | Descrizione                                                |
| -------: | :--------------------------------------------------------- |
|    Testo | Aggiunge etichette di testo formattato.    |
| Markdown | Aggiunge etichette formattate in Markdown. |

## Scorciatoie

Usa `Ctrl+B` per il grassetto, `Ctrl+I` per il corsivo e `Ctrl+Maiusc+X` per il barrato.
In modalità Testo, usa `Ctrl+U` per sottolineare. Consulta le [scorciatoie delle etichette](../../shortcuts/#editing-a-label) per l’allineamento, Markdown e le istruzioni per modificare le combinazioni di tasti.

## Matematica

Lo strumento Etichetta consente di digitare formule matematiche invece di disegnarle.

Lo strumento Etichetta supporta **LaTeX** per scrivere formule matematiche.

## Che cos’è LaTeX?

LaTeX è un linguaggio di markup ricco di funzionalità. Puoi usarlo per **scrivere** formule matematiche in Butterfly.

### Perché digitare le equazioni se posso disegnarle?

Scegli tu. A volte un’espressione matematica ben formattata è più leggibile di una scritta a mano.

## Come si applica LaTeX?

Per applicare LaTeX, seleziona il testo che hai scritto e premi il simbolo matematico nella barra degli strumenti.

Il testo deve rispettare la sintassi LaTeX.

## Sintassi LaTeX

Per iniziare a usare LaTeX, familiarizza con la sua sintassi.

Ogni comando LaTeX deve iniziare con una barra rovesciata (`\`).

Ad esempio, il comando `\int_{7}^{6}` mostra il simbolo di integrale.

$$
\int_{7}^{6}
$$

### Comandi utili

| Comando                                    | Descrizione                                                                                                             | Esempio                                                             | Esempio di comando                        |
| ------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                           | Radice quadrata o ennesima                                                                                              | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                         | Frazione con numeratore e denominatore                                                                                  | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                         | Posiziona `a` sopra `b`                                                                                                 | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` e `\right<delimiter>` | Delimitatori a dimensione variabile. Ogni `\left` deve essere abbinato a un `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                    | Simbolo di sommatoria con estremi                                                                                       | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                    | Barra verticale di relazione, per divisibilità o condizione                                                             | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                   | Simbolo di produttoria con estremi                                                                                      | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                            | Integrale con estremi                                                                                                   | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` e `\rangle`                    | Parentesi angolari per prodotti scalari o tuple                                                                         | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` e `\notin`                         | Appartenenza o non appartenenza a un insieme                                                                            | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` e `\exists`                    | Quantificatori universali o esistenziali                                                                                | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                     | Freccia verso destra per funzioni o limiti                                                                              | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Configurazione

|             Proprietà | Predefinito | Descrizione                                                                                             |
| --------------------: | :---------: | :------------------------------------------------------------------------------------------------------ |
|              Modalità |    Testo    | Modalità dell’etichetta. Le modalità disponibili sono Testo e Markdown. |
|           Primo Piano |     Nero    | Colore del testo.                                                                       |
|                  Alfa |     255     | Opacità del colore di primo piano.                                                      |
|                 Scala |      2      | Scala dell’etichetta.                                                                   |
| Dipendente dallo zoom |    false    | Adatta le dimensioni dell’etichetta al livello di zoom.                                 |
|       Foglio di stile |   Nessuno   | Foglio di stile dell’etichetta.                                                         |
