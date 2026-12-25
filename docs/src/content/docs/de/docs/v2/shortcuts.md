---
title: Tastenkürzel
---

Mit Kurzbefehlen können Sie Eingaben bestimmten Aktionen im Editor zuordnen.

## Kurzbefehle einrichten {#configure}

Öffnen Sie `Einstellungen` → `Eingaben` und wählen Sie die gewünschte Eingabemethode aus, etwa `Maus`, `Touchscreen`, `Tastatur` oder `Eingabestift`. In der Liste sehen Sie alle konfigurierbaren Eingaben und die jeweils zugewiesene Aktion.

Die Aktionen sind in [Werkzeugaktivierungen](#tool-activators) und [Dokumentaktionen](#document-actions) unterteilt.

**Hinweis:** Wenn Sie einen Kurzbefehl für doppeltes oder dreifaches Tippen zuweisen, puffert Butterfly normale Eingaben der entsprechenden Maustaste, des Touchscreens oder des Eingabestifts. Bei einmaligem kurzem Tippen wird die Eingabe 500 ms nach dem Loslassen weitergegeben. Sobald sich der Zeiger mehr als 18 logische Pixel vom Ausgangspunkt entfernt, wird die Eingabe sofort weitergegeben. Sie können also vor Ablauf der Wartezeit mit dem Zeichnen beginnen. Wählen Sie für beide Kurzbefehle dieser Eingabe `Keine`, um die Pufferung abzuschalten. Kurzbefehle durch Gedrückthalten einer Taste und Tippen mit zwei oder drei Fingern aktivieren die Pufferung nicht.

## Werkzeugaktivierungen {#tool-activators}

Sie können Ihre Steuerelemente anpassen, indem Sie ändern, welchen Werkzeugen Ihre Eingaben zugeordnet sind.

**Hinweis:** Solange bestimmte Werkzeuge aktiv sind, ignoriert Butterfly Eingaben zur Werkzeugaktivierung. Das betrifft zum Beispiel die Auswahl, die Beschriftung und das Bereichswerkzeug.

- `Keine` löst bei dieser Eingabe keine Aktion aus.
- `Aktives Werkzeug`: Die Eingabe verhält sich wie das aktuell ausgewählte Werkzeug in der Symbolleiste.
- `Handwerkzeug` aktiviert die Hand als [temporäres Werkzeug](../tools#temporary-tools), mit dem Sie die Leinwand verschieben können.
- `Voreinstellungen` ermöglicht die Auswahl einer Werkzeugvoreinstellung aus dem Basispaket oder einem eigenen Paket als [temporäres Werkzeug](../tools#temporary-tools), unabhängig von der Werkzeugleiste. Bei Kurzbefehlen steht der Werkzeugname vor dem Paketnamen. Die Einstellungen speichern nur den Pfad zum Paket und zur Voreinstellung. Änderungen an der Voreinstellung gelten dadurch auch für die Eingabe.
- `Werkzeug nach Position auswählen` aktiviert das Werkzeug an der angegebenen Position der Werkzeugleiste als [temporäres Werkzeug](../tools#temporary-tools). Die Positionen werden von links gezählt. Mit `1` wählen Sie das erste Werkzeug ganz links aus. Im Screenshot unten sehen Sie ein Beispiel dafür, wie Positionsnummern gezählt werden. Wie Sie die Reihenfolge der Werkzeuge ändern, erfahren Sie unter [Werkzeugleiste anpassen](../intro/#customizing-the-toolbar).

![Nummerierte Werkzeugleiste](toolbar_numbered.png)

## Dokumentaktionen {#document-actions}

- `Keine` löst keine Aktion aus.
- `Lange drücken` öffnet das [Kontextmenü](../context_menu).
- `Suchen` durchsucht das Dokument nach Seiten und Werkzeugen.
- `Rückgängig` aktiviert das [Werkzeug „Rückgängig“](../tools/undo).
- `Wiederherstellen` aktiviert das [Werkzeug „Wiederherstellen“](../tools/redo).
- `Hintergrund` öffnet den [Hintergrunddialog](../background).
- `Speichern` sichert den aktuellen Zustand des Dokuments.
- `Pfad ändern` ändert den Speicherort des Dokuments relativ zum Ordner `Documents` im [Datenverzeichnis](../storage/#data-directory).
- `Vergrößern` zoomt an der aktuellen Position in die Leinwand hinein. Siehe [Kamera](../utilities/#camera).
- `Verkleinern` zoomt an der aktuellen Position aus der Leinwand heraus. Siehe [Kamera](../utilities/#camera).
- `Nach links drehen` dreht die Leinwand gegen den Uhrzeigersinn. Siehe [Kamera](../utilities/#camera).
- `Nach rechts drehen` dreht die Leinwand im Uhrzeigersinn. Siehe [Kamera](../utilities/#camera).
- `Vollbild` schaltet den [Vollbildmodus](../tools/full_screen) ein oder aus.
- `Bedienoberfläche ausblenden` lässt nur die Leinwand sichtbar. Klicken Sie unten rechts auf `Beenden`, um diese Ansicht zu verlassen.
- `Nächste Seite` wechselt zur nächsten [Seite](../pages).
- `Vorherige Seite` wechselt zur vorherigen [Seite](../pages).
- `Alles auswählen` markiert alle Elemente auf der Leinwand.
- `Einfügen` fügt den Inhalt der Zwischenablage ein.
- `Werkzeug 1–10` wechselt zum Werkzeug an der angegebenen Position der Werkzeugleiste.

Die Schrittweite für Drehung und Zoom der Leinwand können Sie unter `Einstellungen` → `Verhalten` ändern.

---

## Maus

### Mauseinstellungen

|                              Objekt | Standard | Beschreibung                                                                                  |
| ----------------------------------: | :------: | :-------------------------------------------------------------------------------------------- |
| Mauszeiger beim Zeichnen ausblenden |   true   | Blendet den Mauszeiger beim Zeichnen aus, damit er den Strich nicht verdeckt. |

### Mauskurzbefehle

**Werkzeugaktivierungen**:

- `Links` gilt, solange Sie die linke Maustaste gedrückt halten. Standardmäßig ist `Aktives Werkzeug` ausgewählt.
- `Mitte` gilt, solange Sie das Mausrad gedrückt halten. Standardmäßig ist das `Handwerkzeug` ausgewählt.
- `Rechts` gilt, solange Sie die rechte Maustaste gedrückt halten. Standardmäßig ist `Position 2 in der Werkzeugleiste` ausgewählt.
- `Zurück` entspricht der vierten Maustaste, die bei manchen Mäusen an der Seite sitzt.
- `Vorwärts` entspricht der fünften Maustaste, die bei manchen Mäusen an der Seite sitzt.

**Dokumentaktionen**:

_Standardmäßig ist für alle Dokumentaktionen der Maus `Keine` eingestellt._

- `Doppelt links` entspricht einem Doppelklick mit der linken Maustaste.
- `Dreifach links` entspricht einem Dreifachklick mit der linken Maustaste.
- `Doppelt Mitte` entspricht einem Doppelklick mit dem Mausrad.
- `Dreifach Mitte` entspricht einem Dreifachklick mit dem Mausrad.
- `Doppelt rechts` entspricht einem Doppelklick mit der rechten Maustaste.
- `Dreifach rechts` entspricht einem Dreifachklick mit der rechten Maustaste.
- `Doppelt zurück` entspricht einem Doppelklick mit der vierten Maustaste an der Seite der Maus.
- `Dreifach zurück` entspricht einem Dreifachklick mit der vierten Maustaste an der Seite der Maus.
- `Doppelt vorwärts` entspricht einem Doppelklick mit der fünften Maustaste an der Seite der Maus.
- `Dreifach vorwärts` entspricht einem Dreifachklick mit der fünften Maustaste an der Seite der Maus.

## Touchscreen

### Touch-Einstellungen

|                 Objekt | Standard | Beschreibung                                                                                                                                   |
| ---------------------: | :------: | :--------------------------------------------------------------------------------------------------------------------------------------------- |
|          Eingabegesten |   true   | Mit Touchgesten können Sie die Leinwand verschieben, vergrößern und verkleinern, auch wenn ein Zeichenwerkzeug ausgewählt ist. |
| Mit Gesten verschieben |   true   | Mit mehreren Fingern verschieben Sie die Leinwand, ohne den Inhalt der Notiz zu bearbeiten.                                    |

### Kurzbefehle für den Touchscreen

**Werkzeugaktivierungen**:

- `Touchscreen` gilt bei Berührung des Bildschirms. Standardmäßig ist `Aktives Werkzeug` ausgewählt.

**Dokumentaktionen**:

_Standardmäßig ist für alle Dokumentaktionen per Berührung `Keine` eingestellt._

- `Doppeltes Drücken` entspricht zweimaligem Tippen.
- `Dreifaches Drücken` entspricht dreimaligem Tippen.
- `Zweifingertipp` bedeutet, mit zwei Fingern gleichzeitig zu tippen.
- `Dreifingertipp` bedeutet, mit drei Fingern gleichzeitig zu tippen.

## Tastatur {#keyboard}

Unter **Einstellungen → Eingaben → Tastatur** finden Sie die Werkzeugaktivierungen unter **Kurzbefehle durch Gedrückthalten**, die Dokumentaktionen unter **Allgemein** und **Projekt** sowie die [Formatierung von Beschriftungen](#editing-a-label) unter **Beschriftung**.

Wählen Sie eine Aktion aus und drücken Sie die neue Tastenkombination. Ist die Kombination bereits einer anderen Aktion zugewiesen, ändern Sie zuerst diese Belegung. Mit der Schaltfläche zum Zurücksetzen stellen Sie die Standardbelegung wieder her.
Wenn nach einem Update ein neues Standardkürzel mit Ihrem selbst festgelegten Kürzel kollidiert, bleibt Ihre eigene Belegung aktiv. In den Tastatureinstellungen sehen Sie beide betroffenen Aktionen.

### Kurzbefehle durch Gedrückthalten

_Es gibt keine Standardbelegung. Sie können den **Werkzeugaktivierungen** beliebige Tasten zuweisen._

### Allgemein

- `Strg` + `N`: Neue Datei
- `Strg` + `Umschalt` + `N`: Neue Datei aus Vorlage
- `Strg` + `Umschalt` + `S`: Exportieren
- `Strg` + `Umschalt` + `E`: Datei als Text exportieren
- `Strg` + `Alt` + `Umschalt` + `E`: Datei als Bild exportieren
- `Strg` + `Umschalt` + `P`: Als PDF exportieren
- `Strg` + `Alt` + `E`: Als SVG exportieren
- `Strg` + `Alt` + `P`: Pakete öffnen
- `Strg` + `Alt` + `S`: Einstellungen öffnen
- `Escape`: Abbrechen

### Projekt

- `Strg` + `K`: Suche öffnen
- `Strg` + `Z`: Rückgängig
- `Strg` + `Y`: Wiederholen
- `Strg` + `Umschalt` + `B`: Hintergrunddialog öffnen
- `Strg` + `S`: Speichern
- `Alt` + `S`: Pfad ändern
- `Strg` + `+`: Vergrößern
- `Strg` + `-`: Verkleinern
- `Strg` + `Umschalt` + `Pfeil links`: Nach links drehen
- `Strg` + `Umschalt` + `Pfeil rechts`: Nach rechts drehen
- Halten Sie `Shift` + `Space` gedrückt und ziehen Sie mit der Maus oder dem Eingabestift, um die Leinwand um ihren Mittelpunkt zu drehen. Die Kombination können Sie unter „Einstellungen → Eingaben → Tastatur → Projekt“ ändern.
- `F11`: Vollbild
- `F12`: Bedienoberfläche ausblenden
- `Arrow Right`: Nächste Folie
- `Arrow Left`: Vorherige Folie
- `Page Down`: Nächste Seite
- `Page Up`: Vorherige Seite
- `Strg` + `Leertaste`: Präsentation pausieren
- `Strg` + `A`: Alles auswählen
- `Strg` + `V`: Einfügen
- `Strg` + (`1` – `0`): Zum jeweiligen Werkzeug wechseln

### Beschriftung bearbeiten

Diese Tastenkürzel gelten beim Bearbeiten einer Beschriftung. Unter macOS und iOS können Sie für die Standardkürzel bei Beschriftungen auch `Command` anstelle von `Strg` verwenden.

| Tastenkürzel              | Formatierter Text | Markdown          |
| ------------------------- | ----------------- | ----------------- |
| `Strg` + `B`              | Fett              | Fett              |
| `Strg` + `I`              | Kursiv            | Kursiv            |
| `Strg` + `U`              | Unterstrichen     | —                 |
| `Strg` + `Umschalt` + `X` | Durchgestrichen   | Durchgestrichen   |
| `Strg` + Gravis           | —                 | Code im Fließtext |
| `Strg` + `L`              | Linksbündig       | —                 |
| `Strg` + `E`              | Zentriert         | —                 |
| `Strg` + `R`              | Rechtsbündig      | —                 |
| `Strg` + `J`              | Blocksatz         | —                 |

Markieren Sie Text, um ihn zu formatieren, oder verwenden Sie vor der Eingabe ein Tastenkürzel. In Markdown setzt das Tastenkürzel die Formatierungszeichen um die Auswahl oder platziert den Cursor zwischen den Zeichen.

## Eingabestift

### Einstellungen für den Eingabestift

|                                   Objekt |                 Werte                | Beschreibung                                                                                                                      |
| ---------------------------------------: | :----------------------------------: | :-------------------------------------------------------------------------------------------------------------------------------- |
|                         Nur Stifteingabe |   Automatisch, Immer an, Immer aus   | Wenn Sie nur mit dem Eingabestift zeichnen können, hinterlassen Hand oder Maus keine unbeabsichtigten Striche.    |
| Schalter für „Nur Stifteingabe“ anzeigen |              true, false             | Zeigt im Editor einen Schalter für „Nur Stifteingabe“ an, sobald Butterfly einen Eingabestift erkennt.            |
|                    Stiftdruck ignorieren | Nie, nur beim ersten Messwert, immer | Legt fest, ob der Stiftdruck den Strich verändert, und gleicht ungenaue Druckmessungen mancher Eingabestifte aus. |

### Kurzbefehle für den Eingabestift

Für den Eingabestift sind standardmäßig die folgenden **Werkzeugaktivierungen** vorgesehen.

- `Eingabestift` gilt beim normalen Gebrauch des Stifts. Standardmäßig ist `Aktives Werkzeug` ausgewählt.
- `Umgedrehter Eingabestift` gilt beim Zeichnen mit der Rückseite des Stifts. Standardmäßig ist der Pfadradierer aus dem Basispaket zugewiesen. Bereits gespeicherte Zuordnungen bleiben erhalten.
- `Erste` gilt, solange Sie die erste Stifttaste gedrückt halten, sofern der Stift diese unterstützt. Standardmäßig ist `Position 3 in der Werkzeugleiste` ausgewählt, häufig der Pfadradierer.
- `Zweite` gilt, solange Sie die zweite Stifttaste gedrückt halten, sofern der Stift diese unterstützt. Standardmäßig ist `Position 2 in der Werkzeugleiste` ausgewählt.

_Standardmäßig ist für alle **Dokumentaktionen** des Eingabestifts `Keine` eingestellt._

- `Doppelt Eingabestift` entspricht zweimaligem Tippen mit dem Stift.
- `Dreifach Eingabestift` entspricht dreimaligem Tippen mit dem Stift.
- `Doppelt umgedrehter Eingabestift` entspricht zweimaligem Tippen mit der Stiftrückseite.
- `Dreifach umgedrehter Eingabestift` entspricht dreimaligem Tippen mit der Stiftrückseite.
- `Doppelt erste` entspricht zweimaligem Tippen mit dem Stift bei gedrückter erster Stifttaste.
- `Dreifach erste` entspricht dreimaligem Tippen mit dem Stift bei gedrückter erster Stifttaste.
- `Doppelt zweite` entspricht zweimaligem Tippen mit dem Stift bei gedrückter zweiter Stifttaste.
- `Dreifach zweite` entspricht dreimaligem Tippen mit dem Stift bei gedrückter zweiter Stifttaste.
