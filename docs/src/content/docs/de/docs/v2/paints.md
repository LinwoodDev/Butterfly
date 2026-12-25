---
title: Linien und Füllungen
---

Die Farbeinstellungen bestimmen das Aussehen von Strichen und Füllungen. Bei den Werkzeugen [Stift](../tools/pen/), [Form](../tools/shape/) und [Polygon](../tools/polygon/) können Sie das Aussehen des Strichs und gegebenenfalls der Füllung festlegen. Öffnen Sie die Werkzeugeigenschaften und wählen Sie in der Farbauswahl „Einfarbig“, „Farbverlauf“, „Bild“ oder „SVG“.

## Einfarbig {#solid-color}

Verwenden Sie für den gesamten Strich oder die gesamte Füllung eine einzige Farbe. Wählen Sie diese über die [Farbauswahl](../colors/) aus. Bei Werkzeugen, die eine Fläche umschließen können, ist die Füllung zunächst einfarbig und transparent.

| Objekt         | Standard                                 | Beschreibung                                                                                                                       |
| -------------- | ---------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| Farbe          | Schwarze Striche, transparente Füllungen | Farbe des gezeichneten Bereichs.                                                                                   |
| Alpha          | 255 für Striche, 0 für Füllungen         | Deckkraft von vollständig transparent (`0`) bis vollständig deckend (`255`). |
| Weichzeichnung | 0                                        | Zeichnet den Rand des farbigen Bereichs weich.                                                                     |

## Farbverlauf

Lassen Sie die Farben der einzelnen Farbstopps linear oder radial ineinander übergehen. Wenn Sie auf einen Farbverlauf umstellen, übernimmt der erste Farbstopp die aktuelle Farbe und den Alphawert. Der Regler **Alpha** ändert den Alphawert aller Farbstopps gleichzeitig. Sie können die Stopps auch einzeln bearbeiten.

| Objekt         | Standard                                                                               | Beschreibung                                                                                                                                                             |
| -------------- | -------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Farbstopps     | Schwarz bei `0`, Weiß bei `1`                                                          | Jeder Farbstopp hat einen Positionswert, eine Farbe und einen Alphawert. Der Positionswert legt fest, wo im Verlauf die Farbe erscheint. |
| Alpha          | 255 für einen neuen deckenden Strich, 0 bei der Umwandlung einer transparenten Füllung | Ändert die Deckkraft aller Farbstopps im Bereich von `0` bis `255`.                                                                                      |
| Weichzeichnung | `0`                                                                                    | Zeichnet die farbige Kante weich.                                                                                                                        |

### Linearer Farbverlauf

Start- und Endpunkt bestimmen die Achse des Farbverlaufs. Die Koordinaten beziehen sich auf das eingefärbte Element. `(0, 0)` ist die linke obere Ecke, `(1, 1)` die rechte untere.

| Objekt | Standard | Beschreibung                                  |
| ------ | -------- | --------------------------------------------- |
| Start  | `(0, 0)` | Startpunkt der Verlaufsachse. |
| Ende   | `(1, 0)` | Endpunkt der Verlaufsachse.   |

### Radialer Farbverlauf

Ein radialer Farbverlauf breitet sich von einem inneren Punkt zu einem äußeren Kreis aus. Die Positionen beziehen sich auf das eingefärbte Element, die Radien auf die halbe Diagonale seines Begrenzungsrahmens.

| Objekt           | Standard                               | Beschreibung                                                                                         |
| ---------------- | -------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| Zentriert        | `(0.5, 0.5)`                           | Mittelpunkt des äußeren Kreises relativ zum Begrenzungsrahmen des Elements.          |
| Radius           | `0.5`                                  | Radius des äußeren Kreises.                                                          |
| Brennpunkt       | Aus, der Startpunkt liegt in der Mitte | Aktivieren Sie diese Option, um den inneren Startpunkt aus der Mitte zu verschieben. |
| Brennpunktradius | `0`                                    | Radius des inneren Kreises bei aktiviertem Brennpunkt.                               |

## Bilder und SVG als Farbquelle

Verwenden Sie ein importiertes Rasterbild oder eine SVG-Datei als Farbquelle. Wählen Sie **Bild** oder **SVG** und anschließend in den Farbeinstellungen **Importieren**, um eine Datei auszuwählen. Die Quelldatei wird mit dem Dokument gespeichert.

| Objekt         | Standard | Beschreibung                                                                                        |
| -------------- | -------- | --------------------------------------------------------------------------------------------------- |
| Quelle         | Keine    | Bild oder SVG-Datei für den einzufärbenden Bereich.                                 |
| Tönung         | Weiß     | Farbfilter. Weiß mit maximalem Alphawert erhält die Originalfarben. |
| Alpha          | 255      | Deckkraft der eingefärbten Vorlage von `0` bis `255`.                               |
| Skalierung     | `0.25`   | Größe des Ausgangsmusters im eingefärbten Bereich.                                  |
| Weichzeichnung | `0`      | Zeichnet die farbige Kante weich.                                                   |

Wie Sie ein Bild oder eine SVG-Datei als eigenes Element auf der Leinwand platzieren, erfahren Sie unter [Importieren](../importing/). Um einen rechteckigen Bereich mit Linien oder Punkten zu füllen, verwenden Sie das [Texturwerkzeug](../tools/texture/). Seitenfüllende Muster richten Sie unter [Hintergrund](../background/) ein.
