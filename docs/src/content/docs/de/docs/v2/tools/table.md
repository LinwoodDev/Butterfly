---
title: Tabellenwerkzeug
---

Mit dem Tabellenwerkzeug fügen Sie der Leinwand ein Raster aus Zellen hinzu. Fügen Sie das Werkzeug über **Hinzufügen → Oberfläche** hinzu, wählen Sie es aus und tippen oder klicken Sie auf eine freie Stelle, um eine Tabelle zu erstellen. Eine neue Tabelle hat standardmäßig drei Zeilen und drei Spalten. Ihre Größe richtet sich zunächst nach der Anzahl der Zeilen und Spalten, sofern Sie in den Werkzeugeigenschaften keine feste Breite oder Höhe vorgeben.

## Werkzeug einrichten

Wählen Sie das Tabellenwerkzeug erneut aus, um seine Eigenschaften zu öffnen. Hier legen Sie die Anzahl der Zeilen und Spalten, Breite und Höhe, Rahmenfarbe, Strichbreite, Strichstil und Füllfarbe fest. Außerdem können Sie die Darstellung vom Zoom abhängig machen. Legen Sie die Rahmen- und Füllfarben über die [Farbauswahl](../../colors/) fest. Diese Einstellungen gelten für Tabellen, die Sie mit diesem Werkzeug erstellen.

## Vorhandene Tabelle bearbeiten

- Wählen Sie mit dem Tabellenwerkzeug eine Zelle aus. Ziehen Sie über mehrere Zellen, um einen Zellbereich auszuwählen.
- Im Kontextmenü einer Zelle können Sie darüber oder darunter eine Zeile und davor oder danach eine Spalte einfügen sowie die zugehörige Zeile oder Spalte löschen. Eine Tabelle muss mindestens eine Zeile und eine Spalte behalten.
- Öffnen Sie im Kontextmenü **Eigenschaften**, um Füllung, Rahmen, Zeilenhöhe oder Spaltenbreite der ausgewählten Zelle zu ändern. Änderungen der Zeilenhöhe oder Spaltenbreite gelten für die gesamte Zeile oder Spalte.
- Wählen Sie eine Rahmenlinie aus, um die gesamte Linie zu bearbeiten. Wählen Sie dieselbe Linie erneut aus, um nur einen Abschnitt zu bearbeiten. Öffnen Sie **Eigenschaften**, um Farbe, Breite oder Strichstil der Linie zu ändern.
- Ziehen Sie an einer inneren Rahmenlinie, um die Größe angrenzender Zeilen oder Spalten zu ändern.

Wählen Sie die gesamte Tabelle aus, um in ihren Eigenschaften die Zeilen- und Spaltenzahl, den Rahmen und die Füllung zu ändern. Mit dem [Auswahlwerkzeug](../select/) verschieben Sie die Tabelle oder ordnen sie zusammen mit anderen Elementen auf der Leinwand an.

Das Tabellenwerkzeug erstellt ein sichtbares Raster. Formeln und Texteingaben in Zellen werden nicht unterstützt. Für Text über der Tabelle fügen Sie separate [Beschriftungen](../label/) hinzu.

## Konfiguration

Diese Einstellungen gelten für neue Tabellen. Wählen Sie eine vorhandene Tabelle aus, um deren Eigenschaften zu bearbeiten.

| Objekt       | Standard                       | Beschreibung                                                                                                                                                           |
| ------------ | ------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Zeilen       | 3                              | Anfängliche Anzahl der Zeilen.                                                                                                                         |
| Spalten      | 3                              | Anfängliche Anzahl der Spalten.                                                                                                                        |
| Breite       | 0                              | Feste Tabellenbreite. Bei `0` richtet sich die Breite nach der Spaltenzahl.                                                            |
| Höhe         | 0                              | Feste Tabellenhöhe. Bei `0` richtet sich die Höhe nach der Zeilenzahl.                                                                 |
| Rahmen       | Schwarz, durchgehend, Breite 1 | Farbe, Breite und Strichstil der Tabellenrahmen. Bei unterbrochenen Linien können Sie auch die Länge der Striche und Lücken festlegen. |
| Füllung      | Transparent                    | Hintergrundfarbe und Alphawert der Tabelle.                                                                                                            |
| Zoomabhängig | Aus                            | Passt die Größe der Tabelle beim Erstellen an die Zoomstufe an.                                                                                        |
