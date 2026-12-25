---
title: Beschriftungswerkzeug
---

Mit diesem Werkzeug können Sie Text, Markdown oder mathematische Formeln auf der unbegrenzten Leinwand einfügen.

## Modi

Für Beschriftungen stehen mehrere Modi zur Verfügung.

|    Modus | Beschreibung                                                        |
| -------: | :------------------------------------------------------------------ |
|     Text | Fügt formatierte Beschriftungen hinzu.              |
| Markdown | Fügt mit Markdown formatierte Beschriftungen hinzu. |

## Tastenkürzel

Verwenden Sie `Ctrl+B` für Fettdruck, `Ctrl+I` für Kursivschrift und `Ctrl+Shift+X` zum Durchstreichen.
Im Textmodus unterstreichen Sie Text mit `Ctrl+U`. Hinweise zur Ausrichtung, zu Markdown und zum Ändern der Belegung finden Sie unter [Tastenkürzel für Beschriftungen](../../shortcuts/#editing-a-label).

## Mathematik

Mit dem Textbeschriftungswerkzeug können Sie mathematische Formeln schreiben, statt sie zu zeichnen.

Das Textbeschriftungswerkzeug unterstützt **LaTeX** zum Definieren mathematischer Formeln.

## Was ist LaTeX?

LaTeX ist eine vielseitige Auszeichnungssprache. Damit können Sie in Butterfly mathematische Formeln **schreiben**.

### Warum sollte ich mathematische Gleichungen schreiben, wenn ich sie zeichnen kann?

Sie entscheiden selbst, ob Sie eine Formel von Hand schreiben oder für eine besonders übersichtliche Darstellung setzen möchten.

## Wie wende ich LaTeX an?

Markieren Sie den eingegebenen Text und klicken Sie in der Werkzeugleiste auf das Mathematiksymbol, um ihn als LaTeX zu formatieren.

Dafür muss der Text der LaTeX-Syntax entsprechen.

## LaTeX-Syntax

Machen Sie sich zunächst mit den Schreibregeln von LaTeX vertraut.

Ein umgekehrter Schrägstrich (`\`) am Anfang kennzeichnet einen LaTeX-Befehl.

Ein Beispielbefehl ist `\int_{7}^{6}`, mit dem das Integralsymbol angezeigt wird:

$$
\int_{7}^{6}
$$

### Nützliche Befehle

| Befehl                                       | Beschreibung                                                                                                      | Beispiel                                                            | Beispielbefehl                            |
| -------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------- | ----------------------------------------- |
| `\sqrt[n]{arg}`                             | Quadratwurzel oder n-te Wurzel                                                                                    | $\sqrt[3]{x+1}$ | `\sqrt[3]{x+1}`                          |
| `\frac{num}{den}`                           | Bruch mit Zähler und Nenner                                                                                       | $\frac{a+1}{b-1}$                                                   | `\frac{a+1}{b-1}`                        |
| `\stackrel{a}{b}`                           | Setzt `a` über `b`                                                                                                | $\stackrel{!}{=}$                                                   | `\stackrel{!}{=}`                        |
| `\left<delimiter>` und `\right<delimiter>` | Skalierende Klammern/Begrenzer. Zu jedem `\left` gehört ein passendes `\right`. | $\left( \frac{x}{2} \right)$                     | `\left( \frac{x}{2} \right)`           |
| `\sum_{lower}^{upper}`                      | Summenzeichen mit Grenzen                                                                                         | $\sum_{i=1}^{n} i$                             | `\sum_{i=1}^{n} i`                       |
| `\mid`                                      | Senkrechter Strich als Relationszeichen, etwa für „teilt“ oder eine Bedingung                                     | $a\mid b$                                                           | `a\mid b`                                |
| `\prod_{lower}^{upper}`                     | Produktzeichen mit Grenzen                                                                                        | $\prod_{k=1}^{m} k$                            | `\prod_{k=1}^{m} k`                      |
| `\int_{a}^{b}`                              | Integral mit Grenzen                                                                                              | $\int_{0}^{1} x^2\,dx$                        | `\int_{0}^{1} x^2\,dx`                  |
| `\langle` und `\rangle`                    | Winkelklammern für Skalarprodukte oder Tupel                                                                      | $\langle v,w\rangle$                                                | `\langle v,w\rangle`                    |
| `\in` und `\notin`                         | Elementbeziehung oder Nicht-Elementbeziehung                                                                      | $x\in A$, $y\notin B$                                               | `x\in A`, `y\notin B`                   |
| `\forall` und `\exists`                    | All- oder Existenzquantoren                                                                                       | $\forall x\in\mathbb{R},\ \exists y$                                | `\forall x\in\mathbb{R},\ \exists y` |
| `\to`                                       | Rechtspfeil für Funktionen oder Grenzwerte                                                                        | $f:A\to B$, $x_n\to x$         | `f:A\to B`, `x_n\to x`                  |

## Konfiguration

|       Objekt | Standard | Beschreibung                                                                                  |
| -----------: | :------: | :-------------------------------------------------------------------------------------------- |
|        Modus |   Text   | Modus der Beschriftung. Zur Auswahl stehen Text und Markdown. |
|  Vordergrund |  Schwarz | Textfarbe.                                                                    |
|        Alpha |    255   | Deckkraft der Vordergrundfarbe.                                               |
|   Skalierung |     2    | Skalierung der Beschriftung.                                                  |
| Zoomabhängig |   false  | Passt die Größe der Beschriftung an die Zoomstufe an.                         |
|  Stilvorlage |   Keine  | Die Stilvorlage für die Beschriftung.                                         |
