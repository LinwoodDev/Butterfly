---
title: Bereichswerkzeug
---

Mit dem Bereichswerkzeug können Sie Bereiche erstellen, bearbeiten und entfernen.

Eine Übersicht über die Funktionsweise von Bereichen finden Sie unter [Bereiche](../../areas).

## Aktionen

| Maus                                      | Touchscreen                        | Aktion                                             |
| :---------------------------------------- | :--------------------------------- | :------------------------------------------------- |
| Von einer freien Stelle aus ziehen        | Von einer freien Stelle aus ziehen | Einen neuen Bereich erstellen                      |
| Im Bereich ziehen                         | Im Bereich ziehen                  | Bereich samt Inhalt verschieben                    |
| Bereich anklicken                         | Bereich antippen                   | Griffe zum Ändern der Größe anzeigen               |
| An einem Griff ziehen                     | An einem Griff ziehen              | Größe des Bereichs ändern                          |
| Mit gedrückter mittlerer Maustaste ziehen | Zwei Finger                        | Leinwand verschieben                               |
| **Strg** gedrückt halten und ziehen       | Lange drücken und ziehen           | Bereich innerhalb eines anderen Bereichs erstellen |
| Rechtsklick                               | Lange drücken und loslassen        | Bereich bearbeiten                                 |

## Einstellungen {#configuration}

|            Objekt |     Standard     | Beschreibung                                                                                                                                                                                                                                                                                                                                                                                                                              |
| ----------------: | :--------------: | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Nach Namen fragen |       false      | Legt fest, ob vor dem Erstellen nach einem Namen gefragt wird.                                                                                                                                                                                                                                                                                                                                                            |
|             Farbe | Nicht festgelegt | Optionale Farbe für die Darstellung des Bereichs.                                                                                                                                                                                                                                                                                                                                                                         |
|  Voreinstellungen |       Keine      | Voreinstellungen für Größe und Seitenverhältnis in den Größeneinstellungen des Bereichs.                                                                                                                                                                                                                                                                                                                                  |
|            Breite |        `0`       | Die feste Breite für neue Bereiche. Wenn der Wert auf `0` gesetzt ist, wird diese Einstellung ignoriert.                                                                                                                                                                                                                                                                                                  |
|              Höhe |        `0`       | Die feste Höhe für neue Bereiche. Wenn der Wert auf `0` gesetzt ist, wird diese Einstellung ignoriert.                                                                                                                                                                                                                                                                                                    |
|  Seitenverhältnis |        `0`       | Das feste Seitenverhältnis für neue Bereiche. Wählen Sie eine der angebotenen Voreinstellungen oder geben Sie einen eigenen Wert ein. Ein Seitenverhältnis ist als Breite / Höhe definiert. Werte kleiner als `1` sind daher höher als breit, Werte größer als `1` breiter als hoch. Wenn der Wert auf `0` gesetzt ist, wird diese Einstellung ignoriert. |

Für das Seitenverhältnis gibt es drei Voreinstellungen.

- Quadrat (1:1)
- Hochformat (1/sqrt(2)) entspricht dem Seitenverhältnis einer A4-Seite im Hochformat.
- Querformat (sqrt(2)) entspricht dem Seitenverhältnis einer A4-Seite im Querformat.
