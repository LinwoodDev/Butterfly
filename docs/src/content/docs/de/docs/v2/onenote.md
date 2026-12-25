---
title: Aus Microsoft OneNote importieren
---

:::note
Diese Funktion ist ab Butterfly 2.6.0-beta.1 verfügbar.
:::

Butterfly wandelt einzelne Abschnitte und als Paket gespeicherte Notizbücher aus Microsoft OneNote in Butterfly-Dokumente um.

## Unterstützte Dateitypen

Butterfly unterstützt die folgenden OneNote-Formate.

- `.one` – ein einzelner OneNote-Abschnitt
- `.onepkg` – ein als Paket gespeichertes OneNote-Notizbuch mit mehreren Abschnitten und Abschnittsgruppen

Für die Übertragung eines ganzen Notizbuchs ist `.onepkg` meist das praktischste Format. Verwenden Sie `.one`, wenn Sie nur einen Abschnitt übertragen möchten.

Derzeit kann Butterfly weder einzelne `.onetoc2`-Dateien noch ZIP-Dateien aus OneNote im Web direkt importieren.

:::note
Behalten Sie die ursprünglichen OneNote-Dateien, bis Sie das importierte Dokument geprüft haben.
Beim Import wird der Inhalt umgewandelt, und manche OneNote-Funktionen lassen sich in Butterfly nicht exakt abbilden.
:::

## Aus der OneNote-Desktop-App exportieren

Die folgende Anleitung gilt für die OneNote-Desktop-App für Windows, die in Microsoft 365 und neueren Desktopversionen von Microsoft Office enthalten ist.

Warten Sie vor dem Export, bis OneNote das Notizbuch vollständig synchronisiert hat. Das ist besonders wichtig, wenn das Notizbuch auf OneDrive oder SharePoint gespeichert ist.

### Ein ganzes Notizbuch exportieren

1. Öffnen Sie das Notizbuch in der OneNote-Desktop-App.
2. Wählen Sie oben links **Datei**.
3. Wählen Sie **Exportieren**.
4. Wählen Sie unter **Aktuelles Element exportieren** die Option **Notizbuch**.
5. Wählen Sie unter **Format auswählen** die Option **OneNote-Paket (`*.onepkg`)**.
6. Wählen Sie **Exportieren**.
7. Wählen Sie einen lokalen Ordner und geben Sie einen Namen für die Exportdatei ein.
8. Wählen Sie **Speichern**.

Sie können die erstellte `.onepkg`-Datei nun in Butterfly importieren.

Das Paket enthält die Abschnitte und Abschnittsgruppen des Notizbuchs. Butterfly nutzt diese Struktur, um die importierten Seiten zu benennen und zu ordnen.

:::note
Die verfügbaren Formate können je nach OneNote-Version variieren. Falls **OneNote-Paket (`*.onepkg`)** fehlt, exportieren Sie die Abschnitte wie unten beschrieben einzeln als `.one`-Dateien.
:::

### Einen einzelnen Abschnitt exportieren

1. Öffnen Sie das Notizbuch in der OneNote-Desktop-App.

2. Wählen Sie den Abschnitt aus, den Sie exportieren möchten.

3. Wählen Sie **Datei**.

4. Wählen Sie **Exportieren**.

5. Wählen Sie unter **Aktuelles Element exportieren** die Option **Abschnitt**.

6. Wählen Sie unter **Format auswählen** die Option **OneNote-Abschnitt (`*.one`)**.

   Je nach OneNote-Version kann diese Option auch **OneNote 2010–2016-Abschnitt (`*.one`)** heißen.

7. Wählen Sie **Exportieren**.

8. Wählen Sie einen lokalen Ordner und geben Sie einen Namen für den Abschnitt ein.

9. Wählen Sie **Speichern**.

Wiederholen Sie diese Schritte für jeden Abschnitt, den Sie nach Butterfly übertragen möchten.

Beim Einzelexport der Abschnitte bleibt die vollständige Notizbuchstruktur nicht in einer gemeinsamen Datei erhalten. Jede `.one`-Datei wird separat importiert.

### Für den OneNote-Import kein PDF verwenden

OneNote bietet beim Export auch Formate wie PDF und XPS an. Diese Formate speichern das Erscheinungsbild der Seiten ohne die ursprüngliche OneNote-Struktur.

Wählen Sie `.one` oder `.onepkg`, damit Butterfly bearbeitbare Inhalte wie Text, Handschrift, Bilder, Tabellen und Anhänge umwandeln kann.

Verwenden Sie den PDF-Import nur, wenn Ihnen eine nicht bearbeitbare Ansicht der OneNote-Seiten genügt.

## Alternativ ein Notizbuch aus OneNote im Web herunterladen

Microsoft bietet auch in OneNote im Web die Möglichkeit, Notizbücher herunterzuladen.

