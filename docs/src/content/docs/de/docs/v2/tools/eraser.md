---
title: Radiergummi
---

Mit diesem Werkzeug können Sie Elemente auf Ihrer Arbeitsfläche radieren.

## Konfiguration

|                Objekt |            Standard           | Beschreibung                                                                                                                                                                                                       |
| --------------------: | :---------------------------: | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
|                 Modus |             Strich            | `Strich` entfernt nur die berührten Teile eines Strichs. Die übrigen Teile bleiben erhalten. `Pfad` entfernt den gesamten berührten Pfad oder das gesamte Element. |
|          Strichbreite |               5               | Die Breite des Strichs                                                                                                                                                                                             |
|        Formen löschen | An beliebiger Stelle berühren | [Modus zum Löschen von Formen](#erase-shapes-mode)                                                                                                                                                                 |
| Alle Elemente löschen |             false             | Ermöglicht das Radieren aller Elemente, etwa Bilder und Barcodes. Für die unter „Formen löschen“ beschriebenen Formen gelten gesonderte Einstellungen.                             |

### Modus zum Löschen von Formen {#erase-shapes-mode}

Legt fest, welchen Teil einer [Form](../shape) oder eines [Vielecks](../polygon) Sie berühren müssen, um sie oder es zu löschen.

|                                      Modus | Beschreibung                                                                                                           |
| -----------------------------------------: | :--------------------------------------------------------------------------------------------------------------------- |
|                       Formen nicht löschen | Der Radierer lässt Formen unverändert.                                                                 |
|        Nur bei Berührung des Rands löschen | Der Radierer löscht eine Form, sobald er eine ihrer Kanten berührt.                                    |
| Bei Berührung an beliebiger Stelle löschen | Der Radierer löscht eine Form, sobald Sie ihn an einer beliebigen Stelle innerhalb der Form einsetzen. |
