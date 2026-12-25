---
title: Einstellungen
---

Öffnen Sie die **Einstellungen** über das Zahnrad auf der Startseite oder über das Butterfly-Menü in einem Dokument. Geben Sie im Suchfeld den Namen einer Einstellung ein, um sie zu finden. Auf vielen Einstellungsseiten können Sie den jeweiligen Abschnitt auch auf die Standardwerte zurücksetzen.

## Allgemein und Personalisierung

Unter **Allgemein** finden Sie die aktuelle Version sowie Links zu Versionshinweisen, Support, Quellcode und Projektinformationen. Unter **Personalisierung** legen Sie Farbmodus, Design, Sprache, Dichte der Benutzeroberfläche, hohen Kontrast und gegebenenfalls die native Titelleiste fest.

Mit **Systeminformationen kopieren** kopieren Sie die Butterfly-Version, verfügbare Angaben zu Gerät und Betriebssystem sowie den gemeldeten Arbeitsspeicher. Über **Fehler melden** können Sie die Angaben prüfen und entscheiden, ob sie in das GitHub-Formular übernommen werden sollen. Das Feld **Relevant log output** enthält Systeminformationen, den aktuellen Fehler samt Stacktrace, sofern verfügbar, und bis zu drei Warnungen oder Fehler aus den letzten fünf Minuten. Lange Einträge werden gekürzt. Entfernen Sie vor dem Öffnen von GitHub private Angaben aus der Vorschau. Der Link übermittelt die enthaltenen Angaben an Linwood und GitHub.

## Verhalten

Wählen Sie, ob Butterfly automatisch oder nach einer Verzögerung speichert, die Schaltfläche „Speichern“ sichtbar lässt oder nur auf Ihre Anweisung speichert. Wenn Sie das verzögerte automatische Speichern wählen, legen Sie hier auch die Wartezeit fest. Außerdem bestimmen Sie, was beim Start geöffnet wird und ob die App im Vollbildmodus startet.

Unter „Verhalten“ legen Sie auf der Seite **Gespeicherte Dokumentzustände** fest, welche Einstellungen des Editors Butterfly zwischen Sitzungen beibehält. Dazu gehören die aktuelle Seite, die Kameraposition, Sperren, das ausgewählte Werkzeug und der Zustand von Navigator, Ebenen und Bereichen. Diese Einstellungen betreffen die Ansicht und die Bearbeitung und werden getrennt vom Dokumentinhalt gespeichert.

**Bildausschnitt für automatische Vorschaubilder** legt fest, welchen Teil der zuletzt aktiven Seite die Funktion **Vorschaubild beim Schließen aktualisieren** erfasst. Die Standardeinstellung **Gesamter Seiteninhalt** passt alle sichtbaren Inhalte in das Vorschaubild ein. Wählen Sie **Letzter Ansichtsbereich**, um den zuletzt auf dem Bildschirm angezeigten Ausschnitt zu übernehmen. Bei neuen Dokumenten sind automatische Aktualisierungen zunächst aktiviert. Wenn Sie ein Vorschaubild manuell aufnehmen, werden sie für dieses Dokument deaktiviert.