Derzeit funktioniert das nur bei Notizbüchern in einem persönlichen OneDrive-Konto. Bei Notizbüchern in einem geschäftlichen oder schulischen OneDrive-Konto oder in SharePoint steht diese Funktion nicht zur Verfügung.

1. Öffnen Sie OneNote im Web in einem Browser.
2. Suchen Sie das gewünschte Notizbuch in der Notizbuchliste.
3. Klicken Sie mit der rechten Maustaste auf das Notizbuch.
4. Wählen Sie **Notizbuch exportieren**.
5. Bestätigen Sie den Export.
6. Warten Sie, bis das Notizbuch heruntergeladen wurde.
7. Entpacken Sie das heruntergeladene ZIP-Archiv.

Das entpackte Notizbuch enthält normalerweise einzelne `.one`-Dateien für die Abschnitte und eine `.onetoc2`-Datei für das Inhaltsverzeichnis.

Butterfly kann das heruntergeladene ZIP-Archiv und die `.onetoc2`-Datei derzeit nicht direkt importieren. Importieren Sie die enthaltenen `.one`-Dateien einzeln.

Wenn Sie beim Import eines ganzen Notizbuchs möglichst viel von seiner Struktur erhalten möchten, nutzen Sie nach Möglichkeit den `.onepkg`-Export der Windows-Desktop-App.

## Datei in Butterfly importieren

1. Öffnen Sie Butterfly.
2. Öffnen Sie ein vorhandenes Butterfly-Dokument oder erstellen Sie ein neues.
3. Öffnen Sie den Dialog **Hinzufügen**.
4. Wählen Sie **OneNote**.
5. Wählen Sie die exportierte `.one`- oder `.onepkg`-Datei aus.
6. Warten Sie, bis Butterfly die Datei eingelesen und umgewandelt hat.
7. Folgen Sie gegebenenfalls den Anweisungen zu eingebetteten XPS-Ausdrucken.
8. Prüfen Sie die importierten Seiten.

Eine `.one`-Datei enthält einen einzelnen Abschnitt. Eine `.onepkg`-Datei kann mehrere Abschnitte und Abschnittsgruppen enthalten.

Butterfly erstellt für jede unterstützte OneNote-Seite eine eigene Seite und versucht, die folgenden Inhalte zu übernehmen.

- Text und grundlegende Textformatierungen
- Handschrift und Stiftstriche
- Bilder
- Tabellen
- Dateianhänge
- Seiten eingefügter Dokumentausdrucke, sofern sich die XPS-Daten in PDF umwandeln lassen

Butterfly übernimmt die Namen der Abschnitte und Abschnittsgruppen in die Pfade der importierten Seiten.

## Einschränkungen beim Import

OneNote und Butterfly verwenden unterschiedliche Dokumentmodelle. Deshalb kann der Import nicht für jede Seite eine pixelgenaue oder vollständig bearbeitbare Kopie garantieren.

Prüfen Sie nach dem Import besonders die folgenden Punkte.

- Textpositionen und Zeilenumbrüche
- Schriftarten, die auf dem aktuellen Gerät fehlen
- Komplexe Formatierungen
- Tabellen und verschachtelte Inhalte
- Gleichungen und selten verwendete OneNote-Objekte
- Eingebettete Dateien
- Seitenhintergründe
- Dokumentausdrucke
- Interne Verknüpfungen zwischen OneNote-Seiten
- Passwortgeschützte oder verschlüsselte Abschnitte

Unbekannte oder nicht unterstützte OneNote-Objekte fehlen nach dem Import möglicherweise. Warnungen des Parsers können zusammen mit dem importierten Dokument oder der jeweiligen Seite gespeichert werden.

Bei großen Notizbüchern kann der Import einige Zeit dauern. Notizbücher mit vielen Bildern, Anhängen oder Dokumentausdrucken benötigen außerdem mehr Arbeitsspeicher und Speicherplatz.

## Dokumentausdrucke und XPS-Dateien

OneNote speichert eingefügte Dateiausdrucke mitunter als XPS-Dateien. Butterfly zeigt diese Ausdrucke als PDF-Elemente an und muss die XPS-Daten dafür zunächst in PDF umwandeln.

### Automatische Umwandlung

In der Desktop-App versucht Butterfly zunächst, den folgenden Befehl auszuführen.

```text
xpstopdf
```

Die automatische Umwandlung funktioniert nur, wenn `xpstopdf` installiert und über die Umgebungsvariable `PATH` erreichbar ist.

Fehlt der Befehl oder schlägt die Umwandlung fehl, öffnet Butterfly den Dialog zur manuellen Umwandlung.

In der Webversion von Butterfly ist die automatische XPS-Umwandlung nicht verfügbar.

### Manuelle Umwandlung

