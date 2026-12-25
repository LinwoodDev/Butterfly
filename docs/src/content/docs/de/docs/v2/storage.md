---
title: Speicher
sidebar_position: 2
---

Es gibt mehrere Möglichkeiten, Notizen in Butterfly zu speichern.
Entweder über den Speicher Ihres Geräts oder über Cloud-Speicher (WebDAV).

## Datenverzeichnis {#data-directory}

Im Datenverzeichnis werden Dokumente, Vorlagen und Pakete gespeichert.
Auf dem Desktop finden Sie es unter `~/Documents/Linwood/Butterfly`.
Auf dem Handy ist es in `getExternalFilesDir(null)/Linwood/Butterfly`.
Sie können das Verzeichnis auch unter [Einstellungen → Daten](../settings/#data-and-connections) ändern.

In diesem Verzeichnis finden Sie die Ordner `Documents`, `Templates` und `Packs`.

Wenn Sie unter **Einstellungen → Daten → Datenverzeichnis** ein anderes Verzeichnis wählen, verschiebt Butterfly die vorhandenen App-Daten dorthin. Möchten Sie zusätzliche Ordner durchsuchen und das bisherige Verzeichnis behalten, fügen Sie lokale Verbindungen hinzu.

## Lokale Verbindungen {#local}

Öffnen Sie in der installierten App **Einstellungen → Verbindungen → Verbindung hinzufügen → Lokal**.
Wählen Sie einen Namen und einen Basisordner aus und klicken Sie auf **Erstellen**. Fügen Sie für jeden Speicherort, den Sie durchsuchen möchten, eine eigene Verbindung hinzu. Unter **Quellen** in der Dateiansicht wechseln Sie zwischen dem Standardspeicher und Ihren Verbindungen. In den Einstellungen können Sie auch eine Standardverbindung wählen.

Bei einer Verbindung mit dem Basisordner `/mnt/data/notes` speichert Butterfly Notizen standardmäßig in `/mnt/data/notes/Documents`, Vorlagen in `/mnt/data/notes/Templates` und Pakete in `/mnt/data/notes/Packs`. Öffnen Sie **Erweitert**, um diese Verzeichnisse zu ändern.

| Dokumentenverzeichnis                                  | Speicherort der Notizen                    |
| ------------------------------------------------------ | ------------------------------------------ |
| Leer                                                   | Dokumente für diese Verbindung deaktiviert |
| `Documents` (Standardwert)          | `/mnt/data/notes/Documents`                |
| `myfolder`                                             | `/mnt/data/notes/myfolder`                 |
| `.`                                                    | Direkt in `/mnt/data/notes`                |
| `/mnt/other/notes` (absoluter Pfad) | `/mnt/other/notes`                         |

Für die Verzeichnisfelder für Vorlagen und Pakete gelten dieselben Regeln. Ein leeres Feld deaktiviert den entsprechenden Verzeichnistyp für diese Verbindung. Butterfly legt keinen Ersatzordner an. Geben Sie `.` ein, um Dateien direkt im Basisordner zu speichern.
Wenn Sie den Basisordner leer lassen, müssen Sie für jedes aktivierte Verzeichnis einen absoluten Pfad angeben.
Wenn Sie ein Verzeichnis wählen, erhalten Sie Zugriff auf diesen Ordner. Vorhandene Dateien bleiben an ihrem Speicherort und werden nicht importiert. Bereits eingerichtete Verbindungen behalten ihre Verzeichnisstruktur.

Pfade **in der Dateiansicht** beziehen sich auf das Dokumentenverzeichnis der ausgewählten Quelle. Ist `/mnt/data/notes` als Dokumentenverzeichnis der Verbindung festgelegt, entspricht `/myfolder/note.bfly` in der Dateiansicht dem Gerätepfad `/mnt/data/notes/myfolder/note.bfly`.
Geben Sie in der Dateiansicht oder im Notizverzeichnis einer Vorlage keinen vollständigen Gerätepfad ein.
Gerätepfade gehören in die Verzeichniseinstellungen der Verbindung.

### Verbindungen öffnen und entfernen

Wenn Sie eine Notiz über eine Verbindung öffnen, erscheint hinter dem Pfad `@connection_name` als Hinweis auf die Quelle. Wenn Sie eine `.bfly`- oder `.tbfly`-Notiz über den Dateimanager Ihres Geräts öffnen, verwendet Butterfly den Gerätepfad und speichert Änderungen direkt in dieser Datei. Dafür ist kein Verbindungsname erforderlich. Beim Import anderer Formate entsteht beim Speichern eine neue Butterfly-Notiz.

Beim Entfernen einer Verbindung löscht Butterfly nur deren Konfiguration. Notizen, Vorlagen und Pakete in den verbundenen Verzeichnissen bleiben unverändert an ihrem Speicherort. Fügen Sie die Verbindung erneut hinzu, um diese Inhalte zu durchsuchen. Wenn Sie die Verbindung eines geöffneten Dokuments entfernen, können Sie dort nicht mehr speichern. Stellen Sie die Verbindung wieder her oder exportieren Sie die Notiz in einen anderen Ordner.

## Web {#web}

Die Anwendungsdaten werden in Ihrem Browser gespeichert. Es wird in einem lokalen Speicher gespeichert.
Öffnen Sie die Entwicklerwerkzeuge in Ihrem Browser und Sie werden die Daten sehen.

## Native Plattformen

Standardmäßig speichert die Anwendung die Daten in Ihrem Dokumente-Ordner in einem Unterordner namens „Linwood/Butterfly“. Dieser Ordner wird erstellt, wenn Sie zum ersten Mal Daten speichern. Dieser Ordner kann in den Einstellungen geändert werden.

## Netzwerkspeicher {#remote}

:::note

Diese Funktion ist im Web nicht verfügbar.

:::

Die Anwendungsdaten können auf einem Remote-Server gespeichert werden. Dies ist nützlich, wenn Sie die Daten mit anderen Personen teilen möchten oder wenn Sie mehrere Computer haben. Derzeit wird nur das `WebDAV` Protokoll unterstützt.

Um einen externen Server hinzuzufügen, öffnen Sie [Einstellungen → Verbindungen](../settings/#data-and-connections) und fügen Sie eine Verbindung hinzu.
Fügen Sie die URL des entfernten Servers und den Benutzernamen und das Passwort hinzu. Danach können Sie den Ordner angeben, in dem die Daten gespeichert werden.

Um die WebDAV-URL zu erhalten, besuche bitte die Dokumentation:

[Nextcloud](https://docs.nextcloud.com/server/latest/user_manual/en/files/access_webdav.html) (es sollte so aussehen: `https://nextcloud.example.com/remote.php/dav/files/username/`, ersetzen Sie `username` und `nextcloud.example.com` mit den korrekten Werten)

### Anleitung für Nextcloud

#### WebDAV-URL ermitteln

1. Öffnen Sie `Dateien`.
  ![](@assets/img/webDAV/URLstep1.png)
2. Klicken Sie unten in der Seitenleiste auf `Dateien-Einstellungen`.
  ![](@assets/img/webDAV/URLstep2.png)
3. Scrollen Sie zum Abschnitt `WebDAV` und kopieren Sie die vollständige URL.
  ![](@assets/img/webDAV/URLstep3and4.png)
4. Wechseln Sie zu Butterfly und fügen Sie die Adresse in das URL-Feld ein.
  ![](@assets/img/webDAV/URLstep5.png)

#### Benutzername und Passwort ermitteln

1. Klicken Sie in Nextcloud auf Ihr Profilbild in der oberen Ecke, um das Kontomenü zu öffnen.
2. Wählen Sie `Einstellungen`.
  ![](@assets/img/webDAV/Name1.png)
3. Scrollen Sie im Bereich „Sicherheit“ zu `Geräte & Sitzungen`.
4. Geben Sie einen Namen für die App ein.
   - Mit einem Namen wie „Butterfly-Verbindung“ erkennen Sie die Verbindung später leicht wieder.
5. Klicken Sie auf `Neues App-Passwort erstellen`.
  ![](@assets/img/webDAV/Name2.png)
6. Kopieren Sie nach der Anmeldung den Benutzernamen, der neben dem App-Passwort angezeigt wird, und fügen Sie ihn in Butterfly im Feld „Benutzername“ ein.
  ![](@assets/img/webDAV/Name3.png)
7. Kopieren Sie anschließend das Passwort und fügen Sie es in Butterfly im Feld „Passwort“ ein.
  ![](@assets/img/webDAV/Name4.png)

#### Verbindung fertig einrichten

Klicken Sie anschließend auf `Verbinden`.

Wenn die Verbindung hergestellt wurde, erscheinen unten im Dialog weitere Felder.
![Zwei neue Eingabefelder am unteren Rand des Dialogs](@assets/img/webDAV/Directory1.jpg)

Geben Sie im Feld `Name` einen beliebigen Namen für die Verbindung ein.

Geben Sie unter `Verzeichnis` an, wo Butterfly die Dateien in Ihrem Cloudspeicher ablegen soll.

Wenn Sie unter `Verzeichnis` beispielsweise `ButterflyDocs` eintragen, speichert Butterfly alle Dateien im Ordner `ButterflyDocs` Ihres Cloudspeichers.

:::note

- Verzichten Sie sicherheitshalber auf Sonderzeichen in Ordnernamen.
- Falls der Ordner noch nicht existiert, erstellt Butterfly ihn automatisch.
:::

Sobald Sie den Ordnernamen für Ihre Butterfly-Notizen eingetragen haben, klicken Sie auf `Erstellen`.

Die Einrichtung ist abgeschlossen. Die Synchronisierung mit der Cloud sollte jetzt funktionieren. 🎉

### Offline-Synchronisierung {#offline}

Mit dieser Funktion können Sie Ihre Dateien auf entfernten Servern bearbeiten, während Sie offline sind.
Öffnen Sie das Popup-Menü in einer Datei oder einem Ordner und klicken Sie auf `Sync`. Dies wird die Datei oder den Ordner herunterladen und lokal speichern. Um das gesamte Stammverzeichnis zu synchronisieren, Klicken Sie auf das Häkchen im Erstellungsdialog oder klicken Sie in der Einstellung auf die Fernbedienung und klicken Sie auf das Häkchen im Bereich Verwalten.

Es gibt ein paar Einschränkungen:

- Sie können keine Datei oder einen Ordner löschen, wenn Sie offline sind.
- Sie können Vorlagen nicht hinzufügen, bearbeiten oder löschen, solange Sie offline sind.

## Andere Speichermethoden

Wenn Sie auf einem nativen Gerät sind, können Sie auch das Anwendungsverzeichnis mit Ihrer Lieblingsplattform synchronisieren.
Google Drive hat unter Windows [eine offizielle App](https://www.google.com/drive/download/), und im Play Store gibt es inoffizielle Apps.
Unter Linux können Sie auch das native Remote-Speichersystem verwenden und Ihr Datenverzeichnis dorthin ändern oder über die Schaltfläche zum Hinzufügen einer Verbindung einen neuen externen Speicher hinzufügen.

## Unterstützte Dateitypen {#supported-file-types}

Butterfly unterstützt den Import von SVG, Butterfly-Notiz (.bfly) und Butterfly-Rohnotiz (.tbfly).

Wie Sie Dateien in ein Dokument einfügen oder Ausgabedateien erstellen, erfahren Sie unter [Importieren](../importing/) und [Exportieren](../exporting/).

### Butterfly-Notiz (.bfly)

Dieser Dateityp ist das empfohlene Format zum Speichern von Notizen.

Es ist ein ZIP-Archiv, das Informationen über die Notiz enthält, größtenteils in JSON-Dateien.
Die enthaltenen JSON-Dateien sind in ihrer Rohform für Menschen schwer lesbar.

### Butterfly-Rohnotiz (.tbfly)

Diese Datei wird für die Verwendung mit Versionsverwaltungssoftware wie Git empfohlen.

Diese Datei ist **kein** ZIP-Archiv, sondern eine _JSON_-Datei.
Sie enthält alle Informationen zur Notiz in einer einzelnen JSON-Datei, die für Lesbarkeit und saubere Formatierung optimiert ist. Sie lädt langsamer als die normale Butterfly-Notiz.

### SVG

Dieser Dateityp speichert keine Informationen über die Notiz!
Wenn diese Datei in Butterfly importiert wird, wird sie als einzelnes Bild behandelt.

Verwenden Sie diese Option _nur_, wenn Butterfly die Notiz unverändert lassen soll.