Unter **Optionen für die Zusammenarbeit** legen Sie das Standardverhalten von Werkzeugleiste, Seite, Bereich, Zeigern und Live-Vorschau für neue [gemeinsame Sitzungen](../collaboration/#collaboration-options) fest.

Weitere Einstellungen unter „Verhalten“ regeln die Navigation auf der Leinwand, die Darstellung und die Platzierung importierter Inhalte. Beispielsweise steuert **Auf Seiten verteilen** den Import mehrseitiger Dateien, während **Bildskalierung** die Größe importierter Bilder bestimmt.

### Größe des Bildcaches

Unter **Einstellungen → Verhalten → Größe des Bildcaches** begrenzen Sie den Arbeitsspeicher, den Butterfly **pro geöffnetem Dokument** zum Zwischenspeichern von Bildern nutzt. Mit einem größeren Cache lässt sich in Notizen mit vielen Bildern oft flüssiger scrollen.

Die Standardeinstellung **Automatisch** legt die Obergrenze anhand des vom Gerät gemeldeten Arbeitsspeichers fest. Der gemeldete Wert kann etwas unter der Herstellerangabe liegen.

| Übliche RAM-Ausstattung | Gemeldeter Arbeitsspeicher | Automatische Obergrenze pro Dokument |
| ----------------------- | -------------------------- | -----------------------------------: |
| 4 GB oder weniger       | Unter 5 GiB                |                              128 MiB |
| 6 GB                    | 5 bis unter 7 GiB          |                              192 MiB |
| 8 GB                    | 7 bis unter 10 GiB         |                              256 MiB |
| 12 GB                   | 10 bis unter 14 GiB        |                              384 MiB |
| 16 GB oder mehr         | 14 GiB oder mehr           |                              512 MiB |

Wenn Butterfly die Größe des Arbeitsspeichers nicht ermitteln kann, verwendet es 128 MiB.

Um eine eigene Obergrenze festzulegen, verschieben Sie den Regler oder geben Sie einen genauen Wert in MiB ein. Mit **Erweiterter Bereich** können Sie den Regler zu höheren Werten ziehen. Das Aktivieren der Option allein ändert den aktuellen Wert nicht. Wählen Sie **Automatisch**, um die empfohlene Obergrenze wiederherzustellen, und anschließend **Speichern**.

## Eingaben und Ansicht {#inputs-and-view}

Unter **Eingaben** gibt es eigene Seiten für Maus, Touchscreen, Tastatur und Eingabestift. Legen Sie fest, wie Sie Werkzeuge aktivieren und Dokumentaktionen auslösen, passen Sie die Empfindlichkeit an und prüfen Sie Eingabeereignisse mit dem Zeigertest. Einzelheiten finden Sie unter [Tastenkürzel](../shortcuts/) und [Unterstützung für Eingabestifte](../stylus-support/).

Unter **Ansicht** passen Sie die Zoom- und Drehsteuerung, den Eigenschaftenbereich, Position und Größe der Werkzeugleiste, die Navigationsleiste und die Vorschaubilder im Navigator an. Im Abschnitt „Start“ legen Sie fest, ob Vorschaubilder für Dateien und Dateiendungen angezeigt werden. Diese Einstellungen gelten für die Oberfläche aller Dokumente. Die Ansicht des aktuellen Dokuments ändern Sie im [Reiter „Kamera“ der Hilfswerkzeuge](../utilities/#camera).

Für die **Zoom- und Drehsteuerung** stehen **Vorübergehend auf Mobilgeräten** (Standard), **Ausgeblendet**, **Temporär** und **Immer** zur Auswahl. Temporäre Bedienelemente erscheinen beim Zoomen oder Drehen und werden nach fünf Sekunden ohne Eingabe ausgeblendet. Solange Sie die Bedienelemente verwenden oder einen Wert bearbeiten, bleiben sie sichtbar. Bei „Vorübergehend auf Mobilgeräten“ bleiben die Bedienelemente auf größeren Bildschirmen dauerhaft sichtbar. Unter „Ansicht“ legen Sie Position, Anordnung und Anzeige des Drehwinkels getrennt fest.

## Daten und Verbindungen {#data-and-connections}

Unter **Daten** verwalten Sie Datensicherungen, das Datenverzeichnis, Vorlagen und Pakete. Hier können Sie auch Dateien exportieren sowie Einstellungen importieren, exportieren oder zurücksetzen. Bevor Sie das Datenverzeichnis ändern, lesen Sie unter [Speicher](../storage/#data-directory) nach, wo Butterfly Dokumente und wiederverwendbare Ressourcen ablegt.

Auf unterstützten Plattformen verwalten Sie in der installierten App unter **Verbindungen** externe Speicher. Fügen Sie eine Verbindung hinzu, legen Sie die Standardverbindung fest oder öffnen Sie eine Verbindung, um sie zu verwalten. Unter [Externer Speicher](../storage/#remote) erfahren Sie, wie Sie WebDAV einrichten und wie die Offline-Synchronisierung funktioniert. In der Web-App stehen keine Verbindungen zur Verfügung.

## Experimente und Protokolle

Unter **Experimente** finden Sie optionale Funktionen, die sich noch ändern können, darunter die [Zusammenarbeit](../collaboration/). **Protokolle** liefern Diagnoseinformationen, wenn Sie einem Problem nachgehen oder einen Fehler melden möchten.