Gehen Sie wie folgt vor, wenn Butterfly Sie auffordert, einen XPS-Ausdruck manuell umzuwandeln.

1. Wählen Sie **Convert manually** (Manuell umwandeln).
2. Wählen Sie **Export XPS** (XPS exportieren).
3. Speichern Sie die exportierte `.xps`-Datei an einem Ort, den Sie leicht wiederfinden.
4. Wandeln Sie die XPS-Datei mit einem externen Programm in eine PDF-Datei um.
5. Kehren Sie zu Butterfly zurück.
6. Wählen Sie **Select converted PDF** (Umgewandelte PDF-Datei auswählen).
7. Wählen Sie die zugehörige PDF-Datei aus.

Vor dem Fortsetzen des Imports prüft Butterfly, ob die ausgewählte Datei dem PDF-Format entspricht.

Brechen Sie die Dateiauswahl ab, kehren Sie zum Umwandlungsdialog zurück und können den OneNote-Import fortsetzen.

Außerdem stehen folgende Optionen zur Verfügung.

- **Skip this file** – nur den aktuellen Ausdruck überspringen
- **Skip all XPS files** – alle übrigen XPS-Ausdrucke überspringen und den Rest des Notizbuchs importieren
- **Export XPS again** – eine weitere Kopie der aktuellen XPS-Datei speichern

Wenn Sie einen XPS-Ausdruck überspringen, importiert Butterfly die zugehörige OneNote-Seite und den Rest des Notizbuchs weiterhin. Nur der betreffende Dokumentausdruck entfällt.

:::caution[MuPDF und XPS-Dateien aus OneNote]
MuPDF kann die von OneNote erzeugten oder eingebetteten XPS-Dateien nicht korrekt verarbeiten.

Verwenden Sie daher für diese Dateien keine auf MuPDF basierenden Werkzeuge wie `mutool`.
Nutzen Sie ein anderes Programm zur Umwandlung von XPS in PDF.
:::

Wenn mehrere Ausdruckseiten in OneNote auf dasselbe XPS-Dokument verweisen, verwendet Butterfly die bereits umgewandelte PDF-Datei erneut.

## Fehlerbehebung

### Die Option „OneNote“ fehlt in Butterfly

Prüfen Sie, ob Ihre Butterfly-Version den OneNote-Import unterstützt. Der Import unterstützt Dateien mit den Endungen `.one` und `.onepkg`.

### OneNote bietet das Format `.onepkg` nicht an

Welche Exportformate verfügbar sind, hängt von der OneNote-Ausgabe und der Kontokonfiguration ab.

Exportieren Sie die Abschnitte einzeln als `.one`-Dateien. Bei Notizbüchern in einem persönlichen OneDrive-Konto können Sie das Notizbuch auch über OneNote im Web herunterladen, das Archiv entpacken und die `.one`-Dateien einzeln importieren.

### Butterfly fragt nach `xpstopdf`

Das Notizbuch enthält mindestens einen als XPS gespeicherten Dokumentausdruck.

Installieren Sie `xpstopdf` und stellen Sie sicher, dass es über `PATH` erreichbar ist, oder wandeln Sie die Datei manuell um.

### Butterfly lehnt die umgewandelte PDF-Datei ab

Prüfen Sie, ob Sie wirklich die umgewandelte PDF-Datei ausgewählt haben und nicht die ursprüngliche XPS-Datei oder eine umbenannte Datei.

Das Ändern der Dateiendung von `.xps` in `.pdf` wandelt das Dokument nicht um.

### Nach dem Import fehlt ein Ausdruck

Möglicherweise ist die XPS-Umwandlung fehlgeschlagen oder die Datei wurde übersprungen. Importieren Sie das Notizbuch erneut und wählen Sie im Umwandlungsdialog die umgewandelte PDF-Datei aus.

### Inhalte fehlen oder sind anders formatiert

Möglicherweise unterstützen der OneNote-Parser oder das Dokumentmodell von Butterfly dieses Objekt noch nicht. Behalten Sie das ursprüngliche OneNote-Notizbuch und vergleichen Sie es mit dem importierten Dokument.

## Danksagungen

Der OneNote-Import von Butterfly nutzt Dart- und Flutter-Anbindungen an [onenote.rs](https://github.com/msiemens/onenote.rs), einen in Rust geschriebenen Open-Source-Parser für Dateien aus Microsoft OneNote.

Besonderer Dank gilt Matthias Siemens und allen Mitwirkenden an `onenote.rs` für ihre Arbeit bei der Analyse und Implementierung der OneNote-Dateiformate.
Ohne dieses Projekt könnte Butterfly OneNote-Dateien nicht direkt importieren.

`onenote.rs` ist ein unabhängiges Open-Source-Projekt, das weder mit Microsoft verbunden ist noch von Microsoft unterstützt wird.
